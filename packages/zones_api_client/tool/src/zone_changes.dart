import 'dart:math' as math;

import 'package:zones_api_client/src/geo.dart';
import 'package:zones_api_client/zones_api_client.dart';

/// What differs between two versions of the zones, by kind of zone.
class ZoneChanges {
  ZoneChanges._(this.groups);

  factory ZoneChanges.between(List<ZoneData> before, List<ZoneData> after) {
    final old = _byKind(before);
    final current = _byKind(after);
    return ZoneChanges._([
      for (final kind in {..._order, ...old.keys, ...current.keys})
        if (old.containsKey(kind) || current.containsKey(kind))
          ZoneGroupChanges._between(
            kind,
            old[kind] ?? const {},
            current[kind] ?? const {},
          ),
    ]);
  }

  /// The kinds a reviewer should read first. The others follow.
  static const _order = [
    'AIP: control, prohibited, restricted and dangerous areas',
    'Aerodromes',
    'Heliports',
    'Instalación militar',
    'Fuerza de seguridad',
    'Establecimiento penitenciario',
    'National parks and reserves',
    'Approach surfaces',
  ];

  final List<ZoneGroupChanges> groups;

  bool get isEmpty => groups.every((group) => group.isEmpty);

  /// Why the new zones should not be trusted: kinds that lost too many zones or
  /// too many outlines.
  List<String> get suspiciousDrops {
    final drops = <String>[];
    for (final group in groups) {
      void compare(String what, int before, int after) {
        // More than 5%, and more than two so a small group can lose one.
        if (before - after > math.max(2, before * 0.05)) {
          drops.add('${group.kind}: $before $what before, $after now');
        }
      }

      compare('zones', group.before, group.after);
      compare('outlines', group.outlinesBefore, group.outlinesAfter);
    }
    return drops;
  }

  static Map<String, Map<String, ZoneData>> _byKind(List<ZoneData> zones) {
    final result = <String, Map<String, ZoneData>>{};
    for (final zone in zones) {
      // The outer ring of a heliport always goes with the heliport.
      if (zone.id.endsWith('_outer')) continue;
      result.putIfAbsent(_kind(zone), () => {})[zone.id] = zone;
    }
    return result;
  }

  static String _kind(ZoneData zone) => switch (zone.id.split('_').first) {
        'aip' => _order[0],
        'madhel' =>
          zone.details.startsWith('Helipuerto') ? _order[2] : _order[1],
        'park' => _order[6],
        'approach' => _order[7],
        // The details of a site start with its kind.
        _ => zone.details.split('.').first,
      };

  /// The summary for the pull request. Lists are cut so it fits in GitHub's
  /// limit of 65,536 characters.
  String toMarkdown({int maxListed = 40, int maxLength = 55000}) {
    final buffer = StringBuffer()
      ..writeln('| Kind | Before | Now | Added | Removed | Changed |')
      ..writeln('| --- | ---: | ---: | ---: | ---: | ---: |');
    for (final group in groups) {
      buffer.writeln(
        '| ${group.kind} | ${group.before} | ${group.after} '
        '| ${group.added.length} | ${group.removed.length} '
        '| ${group.changed.length} |',
      );
    }
    var left = maxLength - buffer.length;
    for (final group in groups) {
      final section = _section(group, maxListed);
      if (section.length > left) {
        buffer.writeln(
          '\nThe lists from "${group.kind}" on do not fit here. They are in '
          'the diff of `feed/zones.geojson`, one zone per line.',
        );
        break;
      }
      left -= section.length;
      buffer.write(section);
    }
    return '$buffer';
  }

  static String _section(ZoneGroupChanges group, int maxListed) {
    if (group.isEmpty) return '';
    final buffer = StringBuffer()
      ..writeln()
      ..writeln('<details><summary>${group.kind}</summary>')
      ..writeln();
    void list(String title, List<String> lines) {
      if (lines.isEmpty) return;
      buffer.writeln('**$title**\n');
      for (final line in lines.take(maxListed)) {
        buffer.writeln('- $line');
      }
      if (lines.length > maxListed) {
        buffer.writeln('- and ${lines.length - maxListed} more');
      }
      buffer.writeln();
    }

    list('Removed', [for (final zone in group.removed) _label(zone)]);
    list('Added', [for (final zone in group.added) _label(zone)]);
    list('Changed', [
      for (final (:zone, :what) in group.changed)
        '${_label(zone)}: ${what.join(', ')}',
    ]);
    buffer.writeln('</details>');
    return '$buffer';
  }

