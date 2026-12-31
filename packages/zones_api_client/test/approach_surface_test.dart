import 'package:test/test.dart';
import 'package:zones_api_client/src/approach_surface.dart';
import 'package:zones_api_client/src/geo.dart';

void main() {
  // A runway from south to north; the surface is beyond its north end.
  final surface = ApproachSurface(
    threshold: [-60, -33],
    oppositeThreshold: [-60, -33.03],
    elevationMeters: 100,
  );

  group(ApproachSurface, () {
    test('has the width of RAAC 154 at its start and end', () {
      expect(ApproachSurface.halfWidthMeters(60), 140);
      expect(ApproachSurface.halfWidthMeters(15060), 2390);
    });

    group('heightMeters', () {
      // Outside the climb surface, which is at most 900 m to each side.
      test('rises 2 %, then 2.5 %, then stays 150 m up', () {
        expect(surface.heightMeters(3060, 1000), closeTo(160, 0.001));
        expect(surface.heightMeters(5060, 1000), closeTo(210, 0.001));
        expect(surface.heightMeters(6660, 1000), closeTo(250, 0.001));
        expect(surface.heightMeters(15060, 1000), closeTo(250, 0.001));
      });

      test('is the climb surface where that one is lower', () {
        expect(surface.heightMeters(6060, 0), closeTo(220, 0.001));
      });

      test('starts the climb at the end of the clearway', () {
        final withClearway = ApproachSurface(
          threshold: [-60, -33],
          oppositeThreshold: [-60, -33.03],
          elevationMeters: 100,
          displacedMeters: 200,
          clearwayMeters: 300,
        );
        expect(withClearway.heightMeters(6060, 0), closeTo(211.2, 0.001));
      });
    });

    test('pointAt goes out from the threshold', () {
      final point = surface.pointAt(5000, 0);
      expect(point[0], closeTo(-60, 0.00001));
      expect(point[1], greaterThan(-33));
      expect(Geo.distanceMeters([-60, -33], point), closeTo(5000, 0.01));
    });
  });

  group(SurfaceCell, () {
    List<({SurfaceCell cell, double floor})> divide(double terrain) =>
        SurfaceCell.divide(
          surface,
          (_) => terrain,
          fromMeters: 4900,
          ceilingMeters: 500,
        ).toList();

    test('never puts the floor over the surface', () {
      for (final (:cell, :floor) in divide(80)) {
        for (final along in [cell.from, (cell.from + cell.to) / 2, cell.to]) {
          for (final side in [cell.left, 0.0, cell.right]) {
            if (side < cell.left || side > cell.right) continue;
            final across = side * ApproachSurface.halfWidthMeters(along);
            expect(
              floor,
              lessThanOrEqualTo(surface.heightMeters(along, across) - 80 + .01),
            );
          }
        }
      }
    });

    test('reaches the ground where the terrain is higher', () {
      expect(divide(400).map((part) => part.floor), everyElement(0));
    });

    test('leaves out what is over the ceiling', () {
      expect(divide(-1000), isEmpty);
    });
  });
}
