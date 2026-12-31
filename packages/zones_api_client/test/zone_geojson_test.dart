import 'dart:convert';

import 'package:test/test.dart';
import 'package:zones_api_client/zones_api_client.dart';

void main() {
  group(ZoneGeoJson, () {
    const park = ZoneData(
      id: 'park_1',
      name: 'Park',
      categoryId: 'national_park',
      latitude: -28.5,
      longitude: -57.5,
      radiusMeters: 75000,
      allowedPermissionIds: {'special_permit'},
      details: 'details',
      upperLimitMetersAgl: 120,
      boundary: [
        [
          [
            [-58, -29],
            [-57, -29],
            [-57, -28],
          ],
          [
            [-57.5, -28.8],
            [-57.4, -28.8],
            [-57.4, -28.7],
          ],
        ],
        [
          [
            [-60, -29],
            [-59, -29],
            [-59, -28],
          ],
        ],
      ],
    );

    test('decodes what it encodes, with every part and enclave', () {
      final body = jsonEncode({
        'features': [ZoneGeoJson.encodeFeature(park)],
      });
      expect(ZoneGeoJson.decode(body), [park]);
    });

    test('keeps the dates of a temporary zone', () {
      final zone = ZoneData(
        id: 'notam_1',
        name: 'NOTAM',
        categoryId: 'restricted',
        latitude: -34,
        longitude: -58,
        radiusMeters: 1000,
        allowedPermissionIds: const {'special_permit'},
        details: 'details',
        activeFrom: DateTime.utc(2026, 12, 30, 10),
        activeTo: DateTime.utc(2027, 1, 2, 23, 59),
      );
      final body = jsonEncode({
        'features': [ZoneGeoJson.encodeFeature(zone)],
      });
      expect(ZoneGeoJson.decode(body), [zone]);
    });

    test('writes a Point so versions that only draw circles can read it', () {
      final feature = ZoneGeoJson.encodeFeature(park);
      expect(feature['geometry'], {
        'type': 'Point',
        'coordinates': [-57.5, -28.5],
      });
      expect(feature['properties'], containsPair('radiusMeters', 75000));
    });

    test('reads a MultiPolygon geometry', () {
      final body = jsonEncode({
        'type': 'FeatureCollection',
        'features': [
          {
            'type': 'Feature',
            'properties': {'id': 'a', 'latitude': -28.5, 'longitude': -57.5},
            'geometry': {
              'type': 'MultiPolygon',
              'coordinates': park.boundary,
            },
          },
        ],
      });
      expect(ZoneGeoJson.decode(body).single.boundary, park.boundary);
    });

    test('throws $FormatException when there are no zones', () {
      expect(
        () => ZoneGeoJson.decode('{"features": []}'),
        throwsFormatException,
      );
    });
  });

  group(BundledZonesApiClient, () {
    final zones = const BundledZonesApiClient().zones;

    test('gives every zone its own id', () {
      expect(zones.map((z) => z.id).toSet(), hasLength(zones.length));
    });

    test('has the outlines of the main government and military sites', () {
      for (final id in [
        'site_r2337969', // Casa Rosada
        'site_r2468981', // Congreso
        'site_r3590457', // Campo de Mayo
        'site_r4059019', // Morón
      ]) {
        expect(zones.singleWhere((z) => z.id == id).boundary, isNotNull);
      }
    });

    test('starts the approach surfaces over the ground at 5 km', () {
      final surfaces = zones.where((z) => z.id.startsWith('approach_SABE_13'));
      expect(surfaces, isNotEmpty);
      expect(
        surfaces.map((z) => z.lowerLimitMetersAgl),
        everyElement(inInclusiveRange(60, 500)),
      );
    });

    test('has a boundary for every protected area', () {
      final areas = const BundledZonesApiClient().protectedAreas;
      expect(areas.length, greaterThanOrEqualTo(50));
      expect(areas.where((z) => z.boundary == null), isEmpty);
      expect(areas.map((z) => z.id).toSet(), hasLength(areas.length));
    });
  });
}
