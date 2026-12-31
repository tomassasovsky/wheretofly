import 'dart:convert';
import 'dart:io';

import 'package:backend/config/app_config.dart';
import 'package:backend/db/database.dart';
import 'package:backend/services/zone_ingest_service.dart';
import 'package:backend/services/zone_service.dart';
import 'package:mocktail/mocktail.dart';
import 'package:postgres/postgres.dart';
import 'package:test/test.dart';
import 'package:zones_api_client/zones_api_client.dart';

class _MockDatabase extends Mock implements Database {}

class _MockConnection extends Mock implements Connection {}

class _MockAppConfig extends Mock implements AppConfig {}

class _MockMadhelZonesApiClient extends Mock implements MadhelZonesApiClient {}

void main() {
  late Directory directory;
  late File feed;
  late Database database;
  late ZoneService service;

  const oldFeed = '{"dataUpdatedAt":"2026-06-02T00:00:00Z","features":[]}';
  const newFeed = '{"dataUpdatedAt":"2026-12-31T00:00:00Z","features":[]}';

  setUp(() {
    directory = Directory.systemTemp.createTempSync('zone_service_test');
    feed = File('${directory.path}/zones.geojson')..writeAsStringSync(oldFeed);

    final connection = _MockConnection();
    final empty = Result(
      rows: const [],
      affectedRows: 0,
      schema: ResultSchema(const []),
    );
    when(() => connection.execute(any())).thenAnswer((_) async => empty);
    when(
      () => connection.execute(any(), parameters: any(named: 'parameters')),
    ).thenAnswer((_) async => empty);
    database = _MockDatabase();
    when(() => database.connection).thenReturn(connection);
    final config = _MockAppConfig();
    when(() => config.zoneFeedPath).thenReturn(feed.path);
    service = ZoneService(database: database, config: config);
  });

  tearDown(() => directory.deleteSync(recursive: true));

  group(ZoneService, () {
    group('getFeed', () {
      test('answers not modified while the file is the same', () async {
        final first = await service.getFeed();
        final second = await service.getFeed(ifNoneMatch: first.etag);
        expect(second.notModified, isTrue);
      });

      test('accepts the weak ETag that a compressing proxy sends', () async {
        final first = await service.getFeed();
        final second = await service.getFeed(ifNoneMatch: 'W/${first.etag}');
        expect(second.notModified, isTrue);
      });

      test('sends the new file and date after the file changes', () async {
        final first = await service.getFeed();
        feed.writeAsStringSync(newFeed);
        final second = await service.getFeed(ifNoneMatch: first.etag);

        expect(second.notModified, isFalse);
        expect(second.geojson, newFeed);
        expect(second.updatedAt, DateTime.utc(2026, 12, 31));
      });

      test('has the same file compressed', () async {
        final response = await service.getFeed();
        expect(utf8.decode(gzip.decode(response.compressed!)), oldFeed);
      });

      test(
        'sends the file to clients that have the old version ETag',
        () async {
          final response = await service.getFeed(ifNoneMatch: '"bundled-v1"');
          expect(response.notModified, isFalse);
        },
      );
    });
  });

  group(ZoneIngestService, () {
    test('keeps the published feed when ANAC cannot be reached', () async {
      final madhel = _MockMadhelZonesApiClient();
      when(madhel.fetchZones).thenThrow(const MadhelException('offline'));
      final ingest = ZoneIngestService(
        database: database,
        zoneService: service,
        madhel: madhel,
      );

      await expectLater(
        ingest.ingestAndPublish(outputPath: feed.path),
        throwsA(isA<MadhelException>()),
      );
      expect(feed.readAsStringSync(), oldFeed);
    });

    test('dates the feed by the last check of the AIP zones', () async {
      final madhel = _MockMadhelZonesApiClient();
      when(madhel.fetchZones).thenAnswer((_) async => const []);
      const bundled = BundledZonesApiClient();
      final ingest = ZoneIngestService(
        database: database,
        zoneService: service,
        madhel: madhel,
      );

      await ingest.ingestAndPublish(outputPath: feed.path);

      final published =
          jsonDecode(feed.readAsStringSync()) as Map<String, dynamic>;
      expect(
        DateTime.parse(published['dataUpdatedAt'] as String),
        bundled.aipCheckedAt.toUtc(),
      );
    });
  });
}
