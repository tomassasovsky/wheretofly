import 'dart:math' as math;

import 'package:zones_api_client/src/geo.dart';
import 'package:zones_api_client/src/models/zone_data.dart';
import 'package:zones_api_client/src/outline_buffer.dart';

/// Turns the zone definitions of `tool/aip_airspace.json` into [ZoneData].
///
/// The definitions keep the wording of Argentina's Aeronautical Information
/// Publication (AIP): coordinates in degrees, minutes and seconds, radii in
/// nautical miles, and arcs around a point. Anyone can compare them with the
/// published document.
abstract final class AipZoneParser {
  static const _metersPerNauticalMile = 1852.0;
  static const _metersPerFoot = 0.3048;

  /// Farthest a drawn arc may be from the real one.
  static const _arcToleranceMeters = 2.0;

  /// Parses one entry of the `zones` list. [borders] are the lines that a
  /// `trace` step of its path names.
  static ZoneData parse(
    Map<String, dynamic> json, {
    Map<String, List<GeoPoint>> borders = const {},
  }) {
    final circle = json['circle'] as Map<String, dynamic>?;
    final ZoneBoundary? boundary;
    if (json['corridor'] case final Map<String, dynamic> corridor) {
      boundary = OutlineBuffer.alongLine(
        _outline((corridor['path'] as List).cast<Object>(), borders),
        (corridor['halfWidthMeters'] as num).toDouble(),
      );
    } else if (circle == null) {
      boundary = [
        [_outline((json['path'] as List).cast<Object>(), borders)],
      ];
    } else {
      boundary = null;
    }
    final bounds = boundary == null
        ? (
            center: Geo.round(parsePosition(circle!['center'] as String)),
            radiusMeters: _radiusMeters(circle),
          )
        : Geo.boundingCircle(
            [for (final polygon in boundary) ...polygon.first],
          );
    final lowerLimitFeet = json['lowerLimitFeetAgl'] as num?;
    final upperLimitFeet = json['upperLimitFeetAgl'] as num?;
    return ZoneData(
      id: json['id'] as String,
      name: json['name'] as String,
      categoryId: json['categoryId'] as String,
      latitude: bounds.center[1],
      longitude: bounds.center[0],
      radiusMeters: bounds.radiusMeters,
      boundary: boundary,
      allowedPermissionIds:
          (json['allowedPermissionIds'] as List).cast<String>().toSet(),
      details: json['details'] as String,
      lowerLimitMetersAgl:
          lowerLimitFeet == null ? null : lowerLimitFeet * _metersPerFoot,
      upperLimitMetersAgl:
          upperLimitFeet == null ? null : upperLimitFeet * _metersPerFoot,
    );
  }

  static final _position = RegExp(
    r'^(\d{2})(\d{2})(\d{2}(?:\.\d+)?)?S (\d{3})(\d{2})(\d{2}(?:\.\d+)?)?W$',
  );

  /// Parses an AIP position such as `344927S 0583207W` or `3215S 06428W`.
  static GeoPoint parsePosition(String text) {
    final match = _position.firstMatch(text);
    if (match == null) throw FormatException('invalid AIP position', text);
    double degrees(int group) =>
        double.parse(match[group]!) +
        double.parse(match[group + 1]!) / 60 +
        double.parse(match[group + 2] ?? '0') / 3600;
    return [-degrees(4), -degrees(1)];
  }

  static double _radiusMeters(Map<String, dynamic> json) =>
      (json['radiusMeters'] as num?)?.toDouble() ??
      (json['radiusNm'] as num) * _metersPerNauticalMile;

  static List<GeoPoint> _outline(
    List<Object> path,
    Map<String, List<GeoPoint>> borders,
  ) {
    final fixed = [
      for (final step in path)
        switch (step) {
          final String position => [parsePosition(position)],
          {'trace': final String id, 'reversed': true} =>
            borders[id]!.reversed.toList(),
          {'trace': final String id} => borders[id]!,
          {'point': final List<dynamic> point} => [_toPoint(point)],
          {'points': final List<dynamic> points} => [
              for (final point in points) _toPoint(point as List),
            ],
          _ => <GeoPoint>[],
        },
    ];
    final points = <GeoPoint>[];
    for (final (index, step) in path.indexed) {
      if (step case {'arc': final Map<String, dynamic> arc}) {
        points.addAll(_arc(arc, fixed[index - 1].last, fixed[index + 1].first));
      } else {
        points.addAll(fixed[index]);
      }
    }
    return [for (final point in points) Geo.round(point)];
  }

  static GeoPoint _toPoint(List<dynamic> json) =>
      [for (final value in json) (value as num).toDouble()];

  /// The points between [from] and [to]. Some published end points are not
  /// exactly at the published radius; the larger distance is drawn then.
  static Iterable<GeoPoint> _arc(
    Map<String, dynamic> json,
    GeoPoint from,
    GeoPoint to,
  ) sync* {
    final center = parsePosition(json['center'] as String);
    final radius = _radiusMeters(json);
    final start = Geo.bearing(center, from);
    final clockwiseSweep = (Geo.bearing(center, to) - start) % 360;
    final sweep = json['turn'] == 'cw' ? clockwiseSweep : clockwiseSweep - 360;
    final fromRadius = Geo.distanceMeters(center, from);
    final toRadius = Geo.distanceMeters(center, to);

    final stepDegrees =
        math.acos(1 - _arcToleranceMeters / radius) * 2 * 180 / math.pi;
    final steps = (sweep.abs() / stepDegrees).ceil();
    for (var i = 1; i < steps; i++) {
      final t = i / steps;
      yield Geo.destination(
        center,
        start + sweep * t,
        math.max(radius, fromRadius + (toRadius - fromRadius) * t),
      );
    }
  }
}