  /// Names come from open sources that anyone can edit. Nothing in them may
  /// work as Markdown, HTML or a mention.
  static String _label(ZoneData zone) {
    final name = zone.name.replaceAll(RegExp('[`\r\n]'), ' ');
    final latitude = zone.latitude.toStringAsFixed(5);
    final longitude = zone.longitude.toStringAsFixed(5);
    final map = 'https://www.openstreetmap.org/?mlat=$latitude&mlon=$longitude'
        '#map=15/$latitude/$longitude';
    return '`$name` ([$latitude, $longitude]($map), `${zone.id}`)';
  }
}

/// The changes in the zones of one [kind].
class ZoneGroupChanges {
  ZoneGroupChanges._({
    required this.kind,
    required this.before,
    required this.after,
    required this.outlinesBefore,
    required this.outlinesAfter,
    required this.added,
    required this.removed,
    required this.changed,
  });

  factory ZoneGroupChanges._between(
    String kind,
    Map<String, ZoneData> before,
    Map<String, ZoneData> after,
  ) {
    int outlines(Map<String, ZoneData> zones) =>
        zones.values.where((zone) => zone.boundary != null).length;
    final changed = [
      for (final MapEntry(key: id, value: zone) in after.entries)
        if (before[id] case final old? when old != zone)
          (zone: zone, what: _differences(old, zone), old: old),
    ]
      // The ones that shrank most first: those can turn a "no" into a "yes".
      ..sort(
        (a, b) => (a.zone.radiusMeters - a.old.radiusMeters)
            .compareTo(b.zone.radiusMeters - b.old.radiusMeters),
      );
    return ZoneGroupChanges._(
      kind: kind,
      before: before.length,
      after: after.length,
      outlinesBefore: outlines(before),
      outlinesAfter: outlines(after),
      added: [
        for (final id in after.keys)
          if (!before.containsKey(id)) after[id]!,
      ],
      removed: [
        for (final id in before.keys)
          if (!after.containsKey(id)) before[id]!,
      ],
      changed: [
        for (final (:zone, :what, old: _) in changed) (zone: zone, what: what),
      ],
    );
  }

  final String kind;
  final int before;
  final int after;
  final int outlinesBefore;
  final int outlinesAfter;
  final List<ZoneData> added;
  final List<ZoneData> removed;
  final List<({ZoneData zone, List<String> what})> changed;

  bool get isEmpty => added.isEmpty && removed.isEmpty && changed.isEmpty;

  static List<String> _differences(ZoneData old, ZoneData zone) {
    final moved = Geo.distanceMeters(
      [old.longitude, old.latitude],
      [zone.longitude, zone.latitude],
    );
    final grown = zone.radiusMeters - old.radiusMeters;
    final result = [
      if (old.name != zone.name)
        'name, was `${old.name.replaceAll(RegExp('[`\r\n]'), ' ')}`',
      if (old.categoryId != zone.categoryId)
        'category ${old.categoryId} → ${zone.categoryId}',
      if (old.boundary == null && zone.boundary != null) 'now has an outline',
      if (old.boundary != null && zone.boundary == null) 'lost its outline',
      if (moved >= 1) 'moved ${moved.round()} m',
      if (grown.abs() >= 1)
        'radius ${old.radiusMeters.round()} → ${zone.radiusMeters.round()} m',
      if (_limits(old) != _limits(zone)) 'height limits',
    ];
    return result.isEmpty ? ['small changes in the outline or text'] : result;
  }

  static List<Object?> _limitValues(ZoneData zone) => [
        zone.lowerLimitMetersAgl,
        zone.upperLimitMetersAgl,
        zone.lowerLimitMetersMsl,
        zone.upperLimitMetersMsl,
      ];

  static String _limits(ZoneData zone) => '${_limitValues(zone)}';
}
