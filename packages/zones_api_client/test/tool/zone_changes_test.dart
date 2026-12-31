import 'package:test/test.dart';
import 'package:zones_api_client/zones_api_client.dart';

import '../../tool/src/zone_changes.dart';

const _square = [
  [
    [
      [-58.0, -34.0],
      [-58.0, -34.1],
      [-58.1, -34.1],
      [-58.0, -34.0],
    ],
  ],
];

ZoneData _zone(
  String id, {
  String name = 'Zone',
  String details = 'Instalación militar. Rule.',
  double radiusMeters = 2000,
  ZoneBoundary? boundary = _square,
}) =>
    ZoneData(
      id: id,
      name: name,
      categoryId: 'restricted',
      latitude: -34,
      longitude: -58,
      radiusMeters: radiusMeters,
      boundary: boundary,
      allowedPermissionIds: const {},
      details: details,
    );

List<ZoneData> _zones(int count, {bool hasOutline = true}) => [
      for (var i = 0; i < count; i++)
        _zone('site_w$i', boundary: hasOutline ? _square : null),
    ];

void main() {
  group(ZoneChanges, () {
    test('finds added, removed and changed zones', () {
      final changes = ZoneChanges.between(
        [_zone('site_w1'), _zone('site_w2'), _zone('site_w3')],
        [_zone('site_w2', name: 'New'), _zone('site_w3'), _zone('site_w4')],
      );
      final group = changes.groups.single;
      expect(group.kind, 'Instalación militar');
      expect(group.added.single.id, 'site_w4');
      expect(group.removed.single.id, 'site_w1');
      expect(group.changed.single.zone.id, 'site_w2');
      expect(group.changed.single.what, ['name, was `Zone`']);
      expect(changes.isEmpty, isFalse);
    });

    test('is empty when nothing changed', () {
      expect(ZoneChanges.between(_zones(3), _zones(3)).isEmpty, isTrue);
    });

    test('puts each source in its own group and leaves out outer rings', () {
      final zones = [
        _zone('approach_SAEZ_11_40', details: 'x'),
        _zone('madhel_EZE', details: 'Aeródromo controlado: x'),
        _zone('madhel_HAB', details: 'Helipuerto: x'),
        _zone('madhel_HAB_outer', details: 'Cerca de un helipuerto: x'),
        _zone('park_x', details: 'x'),
        _zone('aip_sap03', details: 'x'),
      ];
      expect(
        [
          for (final group in ZoneChanges.between(zones, zones).groups)
            (group.kind.split(' ').first, group.after),
        ],
        [
          ('AIP:', 1),
          ('Aerodromes', 1),
          ('Heliports', 1),
          ('National', 1),
          ('Approach', 1),
        ],
      );
    });

    test('lists the zones that shrank most first', () {
      final changes = ZoneChanges.between(
        _zones(3),
        [
          _zone('site_w0', radiusMeters: 2500),
          _zone('site_w1', radiusMeters: 1900),
          _zone('site_w2', radiusMeters: 500),
        ],
      );
      expect(
        [for (final change in changes.groups.single.changed) change.zone.id],
        ['site_w2', 'site_w1', 'site_w0'],
      );
      expect(changes.groups.single.changed.first.what, ['radius 2000 → 500 m']);
    });

    group('suspiciousDrops', () {
      List<String> drops(List<ZoneData> before, List<ZoneData> after) =>
          ZoneChanges.between(before, after).suspiciousDrops;

      test('accepts a drop of 5%', () {
        expect(drops(_zones(100), _zones(95)), isEmpty);
      });

      test('reports a larger drop', () {
        expect(
          drops(_zones(100), _zones(94)),
          contains('Instalación militar: 100 zones before, 94 now'),
        );
      });

      test('accepts two zones less in a small group', () {
        expect(drops(_zones(10), _zones(8)), isEmpty);
        expect(drops(_zones(10), _zones(7)), isNotEmpty);
      });

      test('reports a group that disappeared', () {
        expect(drops(_zones(10), []), isNotEmpty);
      });

      test('reports lost outlines', () {
        expect(
          drops(_zones(100), _zones(100, hasOutline: false)),
          ['Instalación militar: 100 outlines before, 0 now'],
        );
      });
    });

    group('toMarkdown', () {
      test('shows names as plain text', () {
        final markdown = ZoneChanges.between(
          _zones(1),
          [..._zones(1), _zone('site_w9', name: '`@someone`\n<img>')],
        ).toMarkdown();
        expect(markdown, contains('- ` @someone  <img>`'));
      });

      test('cuts long lists', () {
        final markdown =
            ZoneChanges.between([], _zones(50)).toMarkdown(maxListed: 10);
        expect(markdown, contains('- and 40 more'));
      });

      test('leaves out the lists that do not fit', () {
        final markdown =
            ZoneChanges.between([], _zones(50)).toMarkdown(maxLength: 1000);
        expect(markdown.length, lessThan(1200));
        expect(markdown, contains('do not fit here'));
        expect(markdown, contains('| Instalación militar | 0 | 50 | 50 |'));
      });
    });
  });
}
