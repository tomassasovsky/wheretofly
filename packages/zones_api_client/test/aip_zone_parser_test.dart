import 'package:test/test.dart';
import 'package:zones_api_client/src/aip_zone_parser.dart';
import 'package:zones_api_client/src/geo.dart';
import 'package:zones_api_client/src/outline_buffer.dart';
import 'package:zones_api_client/zones_api_client.dart';

Map<String, dynamic> _zone(Map<String, dynamic> geometry) => {
      'id': 'aip_test',
      'name': 'Test',
      'categoryId': 'restricted',
      'allowedPermissionIds': ['special_permit'],
      'details': 'Test',
      ...geometry,
    };

void main() {
  group(AipZoneParser, () {
    group('parsePosition', () {
      test('reads degrees, minutes and seconds as [longitude, latitude]', () {
        final [lon, lat] = AipZoneParser.parsePosition('344927S 0583207W');
        expect(lon, closeTo(-58.53528, 0.00001));
        expect(lat, closeTo(-34.82417, 0.00001));
      });

      test('reads positions without seconds', () {
        expect(
          AipZoneParser.parsePosition('3215S 06428W'),
          [closeTo(-64.46667, 0.00001), closeTo(-32.25, 0.00001)],
        );
      });

      test('throws $FormatException for anything else', () {
        expect(
          () => AipZoneParser.parsePosition('34.8S 58.5W'),
          throwsFormatException,
        );
      });
    });

    group('parse', () {
      const center = '340000S 0580000W';

      test('keeps a circle as a point and radius', () {
        final zone = AipZoneParser.parse(
          _zone({
            'circle': {'center': center, 'radiusNm': 10},
            'lowerLimitFeetAgl': 1000,
          }),
        );
        expect(zone.radiusMeters, 18520);
        expect(zone.boundary, isNull);
        expect(zone.lowerLimitMetersAgl, closeTo(304.8, 0.001));
      });

      for (final (turn, side) in [('cw', 'north'), ('ccw', 'south')]) {
        test('draws a $turn arc from west to east through the $side', () {
          final west = Geo.destination([-58, -34], 270, 18520);
          final east = Geo.destination([-58, -34], 90, 18520);
          final zone = AipZoneParser.parse(
            _zone({
              'path': [
                {'point': west},
                {
                  'arc': {'center': center, 'radiusNm': 10, 'turn': turn},
                },
                {'point': east},
                {'point': west},
              ],
            }),
          );
          final ring = zone.boundary!.single.single;
          expect(
            ring.map((p) => Geo.distanceMeters([-58, -34], p)),
            everyElement(closeTo(18520, 5)),
          );
          final middle = ring[ring.length ~/ 2][1];
          expect(middle, side == 'north' ? greaterThan(-34) : lessThan(-34));
        });
      }

      test('draws the larger radius when an end point is off the arc', () {
        final zone = AipZoneParser.parse(
          _zone({
            'path': [
              {
                'point': Geo.destination([-58, -34], 0, 20000),
              },
              {
                'arc': {'center': center, 'radiusNm': 10, 'turn': 'cw'},
              },
              {
                'point': Geo.destination([-58, -34], 90, 18000),
              },
            ],
          }),
        );
        final arc = zone.boundary!.single.single.skip(1).toList()..removeLast();
        expect(
          arc.map((p) => Geo.distanceMeters([-58, -34], p)),
          everyElement(greaterThanOrEqualTo(18515)),
        );
      });

      group('with traced borders', () {
        const border = [
          [-58.0, -34.0],
          [-58.1, -34.05],
          [-58.2, -34.0],
        ];

        List<List<double>> ring({required bool reversed}) =>
            AipZoneParser.parse(
              _zone({
                'path': [
                  {'trace': 'river', if (reversed) 'reversed': true},
                  {
                    'point': [-58.1, -33.9],
                  },
                ],
              }),
              borders: {'river': border},
            ).boundary!.single.single;

        test('follows the border', () {
          expect(ring(reversed: false).take(3), border);
        });

        test('follows it backwards when reversed', () {
          expect(ring(reversed: true).take(3), border.reversed);
        });

        test('draws a corridor around it, up to its height', () {
          final zone = AipZoneParser.parse(
            _zone({
              'upperLimitFeetAgl': 1000,
              'corridor': {
                'halfWidthMeters': 150,
                'path': [
                  {'trace': 'river'},
                ],
              },
            }),
            borders: {'river': border},
          );
          expect(zone.upperLimitMetersAgl, closeTo(304.8, 0.001));
          expect(
            zone.boundary!.single.single.map(
              (point) => OutlineBuffer.distanceMeters(point, [
                [...border, border[1]],
              ]),
            ),
            everyElement(closeTo(150, 3)),
          );
        });
      });
    });
  });

  group(BundledZonesApiClient, () {
    test('covers every civil controlled aerodrome with its control zone', () {
      final zones = const BundledZonesApiClient().zones;
      bool covers(ZoneData zone, List<double> point) {
        final boundary = zone.boundary;
        if (boundary == null) {
          return Geo.distanceMeters([zone.longitude, zone.latitude], point) <=
              zone.radiusMeters;
        }
        var inside = false;
        final ring = boundary.single.single;
        for (var i = 0; i < ring.length; i++) {
          final [x1, y1] = ring[i];
          final [x2, y2] = ring[(i + 1) % ring.length];
          if ((y1 > point[1]) != (y2 > point[1]) &&
              point[0] < (x2 - x1) * (point[1] - y1) / (y2 - y1) + x1) {
            inside = !inside;
          }
        }
        return inside;
      }

      final controlZones = zones.where(
        (z) => z.id.startsWith('aip_ctr') || z.id.startsWith('aip_atz'),
      );
      final uncovered = [
        for (final zone in zones)
          if (zone.id.startsWith('madhel_') &&
              zone.categoryId == 'controlled_airspace' &&
              !controlZones
                  .any((z) => covers(z, [zone.longitude, zone.latitude])))
            zone.id,
      ];
      // Military aerodromes; the AIP publishes no control zone for them.
      expect(uncovered, unorderedEquals(['madhel_GOR', 'madhel_PDI']));
    });
  });
}
