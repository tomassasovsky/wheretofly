import 'package:flight_rules_repository/flight_rules_repository.dart';
import 'package:test/test.dart';
import 'package:zones_api_client/zones_api_client.dart';

void main() {
  group('FlightRulesRepository.load', () {
    const bundledOnly = ZoneData(
      id: 'bundled_only',
      name: 'Bundled',
      categoryId: 'prohibited',
      latitude: -34.6,
      longitude: -58.4,
      radiusMeters: 1000,
      allowedPermissionIds: {},
      details: 'bundled',
    );

    const liveOnly = ZoneData(
      id: 'live_only',
      name: 'Live',
      categoryId: 'restricted',
      latitude: -34.5,
      longitude: -58.5,
      radiusMeters: 2000,
      allowedPermissionIds: {'special_permit'},
      details: 'live',
    );

    const parkCircle = ZoneData(
      id: 'park_old',
      name: 'Park',
      categoryId: 'national_park',
      latitude: -27.93,
      longitude: -59.07,
      radiusMeters: 25000,
      allowedPermissionIds: {'special_permit'},
      details: 'circle',
    );

    const parkBoundary = ZoneData(
      id: 'park_official',
      name: 'Park',
      categoryId: 'national_park',
      latitude: -28.5,
      longitude: -57.5,
      radiusMeters: 75000,
      allowedPermissionIds: {'special_permit'},
      details: 'boundary',
      boundary: [
        [
          [
            [-58, -29],
            [-57, -29],
            [-57, -28],
            [-58, -28],
          ],
        ],
      ],
    );

    test('returns backend feed zones when available', () async {
      final repo = await FlightRulesRepository.load(
        feed: _StubFeed([liveOnly]),
        offlineFallback: _StubBundled([bundledOnly]),
      );

      final ids = repo.zones.map((z) => z.id).toSet();
      expect(ids, {'live_only'});
    });

    test('falls back to bundled snapshot when feed is empty', () async {
      final repo = await FlightRulesRepository.load(
        feed: _StubFeed(const []),
        offlineFallback: _StubBundled([bundledOnly]),
      );

      final ids = repo.zones.map((z) => z.id).toSet();
      expect(ids, {'bundled_only'});
    });

    test('replaces park circles from an old feed with the boundaries',
        () async {
      final repo = await FlightRulesRepository.load(
        feed: _StubFeed([liveOnly, parkCircle]),
        offlineFallback: _StubBundled([], protectedAreas: [parkBoundary]),
      );

      final ids = repo.zones.map((z) => z.id).toSet();
      expect(ids, {'live_only', 'park_official'});
    });

    test('keeps the parks of a feed that has boundaries', () async {
      final repo = await FlightRulesRepository.load(
        feed: _StubFeed([liveOnly, parkBoundary]),
        offlineFallback: _StubBundled(
          [],
          protectedAreas: const BundledZonesApiClient().protectedAreas,
        ),
      );

      final ids = repo.zones.map((z) => z.id).toSet();
      expect(ids, {'live_only', 'park_official'});
    });

    group('zonesAreOutdated', () {
      final now = DateTime.utc(2026, 12, 31);

      test('is false for a feed checked recently', () async {
        final repo = await FlightRulesRepository.load(
          feed: _StubFeed([liveOnly], updatedAt: DateTime.utc(2026, 12, 20)),
          offlineFallback: _StubBundled([]),
          now: () => now,
        );
        expect(repo.zonesAreOutdated, isFalse);
      });

      test('is true for a feed of unknown age', () async {
        final repo = await FlightRulesRepository.load(
          feed: _StubFeed([liveOnly]),
          offlineFallback: _StubBundled([]),
          now: () => now,
        );
        expect(repo.zonesAreOutdated, isTrue);
      });

      test('uses the snapshot date when it falls back to bundled zones',
          () async {
        final repo = await FlightRulesRepository.load(
          feed: _StubFeed([], updatedAt: now),
          offlineFallback: _StubBundled([bundledOnly]),
          now: () => now,
        );
        expect(repo.zonesDate, const BundledZonesApiClient().snapshotDate);
        expect(repo.zonesAreOutdated, isTrue);
      });
    });
  });
}

class _StubBundled extends BundledZonesApiClient {
  _StubBundled(this._zones, {this.protectedAreas = const []});

  final List<ZoneData> _zones;

  @override
  final List<ZoneData> protectedAreas;

  @override
  Future<List<ZoneData>> fetchZones() async => _zones;
}

class _StubFeed implements ZonesFeedClient {
  _StubFeed(this._zones, {this.updatedAt});

  final List<ZoneData> _zones;
  final DateTime? updatedAt;

  @override
  ZoneFeedMetadata get lastMetadata => ZoneFeedMetadata(updatedAt: updatedAt);

  @override
  Future<List<ZoneData>> fetchZones() async => _zones;
}
