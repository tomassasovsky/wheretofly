import 'package:flight_rules_repository/flight_rules_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:where_to_fly/map/cubit/map_cubit.dart';
import 'package:where_to_fly/map/height_advice.dart';
import 'package:zones_api_client/zones_api_client.dart';

import 'helpers/test_zones.dart';

void main() {
  ZoneData zoneData(String id, {double? fromMetersAgl}) => ZoneData(
        id: id,
        name: id,
        categoryId: 'restricted',
        latitude: testPoint.latitude,
        longitude: testPoint.longitude,
        radiusMeters: 5000,
        allowedPermissionIds: const {'special_permit'},
        details: 'Details',
        lowerLimitMetersAgl: fromMetersAgl,
      );

  group(HeightAdvice, () {
    test('stays one metre below a limit, also with decimals', () {
      expect(
        HeightAdvice.highestMetersBelow(testZone('a', fromMetersAgl: 60)),
        59,
      );
      expect(
        HeightAdvice.highestMetersBelow(testZone('b', fromMetersAgl: 60.96)),
        60,
      );
      expect(HeightAdvice.startOf(testZone('c', fromMetersAgl: 60.96)), 60);
    });

    test('is not given when a zone starts at the ground', () {
      expect(
        HeightAdvice.lowestStarting(
          [testZone('a', fromMetersAgl: 60), testZone('b')],
          aboveMeters: 0,
        ),
        isNull,
      );
    });
  });

  group('MapCubit', () {
    MapCubit cubitWith(List<ZoneData> zones) {
      final cubit = MapCubit(
        FlightRulesRepository.fromZoneData(
          zones,
          zonesDate: DateTime.now(),
        ),
      );
      addTearDown(cubit.close);
      return cubit;
    }

    test('offers the height below a zone, and using it changes the answer', () {
      final cubit = cubitWith([zoneData('above', fromMetersAgl: 60)])
        ..checkPoint(testPoint);

      expect(cubit.state.assessment!.status, VerdictStatus.blocked);
      final advice = cubit.state.heightAdvice!;
      expect(advice.maxMetersAgl, 59);
      expect(advice.status, VerdictStatus.allowed);

      cubit.selectAltitudeRange(
        advice.minMetersAgl.toDouble(),
        advice.maxMetersAgl.toDouble(),
      );
      expect(cubit.state.assessment!.status, VerdictStatus.allowed);
      expect(cubit.state.heightAdvice, isNull);
    });

    test('offers no height when another zone blocks from the ground', () {
      final cubit = cubitWith([
        zoneData('above', fromMetersAgl: 60),
        zoneData('ground'),
      ])
        ..checkPoint(testPoint);

      expect(cubit.state.assessment!.status, VerdictStatus.blocked);
      expect(cubit.state.heightAdvice, isNull);
    });
  });
}
