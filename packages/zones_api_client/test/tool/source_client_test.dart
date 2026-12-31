import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:test/test.dart';

import '../../tool/src/source_client.dart';

void main() {
  group(SourceClient, () {
    final url = Uri.parse('https://example.com/list');
    late List<Duration> waits;
    late int requests;

    setUp(() {
      waits = [];
      requests = 0;
    });

    SourceClient build(http.Response Function(int request) answer) =>
        SourceClient(
          client: MockClient((_) async => answer(requests++)),
          wait: (duration) async => waits.add(duration),
          now: () => DateTime.utc(2027, 1, 10),
        );

    Matcher throwsHttp(String message) => throwsA(
          isA<HttpException>()
              .having((error) => error.message, 'message', contains(message)),
        );

    test('asks again after a wait when the source is busy', () async {
      final client = build(
        (request) =>
            request == 0 ? http.Response('', 429) : http.Response('zones', 200),
      );
      expect(utf8.decode(await client.get(url)), 'zones');
      expect(waits, [const Duration(minutes: 1)]);
    });

    test('gives up after three requests', () async {
      final client = build((_) => http.Response('', 503));
      await expectLater(client.get(url), throwsHttp('HTTP 503'));
      expect(requests, 3);
      expect(waits, hasLength(2));
    });

    test('gives up when there is no connection', () async {
      final client = build((_) => throw const SocketException('timed out'));
      await expectLater(client.get(url), throwsHttp('timed out'));
      expect(requests, 3);
    });

    test('does not ask again for a page that is not there', () async {
      final client = build((_) => http.Response('', 404));
      await expectLater(client.get(url), throwsHttp('HTTP 404'));
      expect(requests, 1);
    });

    group('overpass', () {
      http.Response answer({
        String copiedAt = '2027-01-09T00:00:00Z',
        String? remark,
      }) =>
          http.Response(
            jsonEncode({
              'osm3s': {'timestamp_osm_base': copiedAt},
              'elements': [
                {'id': 1},
              ],
              if (remark != null) 'remark': remark,
            }),
            200,
          );

      test('gives the elements', () async {
        final client = build((_) => answer());
        expect(await client.overpass('q'), [
          {'id': 1},
        ]);
      });

      test('fails when the query ran out of time', () async {
        final client = build((_) => answer(remark: 'Query timed out'));
        await expectLater(client.overpass('q'), throwsHttp('timed out'));
      });

      test('fails when its copy of the map is old', () async {
        final client = build((_) => answer(copiedAt: '2027-01-01T00:00:00Z'));
        await expectLater(client.overpass('q'), throwsHttp('2027-01-01'));
      });
    });

    group('ign', () {
      http.Response answer(int matched) => http.Response(
            jsonEncode({
              'numberMatched': matched,
              'features': [
                {'id': 1},
              ],
            }),
            200,
          );

      test('gives the features', () async {
        expect(await build((_) => answer(1)).ign('layer'), hasLength(1));
      });

      test('fails when the layer comes incomplete', () async {
        await expectLater(
          build((_) => answer(2)).ign('layer'),
          throwsHttp('1 of 2'),
        );
      });
    });
  });
}
