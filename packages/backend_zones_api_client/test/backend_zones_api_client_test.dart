@Tags(['skip_very_good_optimization'])
library;

import 'dart:convert';

import 'package:backend_zones_api_client/backend_zones_api_client.dart';
import 'package:http/http.dart' as http;
import 'package:mocktail/mocktail.dart';
import 'package:storage/storage.dart';
import 'package:test/test.dart';

class _MockHttpClient extends Mock implements http.Client {}

class _MockStorage extends Mock implements Storage {}

void main() {
  late http.Client httpClient;
  late Storage storage;

  setUpAll(() {
    registerFallbackValue(Uri.parse('http://localhost'));
  });

  setUp(() {
    httpClient = _MockHttpClient();
    storage = _MockStorage();
    when(() => storage.read(any())).thenReturn(null);
    when(() => storage.write(any(), any())).thenAnswer((_) async {});
  });

  test('fetchZones works without auth token', () async {
    final geojson = jsonEncode({
      'type': 'FeatureCollection',
      'features': [
        {
          'type': 'Feature',
          'properties': {
            'id': 'zone_1',
            'name': 'Test',
            'categoryId': 'restricted',
            'radiusMeters': 1000,
            'allowedPermissionIds': ['recreational'],
            'details': 'x',
          },
          'geometry': {
            'type': 'Point',
            'coordinates': [-58.4, -34.6],
          },
        },
      ],
    });

    when(
      () => httpClient.get(
        any(),
        headers: any(named: 'headers'),
      ),
    ).thenAnswer(
      (_) async => http.Response(geojson, 200, headers: {'etag': '"v1"'}),
    );

    final client = BackendZonesApiClient(
      baseUrl: Uri.parse('http://localhost:8080'),
      storage: storage,
      httpClient: httpClient,
    );

    final zones = await client.fetchZones();
    expect(zones, hasLength(1));
  });

  test('fetchZones stores etag and parses features', () async {
    final geojson = jsonEncode({
      'type': 'FeatureCollection',
      'features': [
        {
          'type': 'Feature',
          'properties': {
            'id': 'zone_1',
            'name': 'Test',
            'categoryId': 'restricted',
            'radiusMeters': 1000,
            'allowedPermissionIds': ['recreational'],
            'details': 'x',
          },
          'geometry': {
            'type': 'Point',
            'coordinates': [-58.4, -34.6],
          },
        },
      ],
    });

    when(
      () => httpClient.get(
        any(),
        headers: any(named: 'headers'),
      ),
    ).thenAnswer(
      (_) async => http.Response(
        geojson,
        200,
        headers: {
          'etag': '"v1"',
          'x-zone-version': 'v1',
          'x-zone-updated-at': '2026-06-02T12:00:00Z',
        },
      ),
    );

    final client = BackendZonesApiClient(
      baseUrl: Uri.parse('http://localhost:8080'),
      accessTokenProvider: () async => 'token',
      storage: storage,
      httpClient: httpClient,
    );

    final zones = await client.fetchZones();
    expect(zones, hasLength(1));
    expect(zones.first.id, 'zone_1');
    verify(() => storage.write('zone_feed_etag', '"v1"')).called(1);
  });

  test('parses Polygon geometry into the boundary', () async {
    final geojson = jsonEncode({
      'type': 'FeatureCollection',
      'features': [
        {
          'type': 'Feature',
          'properties': {
            'id': 'ctr_1',
            'name': 'CTR',
            'categoryId': 'controlled_airspace',
            'latitude': -34.5,
            'longitude': -58.5,
            'radiusMeters': 8000,
            'allowedPermissionIds': ['controlled'],
            'details': 'x',
          },
          'geometry': {
            'type': 'Polygon',
            'coordinates': [
              [
                [-59.0, -34.0],
                [-58.0, -34.0],
                [-58.0, -35.0],
                [-59.0, -35.0],
                [-59.0, -34.0],
              ],
            ],
          },
        },
      ],
    });

    when(
      () => httpClient.get(any(), headers: any(named: 'headers')),
    ).thenAnswer((_) async => http.Response(geojson, 200));

    final client = BackendZonesApiClient(
      baseUrl: Uri.parse('http://localhost:8080'),
      storage: storage,
      httpClient: httpClient,
    );

    final zones = await client.fetchZones();
    expect(zones, hasLength(1));
    final zone = zones.first;
    // Centre comes from properties, not the geometry.
    expect(zone.latitude, -34.5);
    expect(zone.longitude, -58.5);
    // Ring preserved as [lon, lat] pairs, including the closing vertex.
    final ring = zone.boundary!.single.single;
    expect(ring.first, [-59.0, -34.0]);
    expect(ring, hasLength(5));
  });

  test('reads back the zones it saved when the server fails', () async {
    final saved = <String, String>{};
    when(() => storage.write(any(), any())).thenAnswer((call) async {
      saved[call.positionalArguments[0] as String] =
          call.positionalArguments[1] as String;
    });
    when(() => storage.read(any())).thenAnswer(
      (call) => saved[call.positionalArguments[0] as String],
    );
    final geojson = jsonEncode({
      'features': [
        {
          'properties': {'id': 'zone_1', 'name': 'Peñón', 'radiusMeters': 1000},
          'geometry': {
            'type': 'Point',
            'coordinates': [-58.4, -34.6],
          },
        },
      ],
    });
    when(
      () => httpClient.get(any(), headers: any(named: 'headers')),
    ).thenAnswer(
      (_) async => http.Response.bytes(
        utf8.encode(geojson),
        200,
        headers: {'content-type': 'application/geo+json'},
      ),
    );
    final client = BackendZonesApiClient(
      baseUrl: Uri.parse('http://localhost:8080'),
      storage: storage,
      httpClient: httpClient,
    );
    final downloaded = await client.fetchZones();
    expect(downloaded.single.name, 'Peñón');

    when(
      () => httpClient.get(any(), headers: any(named: 'headers')),
    ).thenAnswer((_) async => http.Response('', 500));
    expect(await client.fetchZones(), downloaded);
  });

  group('fetchNotams', () {
    const feed = '{"dataUpdatedAt":"2026-12-31T10:00:00.000Z","features":[]}';

    BackendZonesApiClient client() => BackendZonesApiClient(
          baseUrl: Uri.parse('http://localhost:8080'),
          storage: storage,
          httpClient: httpClient,
        );

    test('reads an empty list as checked', () async {
      when(() => httpClient.get(any()))
          .thenAnswer((_) async => http.Response(feed, 200));
      final notams = (await client().fetchNotams())!;
      expect(notams.zones, isEmpty);
      expect(notams.checkedAt, DateTime.utc(2026, 12, 31, 10));
    });

    test('is null when the server has none and none were saved', () async {
      when(() => httpClient.get(any()))
          .thenAnswer((_) async => http.Response('', 503));
      expect(await client().fetchNotams(), isNull);
    });

    test('uses the saved list, with its date, without a connection', () async {
      when(() => httpClient.get(any()))
          .thenThrow(http.ClientException('offline'));
      when(() => storage.read('notam_feed_body')).thenReturn(feed);
      final notams = (await client().fetchNotams())!;
      expect(notams.checkedAt, DateTime.utc(2026, 12, 31, 10));
    });
  });
}
