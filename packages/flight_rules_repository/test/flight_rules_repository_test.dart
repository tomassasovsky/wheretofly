import 'package:flight_rules_repository/flight_rules_repository.dart';
import 'package:latlong2/latlong.dart';
import 'package:test/test.dart';
import 'package:zones_api_client/src/zone_permission_ids.dart';
import 'package:zones_api_client/zones_api_client.dart';

void main() {
  group('FlightRulesRepository', () {
    late FlightRulesRepository repository;

    // Far out in the Atlantic — no restricted zones.
    const openSea = LatLng(-38, -50);
    // Plaza de Mayo — prohibited for everyone.
    const plazaDeMayo = LatLng(-34.6080, -58.3702);
    // Aeroparque — controlled airspace.
    const aeroparque = LatLng(-34.5592, -58.4156);
    // Hipólito Vieytes 1025, Barracas — inside SAR 01 and CTR Aeroparque.
    const vieytes1025 = LatLng(-34.6421985, -58.3797108);

    setUp(() {
      const bundled = BundledZonesApiClient();
      repository = FlightRulesRepository(now: () => bundled.snapshotDate);
    });

    test('maps the data client into domain zones', () {
      expect(repository.zones, isNotEmpty);
      expect(repository.zones.first, isA<FlyZone>());
    });

    test('open area + VLOS is allowed for any permission', () {
      final result = repository.assess(
        openSea,
        PermissionLevel.recreational,
        FlightModality.vlos,
      );
      expect(result.verdict, FlightVerdict.allowed);
      expect(result.zones, isEmpty);
    });

    test('BVLOS/FPV requires authorization even in open area', () {
      final result = repository.assess(
        openSea,
        PermissionLevel.recreational,
        FlightModality.bvlosFpv,
      );
      expect(result.modalityAllowed, isFalse);
      expect(result.verdict, FlightVerdict.notAllowed);
    });

    test('prohibited zone is not allowed even with special permit', () {
      final result = repository.assess(
        plazaDeMayo,
        PermissionLevel.specialPermit,
        FlightModality.vlos,
      );
      expect(result.verdict, FlightVerdict.notAllowed);
      expect(result.blockingZones, isNotEmpty);
    });

    test('mid-altitude zone overlaps climb 0–122 m AGL', () {
      final repo = FlightRulesRepository.fromZoneData([
        const ZoneData(
          id: 'mid_slice',
          name: 'MID ALTITUDE',
          categoryId: 'restricted',
          latitude: -34.55,
          longitude: -58.65,
          radiusMeters: 5000,
          allowedPermissionIds: {'special_permit'},
          details: 'test',
          lowerLimitMetersAgl: 50,
          upperLimitMetersAgl: 80,
        ),
      ]);
      const point = LatLng(-34.55, -58.65);
      final result = repo.assess(
        point,
        PermissionLevel.registeredPilot,
        FlightModality.evlos,
      );
      expect(result.zones, hasLength(1));
      expect(result.verdict, FlightVerdict.notAllowed);
    });

    test('high MSL floor excludes zone at 122 m AGL', () {
      final repo = FlightRulesRepository.fromZoneData([
        const ZoneData(
          id: 'high_tma',
          name: 'TMA HIGH FLOOR',
          categoryId: 'controlled_airspace',
          latitude: -34.55,
          longitude: -58.65,
          radiusMeters: 50000,
          allowedPermissionIds: {'special_permit'},
          details: 'test',
          lowerLimitMetersMsl: 914.4, // 3000 ft MSL
        ),
      ]);
      const point = LatLng(-34.55, -58.65);
      final result = repo.assess(
        point,
        PermissionLevel.registeredPilot,
        FlightModality.evlos,
      );
      expect(result.zones, isEmpty);
      expect(result.skippedByAltitude, hasLength(1));
      expect(result.verdict, FlightVerdict.allowed);
    });

    test('controlled airspace needs a case-by-case permit', () {
      VerdictStatus statusFor(PermissionLevel permission) =>
          repository.assess(aeroparque, permission, FlightModality.vlos).status;

      expect(
        statusFor(PermissionLevel.recreational),
        VerdictStatus.blocked,
      );
      expect(
        statusFor(PermissionLevel.authorizedCommercial),
        VerdictStatus.blocked,
      );
      expect(
        statusFor(PermissionLevel.specialPermit),
        VerdictStatus.conditional,
      );
    });

    test('Barracas is inside SAR 01 and the Aeroparque control zone', () {
      final result = repository.assess(
        vieytes1025,
        PermissionLevel.authorizedCommercial,
        FlightModality.vlos,
      );

      expect(result.status, VerdictStatus.blocked);
      expect(result.minimumRequiredPermission, PermissionLevel.specialPermit);
      expect(
        result.blockingZones.map((z) => z.id),
        containsAll(['aip_sar01', 'aip_ctr_sabe']),
      );
    });

    test('the presidential residence is closed to drones', () {
      final result = repository.assess(
        const LatLng(-34.5145, -58.4856),
        PermissionLevel.specialPermit,
        FlightModality.vlos,
      );
      expect(result.status, VerdictStatus.blocked);
      expect(result.blockingZones.map((z) => z.id), contains('aip_sar10'));
    });

    group('between 1 and 2 NM from a heliport', () {
      // 2.5 km north of the heliport.
      const point = LatLng(-37.4775, -65.5);
      late FlightRulesRepository heliport;

      setUp(() {
        ZoneData zone(String id, double radius, {double? lower}) => ZoneData(
              id: id,
              name: id,
              categoryId: 'restricted',
              latitude: -37.5,
              longitude: -65.5,
              radiusMeters: radius,
              lowerLimitMetersAgl: lower,
              allowedPermissionIds: ZonePermissionIds.siteClearanceOnly,
              details: '',
            );
        heliport = FlightRulesRepository.fromZoneData([
          zone('madhel_HXX', 1852),
          zone('madhel_HXX_outer', 3704, lower: 45.72),
        ]);
      });

      VerdictStatus statusUpTo(double meters) => heliport
          .assess(
            point,
            PermissionLevel.recreational,
            FlightModality.vlos,
            altitudeRange: AltitudeRange(minMetersAgl: 0, maxMetersAgl: meters),
          )
          .status;

      test('blocks a flight above 150 ft', () {
        expect(statusUpTo(122), VerdictStatus.blocked);
      });

      test('allows a flight below 150 ft', () {
        expect(statusUpTo(45), VerdictStatus.allowed);
      });
    });
  });

  group('FlightRulesRepository verdict status', () {
    const point = LatLng(-34.55, -58.65);

    test('empty repository yields uncertain with zoneDataUnavailable', () {
      final repo = FlightRulesRepository.fromZoneData([]);
      final result = repo.assess(
        point,
        PermissionLevel.recreational,
        FlightModality.vlos,
      );

      expect(result.status, VerdictStatus.uncertain);
      expect(result.reasons, [VerdictReason.zoneDataUnavailable]);
      // Conservative legacy mapping — never a silent false "allowed".
      expect(result.verdict, FlightVerdict.notAllowed);
    });

    test('clear open area yields allowed with no reasons', () {
      final repo = FlightRulesRepository.fromZoneData(
        [
          const ZoneData(
            id: 'far',
            name: 'FAR',
            categoryId: 'restricted',
            latitude: -10,
            longitude: -10,
            radiusMeters: 1000,
            allowedPermissionIds: {'recreational'},
            details: 'test',
          ),
        ],
        notamsDate: DateTime.now(),
      );
      final result = repo.assess(
        point,
        PermissionLevel.recreational,
        FlightModality.vlos,
      );

      expect(result.status, VerdictStatus.allowed);
      expect(result.reasons, isEmpty);
    });

    test('flyable overlapping zone yields conditional', () {
      final repo = FlightRulesRepository.fromZoneData([
        const ZoneData(
          id: 'ctr',
          name: 'CTR',
          categoryId: 'controlled_airspace',
          latitude: -34.55,
          longitude: -58.65,
          radiusMeters: 5000,
          allowedPermissionIds: {'authorized_commercial', 'special_permit'},
          details: 'test',
        ),
      ]);
      final result = repo.assess(
        point,
        PermissionLevel.authorizedCommercial,
        FlightModality.vlos,
      );

      expect(result.status, VerdictStatus.conditional);
    });

    test('uncovered overlapping zone yields blocked, never uncertain', () {
      final repo = FlightRulesRepository.fromZoneData([
        const ZoneData(
          id: 'ctr',
          name: 'CTR',
          categoryId: 'controlled_airspace',
          latitude: -34.55,
          longitude: -58.65,
          radiusMeters: 5000,
          allowedPermissionIds: {'authorized_commercial'},
          details: 'test',
        ),
      ]);
      final result = repo.assess(
        point,
        PermissionLevel.recreational,
        FlightModality.vlos,
      );

      expect(result.status, VerdictStatus.blocked);
    });

    test('modality block yields blocked even without zone data', () {
      final repo = FlightRulesRepository.fromZoneData([]);
      final result = repo.assess(
        point,
        PermissionLevel.recreational,
        FlightModality.bvlosFpv,
      );

      // Definite modality block is never softened to uncertain.
      expect(result.status, VerdictStatus.blocked);
    });

    test('MSL-limited zone emits reason without forcing uncertain', () {
      final repo = FlightRulesRepository.fromZoneData([
        const ZoneData(
          id: 'high_tma',
          name: 'TMA HIGH FLOOR',
          categoryId: 'controlled_airspace',
          latitude: -34.55,
          longitude: -58.65,
          radiusMeters: 50000,
          allowedPermissionIds: {'special_permit'},
          details: 'test',
          lowerLimitMetersMsl: 914.4,
        ),
      ]);
      final result = repo.assess(
        point,
        PermissionLevel.registeredPilot,
        FlightModality.evlos,
      );

      expect(
        result.reasons,
        contains(VerdictReason.mslGroundElevationUnknown),
      );
      expect(result.status, isNot(VerdictStatus.uncertain));
    });

    group('with zones of a given age', () {
      final checked = DateTime.utc(2026, 6, 2);

      FlightAssessment assessAfter(
        Duration age, {
        PermissionLevel permission = PermissionLevel.authorizedCommercial,
        LatLng at = point,
      }) =>
          FlightRulesRepository.fromZoneData(
            [
              const ZoneData(
                id: 'ctr',
                name: 'CTR',
                categoryId: 'controlled_airspace',
                latitude: -34.55,
                longitude: -58.65,
                radiusMeters: 5000,
                allowedPermissionIds: {'authorized_commercial'},
                details: 'test',
              ),
            ],
            zonesDate: checked,
            notamsDate: checked.add(age),
            now: () => checked.add(age),
          ).assess(at, permission, FlightModality.vlos);

      const clearPoint = LatLng(-38, -50);
      const tooOld = Duration(days: 28, seconds: 1);

      test('keeps a clear answer up to the maximum age', () {
        final result = assessAfter(
          FlightRulesRepository.maxZonesAge,
          at: clearPoint,
        );
        expect(result.status, VerdictStatus.allowed);
        expect(result.reasons, isEmpty);
      });

      test('turns a clear answer into uncertain once outdated', () {
        final result = assessAfter(tooOld, at: clearPoint);
        expect(result.status, VerdictStatus.uncertain);
        expect(result.reasons, [VerdictReason.zoneDataOutdated]);
      });

      test('turns a conditional answer into uncertain once outdated', () {
        expect(assessAfter(tooOld).status, VerdictStatus.uncertain);
      });

      test('keeps a blocked answer blocked once outdated', () {
        expect(
          assessAfter(tooOld, permission: PermissionLevel.recreational).status,
          VerdictStatus.blocked,
        );
      });
    });
  });

  group('FlightRulesRepository national parks', () {
    late FlightRulesRepository repository;

    setUp(() {
      const bundled = BundledZonesApiClient();
      repository = FlightRulesRepository(now: () => bundled.snapshotDate);
    });

    // Places inside each park that the old circles missed.
    const insideParks = {
      'Parque Nacional Los Glaciares': LatLng(-50.4967, -73.1377),
      'Parque Nacional Iberá': LatLng(-28.13, -57.44),
      'Parque Nacional Aconquija': LatLng(-27.312, -65.881),
    };
    for (final MapEntry(key: name, value: point) in insideParks.entries) {
      test('blocks a recreational flight inside $name', () {
        final result = repository.assess(
          point,
          PermissionLevel.recreational,
          FlightModality.vlos,
        );
        expect(result.status, VerdictStatus.blocked);
        expect(result.blockingZones.map((z) => z.name), contains(name));
      });
    }

    test('has no park at the old, wrong position of Iberá', () {
      final zones = repository.zonesAt(const LatLng(-27.93, -59.07));
      expect(
        zones.where((z) => z.category == ZoneCategory.nationalPark),
        isEmpty,
      );
    });
  });
}
