import 'dart:convert';

import 'package:backend/services/notam_service.dart';
import 'package:mocktail/mocktail.dart';
import 'package:test/test.dart';
import 'package:zones_api_client/zones_api_client.dart';

class _MockNotamClient extends Mock implements NotamClient {}

void main() {
  group(NotamService, () {
    const zone = ZoneData(
      id: 'notam_1',
      name: 'NOTAM',
      categoryId: 'restricted',
      latitude: -34,
      longitude: -58,
      radiusMeters: 1000,
      allowedPermissionIds: {'special_permit'},
      details: 'details',
    );
    final start = DateTime.utc(2026, 12, 31);

    late NotamClient client;
    late DateTime now;
    late NotamService service;

    setUp(() {
      client = _MockNotamClient();
      now = start;
      service = NotamService(client: client, now: () => now);
      when(client.fetchAll).thenAnswer(
        (_) async => (zones: [zone], withoutArea: ['A2/2026']),
      );
    });

    test('dates the list by when it was read', () async {
      final feed = (await service.getFeed())!;
      expect(ZoneGeoJson.decode(feed), [zone]);
      expect(
        (jsonDecode(feed) as Map)['dataUpdatedAt'],
        start.toIso8601String(),
      );
    });

    test('reads ANAC again only after an hour', () async {
      await service.getFeed();
      now = start.add(const Duration(minutes: 59));
      await service.getFeed();
      verify(client.fetchAll).called(1);

      now = start.add(NotamService.refreshAfter);
      await service.getFeed();
      verify(client.fetchAll).called(1);
    });

    test('reads once for requests that arrive together', () async {
      await [service.getFeed(), service.getFeed()].wait;
      verify(client.fetchAll).called(1);
    });

    test('keeps the old list with its date when ANAC fails', () async {
      final first = await service.getFeed();
      when(client.fetchAll).thenThrow(const NotamException('offline'));
      now = start.add(const Duration(hours: 2));
      expect(await service.getFeed(), first);
    });

    test('has nothing until ANAC answers, and waits to retry', () async {
      when(client.fetchAll).thenThrow(const NotamException('offline'));
      expect(await service.getFeed(), isNull);
      expect(await service.getFeed(), isNull);
      verify(client.fetchAll).called(1);
    });

    test('serves an empty list as a list', () async {
      when(client.fetchAll).thenAnswer(
        (_) async => (zones: <ZoneData>[], withoutArea: <String>[]),
      );
      expect(await service.getFeed(), isNotNull);
    });
  });
}
