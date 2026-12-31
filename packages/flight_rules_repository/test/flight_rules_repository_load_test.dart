import 'package:flight_rules_repository/flight_rules_repository.dart';
import 'package:latlong2/latlong.dart';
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

    final snapshot = DateTime.utc(2026, 12, 31);
    final newer = snapshot.add(const Duration(days: 1));
    final older = snapshot.subtract(const Duration(days: 1));

    Future<Set<String>> idsOf(_StubFeed feed, {bool savedOnly = false}) async {
      final repo = await FlightRulesRepository.load(
        feed: feed,
        offlineFallback: _StubBundled([bundledOnly], snapshotDate: snapshot),
        savedOnly: savedOnly,
      );
      return repo.zones.map((z) => z.id).toSet();
    }

    test('uses the feed when it is newer than the bundled zones', () async {
      expect(await idsOf(_StubFeed([liveOnly], updatedAt: newer)), {
        'live_only',
      });
    });

    test('keeps the bundled zones when the feed is older', () async {
      final repo = await FlightRulesRepository.load(
        feed: _StubFeed([liveOnly], updatedAt: older),
        offlineFallback: _StubBundled([bundledOnly], snapshotDate: snapshot),
      );

      expect(repo.zones.map((z) => z.id), ['bundled_only']);
      expect(repo.zonesDate, snapshot);
    });

    test('keeps the bundled zones when the age of the feed is unknown',
        () async {
      expect(await idsOf(_StubFeed([liveOnly])), {'bundled_only'});
    });

    test('falls back to bundled snapshot when feed is empty', () async {
      expect(await idsOf(_StubFeed([], updatedAt: newer)), {'bundled_only'});
    });

    test('does not use a feed that describes parks as circles', () async {
      expect(
        await idsOf(_StubFeed([liveOnly, parkCircle], updatedAt: newer)),
        {'bundled_only'},
      );
      expect(
        await idsOf(_StubFeed([liveOnly, parkBoundary], updatedAt: newer)),
        {'live_only', 'park_official'},
      );
    });

    group('with savedOnly', () {
      test('takes the saved zones without using the network', () async {
        final feed = _StubFeed([], saved: [liveOnly], updatedAt: newer);

        expect(await idsOf(feed, savedOnly: true), {'live_only'});
        expect(feed.requests, 0);
      });

      test('does not even read saved zones that are not newer', () async {
        final feed = _StubFeed([], saved: [liveOnly], updatedAt: snapshot);

        expect(await idsOf(feed, savedOnly: true), {'bundled_only'});
        expect(feed.savedReads, 0);
      });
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
        final snapshotDate = const BundledZonesApiClient().snapshotDate;
        final later = snapshotDate.add(const Duration(days: 29));
        final repo = await FlightRulesRepository.load(
          feed: _StubFeed([], updatedAt: later),
          offlineFallback: _StubBundled([bundledOnly]),
          now: () => later,
        );
        expect(repo.zonesDate, snapshotDate);
        expect(repo.zonesAreOutdated, isTrue);
      });
    });

    group('temporary restrictions', () {
      final now = DateTime.utc(2026, 12, 31, 12);
      final notam = ZoneData(
        id: 'notam_1',
        name: 'NOTAM',
        categoryId: 'restricted',
        latitude: -40,
        longitude: -65,
        radiusMeters: 1000,
        allowedPermissionIds: const {'special_permit'},
        details: 'notam',
        activeFrom: now,
        activeTo: now.add(const Duration(hours: 2)),
      );

      Future<FlightRulesRepository> load({
        required Duration later,
        DateTime? checkedAt,
      }) =>
          FlightRulesRepository.load(
            feed: _StubFeed(
              [liveOnly],
              updatedAt: now,
              notams: checkedAt == null
                  ? null
                  : (zones: [notam], checkedAt: checkedAt),
            ),
            offlineFallback: _StubBundled([]),
            now: () => now.add(later),
          );

      FlightAssessment assess(FlightRulesRepository repo) => repo.assess(
            const LatLng(-40, -65),
            PermissionLevel.recreational,
            FlightModality.vlos,
          );

      test('block while they are active', () async {
        final repo =
            await load(later: const Duration(hours: 1), checkedAt: now);
        expect(assess(repo).status, VerdictStatus.blocked);
      });

      test('stop counting when they end', () async {
        final repo =
            await load(later: const Duration(hours: 3), checkedAt: now);
        expect(repo.zones.map((z) => z.id), ['live_only']);
        expect(assess(repo).status, VerdictStatus.allowed);
        expect(assess(repo).reasons, isEmpty);
      });

      test('say so when they were not read, or a day ago', () async {
        for (final repo in [
          await load(later: Duration.zero),
          await load(later: const Duration(hours: 25), checkedAt: now),
        ]) {
          expect(assess(repo).reasons, [VerdictReason.notamsNotChecked]);
        }
      });
    });
  });
}

class _StubBundled extends BundledZonesApiClient {
  _StubBundled(this._zones, {DateTime? snapshotDate})
      : _snapshotDate = snapshotDate;

  final List<ZoneData> _zones;
  final DateTime? _snapshotDate;

  @override
  DateTime get snapshotDate => _snapshotDate ?? super.snapshotDate;

  @override
  Future<List<ZoneData>> fetchZones() async => _zones;
}

class _StubFeed implements ZonesFeedClient {
  _StubFeed(
    this._zones, {
    this.saved = const [],
    this.updatedAt,
    this.notams,
  });

  final List<ZoneData> _zones;
  final List<ZoneData> saved;
  int requests = 0;
  int savedReads = 0;
  final DateTime? updatedAt;
  final ({List<ZoneData> zones, DateTime checkedAt})? notams;

  @override
  Future<({List<ZoneData> zones, DateTime checkedAt})?> fetchNotams() async {
    requests++;
    return notams;
  }

  @override
  Future<({List<ZoneData> zones, DateTime checkedAt})?> cachedNotams() async =>
      notams;

  @override
  Future<List<ZoneData>> cachedZones() async {
    savedReads++;
    return saved;
  }

  @override
  ZoneFeedMetadata get lastMetadata => ZoneFeedMetadata(updatedAt: updatedAt);

  @override
  Future<List<ZoneData>> fetchZones() async {
    requests++;
    return _zones;
  }
}
