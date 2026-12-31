import 'package:flight_rules_repository/flight_rules_repository.dart';
import 'package:latlong2/latlong.dart';
import 'package:test/test.dart';

void main() {
  group('FlyZone.contains', () {
    test('falls back to circle when no boundary', () {
      const zone = FlyZone(
        id: 'c',
        name: 'Circle',
        category: ZoneCategory.controlledAirspace,
        center: LatLng(-34.6, -58.4),
        radiusMeters: 1000,
        permissionsThatAllowFlight: {},
        details: '',
      );
      expect(zone.contains(const LatLng(-34.6, -58.4)), isTrue);
      // ~3 km north — outside the 1 km radius.
      expect(zone.contains(const LatLng(-34.573, -58.4)), isFalse);
    });

    test('measures on the ellipsoid', () {
      const zone = FlyZone(
        id: 'c',
        name: 'Circle',
        category: ZoneCategory.controlledAirspace,
        center: LatLng(-34.6, -58.4),
        radiusMeters: 5000,
        permissionsThatAllowFlight: {},
        details: '',
      );
      // 5,000 m is 0.045070° of latitude and 0.054513° of longitude here.
      expect(zone.contains(const LatLng(-34.6 + 0.04506, -58.4)), isTrue);
      expect(zone.contains(const LatLng(-34.6 + 0.04508, -58.4)), isFalse);
      expect(zone.contains(const LatLng(-34.6, -58.4 + 0.05450)), isTrue);
      expect(zone.contains(const LatLng(-34.6, -58.4 + 0.05453)), isFalse);
    });

    test('uses point-in-polygon when boundary is present', () {
      // An L-shaped (concave) ring: a circle would wrongly include the notch.
      const ring = [
        LatLng(0, 0),
        LatLng(0, 4),
        LatLng(2, 4),
        LatLng(2, 2),
        LatLng(4, 2),
        LatLng(4, 0),
      ];
      const zone = FlyZone(
        id: 'l',
        name: 'L',
        category: ZoneCategory.restricted,
        // Bounding centre/radius would cover the notch; boundary must win.
        center: LatLng(2, 2),
        radiusMeters: 1000000,
        permissionsThatAllowFlight: {},
        details: '',
        boundary: [ZonePolygon(outer: ring)],
      );

      // Inside the corner of the L (x=1, y=1).
      expect(zone.contains(const LatLng(1, 1)), isTrue);
      // Inside the tall left arm (x=1, y=3).
      expect(zone.contains(const LatLng(3, 1)), isTrue);
      // In the concave notch (x=3, y=3) — outside the polygon but inside the
      // bounding circle, which is exactly the case a circle gets wrong.
      expect(zone.contains(const LatLng(3, 3)), isFalse);
      // Well outside.
      expect(zone.contains(const LatLng(5, 5)), isFalse);
    });

    test('covers every part and leaves out enclaves', () {
      List<LatLng> square(double south, double west, double size) => [
            LatLng(south, west),
            LatLng(south, west + size),
            LatLng(south + size, west + size),
            LatLng(south + size, west),
          ];
      final zone = FlyZone(
        id: 'parts',
        name: 'Two parts',
        category: ZoneCategory.nationalPark,
        center: const LatLng(5, 5),
        radiusMeters: 1000000,
        permissionsThatAllowFlight: const {},
        details: '',
        boundary: [
          ZonePolygon(outer: square(0, 0, 4), holes: [square(1, 1, 1)]),
          ZonePolygon(outer: square(8, 8, 2)),
        ],
      );

      expect(zone.contains(const LatLng(3, 3)), isTrue);
      expect(zone.contains(const LatLng(9, 9)), isTrue);
      expect(zone.contains(const LatLng(1.5, 1.5)), isFalse);
      expect(zone.contains(const LatLng(6, 6)), isFalse);
    });
  });

  group('FlyZone.isActiveAt', () {
    FlyZone zone({DateTime? from, DateTime? to}) => FlyZone(
          id: 'z',
          name: 'Zone',
          category: ZoneCategory.restricted,
          center: const LatLng(-34, -58),
          radiusMeters: 1000,
          permissionsThatAllowFlight: const {},
          details: '',
          activeFrom: from,
          activeTo: to,
        );
    final noon = DateTime.utc(2026, 12, 31, 12);
    const hour = Duration(hours: 1);

    test('is always true for a permanent zone', () {
      expect(zone().isActiveAt(noon), isTrue);
    });

    test('is true only between the dates of a temporary one', () {
      final temporary = zone(from: noon, to: noon.add(hour));
      expect(temporary.isActiveAt(noon.subtract(hour)), isFalse);
      expect(temporary.isActiveAt(noon), isTrue);
      expect(temporary.isActiveAt(noon.add(hour * 2)), isFalse);
    });
  });
}
