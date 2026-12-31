import 'dart:math' as math;

import 'package:test/test.dart';
import 'package:zones_api_client/src/aerodrome_runways.g.dart';
import 'package:zones_api_client/src/geo.dart';
import 'package:zones_api_client/src/madhel_zone_mapper.dart';
import 'package:zones_api_client/src/models/zone_data.dart';
import 'package:zones_api_client/src/zone_permission_ids.dart';

Map<String, dynamic> _entry(String localId, String name) => {
      'local_identifier': localId,
      'human_readable_identifier': name,
      'the_geom': {
        'geometry': {
          'coordinates': [-58.4, -34.5],
        },
      },
    };

/// Every point of the outline is 5 km from the nearest threshold.
void _expectFiveKmFromThresholds(ZoneData zone, String localId) {
  final thresholds = aerodromeThresholds[localId]!.points;
  final distances = [
    for (final point in zone.boundary!.single.single)
      thresholds
          .map((threshold) => Geo.distanceMeters(threshold, point))
          .reduce(math.min),
  ];
  expect(distances, everyElement(closeTo(5000, 3)));
}

void main() {
  group(MadhelZoneMapper, () {
    group('fromListEntry', () {
      test('covers 5 km from the runway ends of an uncontrolled aerodrome', () {
        final zone = MadhelZoneMapper.fromListEntry(
          _entry('ACM', 'LA CURA MALAL - (ACM) - DRCE - PRIVADO NO CONTROLADO'),
        ).single;

        expect(zone.id, 'madhel_ACM');
        expect(zone.categoryId, 'restricted');
        _expectFiveKmFromThresholds(zone, 'ACM');
        expect(zone.hasVerticalLimits, isFalse);
        expect(zone.allowedPermissionIds, ZonePermissionIds.siteClearanceOnly);
      });

      test('applies the same distance to a controlled aerodrome', () {
        final zone = MadhelZoneMapper.fromListEntry(
          _entry('AER', 'AEROPARQUE - (AER / SABE) - PÚBLICO CONTROLADO'),
        ).single;

        expect(zone.categoryId, 'controlled_airspace');
        _expectFiveKmFromThresholds(zone, 'AER');
        expect(zone.details, contains('publicados en la AIP'));
        expect(zone.allowedPermissionIds, ZonePermissionIds.siteClearanceOnly);
      });

      test('adds a margin when the runway is not known', () {
        final zone = MadhelZoneMapper.fromListEntry(
          _entry('ZZZ', 'TEST - (ZZZ) - PRIVADO NO CONTROLADO'),
        ).single;
        expect(zone.radiusMeters, 5850);
        expect(zone.boundary, isNull);
        expect(zone.details, contains('no figura en ninguna fuente'));
      });

      test('maps a heliport to 1 NM, and to 2 NM above 150 ft', () {
        final zones = MadhelZoneMapper.fromListEntry(
          _entry('HNP', 'HOSPITAL GARRAHAN - (HNP) - PÚBLICO NO CONTROLADO'),
        );

        expect(zones.map((z) => z.id), ['madhel_HNP', 'madhel_HNP_outer']);
        final [inner, outer] = zones;
        expect(inner.radiusMeters, 1852);
        expect(inner.hasVerticalLimits, isFalse);
        expect(outer.radiusMeters, 3704);
        expect(outer.lowerLimitMetersAgl, closeTo(45.72, 0.001));
      });

      test('treats an aerodrome whose code starts with H as an aerodrome', () {
        final zones = MadhelZoneMapper.fromListEntry(
          _entry('HDS', 'HENDERSON - (HDS) - DRCE - PÚBLICO NO CONTROLADO'),
        );
        expect(zones.single.radiusMeters, greaterThan(5000));
      });

      for (final mark in ['CLSD', 'CERRADO', 'INHABILITADO']) {
        test('skips a site marked $mark', () {
          expect(
            MadhelZoneMapper.fromListEntry(
              _entry('XYZ', 'TEST - [** $mark **]'),
            ),
            isEmpty,
          );
        });
      }

      test('skips an entry without coordinates', () {
        expect(
          MadhelZoneMapper.fromListEntry({
            'local_identifier': 'BAD',
            'human_readable_identifier': 'Bad entry',
          }),
          isEmpty,
        );
      });
    });
  });
}
