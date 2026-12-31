import 'dart:math' as math;

import 'package:test/test.dart';
import 'package:zones_api_client/src/geo.dart';

void main() {
  group(Geo, () {
    // Geoscience Australia's published test line for Vincenty's formulae,
    // Flinders Peak to Buninyong.
    const flindersPeak = [144.42486789, -37.95103342];
    const buninyong = [143.92649554, -37.65282114];

    test('distanceMeters matches the reference line to a centimetre', () {
      expect(
        Geo.distanceMeters(flindersPeak, buninyong),
        closeTo(54972.271, 0.01),
      );
    });

    test('bearing matches the reference line', () {
      expect(Geo.bearing(flindersPeak, buninyong), closeTo(306.86816, 0.0001));
    });

    test('destination matches the reference line', () {
      final point = Geo.destination(flindersPeak, 306.86816, 54972.271);
      expect(Geo.distanceMeters(point, buninyong), lessThan(0.2));
    });

    test('unionOfCircles stays within two metres of the nearest centre', () {
      final centers = [
        [-58.5919, -34.8191],
        [-58.5182, -34.8254],
      ];
      for (final point in Geo.unionOfCircles(centers, 5000)) {
        final nearest =
            centers.map((c) => Geo.distanceMeters(c, point)).reduce(math.min);
        expect(nearest, closeTo(5000, 2));
      }
    });
  });
}
