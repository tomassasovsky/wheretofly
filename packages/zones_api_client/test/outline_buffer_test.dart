import 'package:test/test.dart';
import 'package:zones_api_client/src/geo.dart';
import 'package:zones_api_client/src/outline_buffer.dart';

void main() {
  group(OutlineBuffer, () {
    group('around', () {
      // An L-shaped site of about 1 km.
      const site = [
        [-58.60, -34.52],
        [-58.59, -34.52],
        [-58.59, -34.515],
        [-58.595, -34.515],
        [-58.595, -34.51],
        [-58.60, -34.51],
      ];

      test('draws every point at the distance from the edge of a site', () {
        final boundary = OutlineBuffer.around([site], 2000);
        final ring = boundary.single.single;
        expect(ring.length, greaterThan(20));
        for (final point in ring) {
          expect(
            OutlineBuffer.distanceMeters(point, [site]),
            closeTo(2000, 3),
          );
        }
      });

      test('keeps the middle of each side at the distance too', () {
        final ring = OutlineBuffer.around([site], 2000).single.single;
        for (var i = 1; i < ring.length; i++) {
          final middle = [
            (ring[i - 1][0] + ring[i][0]) / 2,
            (ring[i - 1][1] + ring[i][1]) / 2,
          ];
          expect(
            OutlineBuffer.distanceMeters(middle, [site]),
            closeTo(2000, 5),
          );
        }
      });

      test('draws a circle around a single point', () {
        const point = [-68.3, -54.8];
        final ring = OutlineBuffer.around(
          [
            [point],
          ],
          2000,
        ).single.single;
        for (final p in ring) {
          expect(Geo.distanceMeters(point, p), closeTo(2000, 3));
        }
      });

      test('joins the outlines of two parts that are close', () {
        final other = [
          for (final [lon, lat] in site) [lon + 0.03, lat],
        ];
        expect(OutlineBuffer.around([site, other], 2000), hasLength(1));
      });
    });

    group('strips', () {
      List<double> offset(List<double> from, double east, double north) {
        final (lon, lat) = Geo.metersPerDegree(from[1]);
        return [from[0] + east / lon, from[1] + north / lat];
      }

      const start = [-60.0, -33.0];

      bool covers(List<List<double>> line, List<double> point) =>
          OutlineBuffer.strips(line, 25)
              .any((polygon) => OutlineBuffer.contains(polygon.single, point));

      test('is one strip for a line that turns a little', () {
        final line = [start, offset(start, 1000, 0), offset(start, 2000, 300)];
        expect(OutlineBuffer.strips(line, 25), hasLength(1));
      });

      test('covers the width on both sides, and no more', () {
        final line = [start, offset(start, 1000, 0)];
        for (final north in [-24.0, 24.0]) {
          expect(covers(line, offset(start, 500, north)), isTrue);
        }
        for (final north in [-26.0, 26.0]) {
          expect(covers(line, offset(start, 500, north)), isFalse);
        }
      });

      test('covers a line that turns back over itself', () {
        final line = [start, offset(start, 1000, 0), offset(start, 0, 20)];
        for (var east = 10.0; east < 1000; east += 30) {
          expect(covers(line, offset(start, east, 10)), isTrue);
        }
      });
    });
  });
}
