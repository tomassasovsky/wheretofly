import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:test/test.dart';
import 'package:zones_api_client/zones_api_client.dart';

String _page(String region) => '''
<table><tbody id="pibdata"><tr><td id="place"><p>A${region.codeUnitAt(1)}/2026</p></td>
<td id="info"><p>Desde: 2026-03-23 10:00:00</p>
<p>PJE COORD GEO 340000S/0580000W RDO 2NM</p></td></tr></tbody></table>''';

void main() {
  group(NotamClient, () {
    NotamClient client(http.Response Function(String region) answer) =>
        NotamClient(
          httpClient: MockClient((request) async {
            if (request.method == 'GET') {
              return http.Response(
                '',
                200,
                headers: {'set-cookie': 'session=1; path=/'},
              );
            }
            expect(request.url.path, '/notam/pib');
            expect(request.headers['Cookie'], 'session=1');
            return answer(request.bodyFields['indicador']!);
          }),
        );

    test('joins the notices of the five regions', () async {
      final result = await client((region) => http.Response(_page(region), 200))
          .fetchAll();
      expect(result.zones, hasLength(5));
    });

    test('throws $NotamException when one region fails', () {
      final failing = client(
        (region) => region == '-MF'
            ? http.Response('', 500)
            : http.Response(_page(region), 200),
      );
      expect(failing.fetchAll(), throwsA(isA<NotamException>()));
    });

    test('throws $NotamException when the page is not the table', () {
      final changed = client((_) => http.Response('<html></html>', 200));
      expect(changed.fetchAll(), throwsA(isA<NotamException>()));
    });

    test('throws $NotamException without a connection', () {
      final offline = NotamClient(
        httpClient: MockClient((_) => throw http.ClientException('offline')),
      );
      expect(offline.fetchAll(), throwsA(isA<NotamException>()));
    });
  });
}
