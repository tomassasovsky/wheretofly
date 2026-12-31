import 'dart:convert';
import 'dart:io';

import 'package:backend/services/smn_alert_service.dart';
import 'package:backend/services/weather_service.dart';
import 'package:http/http.dart' as http;
import 'package:mocktail/mocktail.dart';
import 'package:test/test.dart';

class _MockHttpClient extends Mock implements http.Client {}

void main() {
  group('WeatherService', () {
    late _MockHttpClient httpClient;

    setUp(() {
      httpClient = _MockHttpClient();
      registerFallbackValue(Uri.parse('http://localhost'));
    });

    test('returns good advisory for calm Open-Meteo conditions', () async {
      when(() => httpClient.get(any())).thenAnswer((invocation) async {
        final uri = invocation.positionalArguments.first as Uri;
        if (uri.host == 'api.open-meteo.com') {
          return http.Response(_calmOpenMeteoJson, 200);
        }
        return http.Response(_emptyRss, 200);
      });

      final service = WeatherService(httpClient: httpClient);
      final snapshot = await service.getWeather(lat: -34.6, lon: -58.4);

      expect(snapshot.advisory['level'], 'good');
      expect(snapshot.current['wind_speed'], 3.0);
      expect(snapshot.hourly, isNotEmpty);
    });

    test('throws when Open-Meteo is unreachable', () async {
      when(() => httpClient.get(any())).thenThrow(
        const HandshakeException('Connection terminated during handshake'),
      );

      final service = WeatherService(httpClient: httpClient);

      expect(
        () => service.getWeather(lat: -29.9653, lon: -63.6171),
        throwsA(isA<WeatherServiceException>()),
      );
    });

    test(
      'returns stale cache when Open-Meteo fails after a prior fetch',
      () async {
        var forecastCalls = 0;
        when(() => httpClient.get(any())).thenAnswer((invocation) async {
          final uri = invocation.positionalArguments.first as Uri;
          if (uri.host == 'api.open-meteo.com') {
            if (forecastCalls++ == 0) {
              return http.Response(_calmOpenMeteoJson, 200);
            }
            throw const HandshakeException(
              'Connection terminated during handshake',
            );
          }
          return http.Response(_emptyRss, 200);
        });

        final service = WeatherService(
          httpClient: httpClient,
          cacheDuration: Duration.zero,
        );
        final first = await service.getWeather(lat: -34.6, lon: -58.4);
        final second = await service.getWeather(lat: -34.6, lon: -58.4);

        expect(second.current, first.current);
        expect(second.advisory['level'], first.advisory['level']);
      },
    );

    test('throws when Open-Meteo returns rate limited', () async {
      when(() => httpClient.get(any())).thenAnswer(
        (_) async => http.Response('rate limited', 429),
      );

      final service = WeatherService(httpClient: httpClient);

      expect(
        () => service.getWeather(lat: -34.6, lon: -58.4),
        throwsA(
          isA<WeatherServiceException>().having(
            (e) => e.message,
            'message',
            'Weather upstream rate limited',
          ),
        ),
      );
    });

    group('SMN warnings', () {
      final now = DateTime.utc(2026, 12, 31, 12);

      Future<WeatherSnapshot> weather({
        String alerts = _noAlertsRss,
        String notices = _noNoticesRss,
        String file = _windAlert,
        int statusCode = 200,
        double lat = -45,
        DateTime? at,
      }) {
        when(() => httpClient.get(any())).thenAnswer((invocation) async {
          final uri = invocation.positionalArguments.first as Uri;
          if (uri.host == 'api.open-meteo.com') {
            return http.Response(_calmOpenMeteoJson, 200);
          }
          expect(uri.host, 'ssl.smn.gob.ar');
          final body = switch (uri.pathSegments.last) {
            'rss_alertaCAP.xml' => alerts,
            'rss_acpCAP.xml' => notices,
            _ => file,
          };
          return http.Response.bytes(utf8.encode(body), statusCode);
        });
        return WeatherService(
          httpClient: httpClient,
          smnAlerts: SmnAlertService(
            httpClient: httpClient,
            now: () => at ?? now,
          ),
        ).getWeather(lat: lat, lon: -68);
      }

      test('advise against flying inside the area', () async {
        final snapshot = await weather(alerts: _alertsRss);

        expect(snapshot.advisory['level'], 'notRecommended');
        expect(snapshot.advisory['reasons'], ['smnAlert']);
        expect(snapshot.alerts.single['event'], 'Viento');
        expect(snapshot.alerts.single['description'], contains('ráfagas'));
        expect(snapshot.alertsChecked, isTrue);
      });

      test('do not count outside the area', () async {
        final snapshot = await weather(alerts: _alertsRss, lat: -30);

        expect(snapshot.advisory['level'], 'good');
        expect(snapshot.alerts, isEmpty);
        expect(snapshot.alertsChecked, isTrue);
      });

      test('do not count before or after their hours', () async {
        for (final at in [
          DateTime.utc(2026, 12, 31, 11),
          DateTime.utc(2027, 1, 1, 0, 0, 1),
        ]) {
          final snapshot = await weather(alerts: _alertsRss, at: at);
          expect(snapshot.alerts, isEmpty, reason: '$at');
        }
      });

      test('do not count when cancelled', () async {
        final snapshot = await weather(
          alerts: _alertsRss,
          file: _windAlert.replaceFirst('Update', 'Cancel'),
        );

        expect(snapshot.alerts, isEmpty);
      });

      test('ignore the entry that says there are none', () async {
        final snapshot = await weather();

        expect(snapshot.advisory['level'], 'good');
        expect(snapshot.alerts, isEmpty);
        expect(snapshot.alertsChecked, isTrue);
      });

      test('are reported as not checked when the SMN refuses', () async {
        final snapshot = await weather(statusCode: 403);

        expect(snapshot.alertsChecked, isFalse);
        expect(snapshot.toJson()['alertsChecked'], isFalse);
      });

      test('are not checked when the answer is another page', () async {
        final snapshot = await weather(alerts: '<html><body/></html>');

        expect(snapshot.alertsChecked, isFalse);
      });

      test('are not checked when an entry has no file', () async {
        final snapshot = await weather(
          notices: _noNoticesRss.replaceFirst('No se han emitido', 'Emitido'),
        );

        expect(snapshot.alertsChecked, isFalse);
      });
    });

    test('does not report missing wind as calm', () async {
      when(() => httpClient.get(any())).thenAnswer((invocation) async {
        final uri = invocation.positionalArguments.first as Uri;
        return http.Response(
          uri.host == 'api.open-meteo.com'
              ? '{"current": {"wind_speed_10m": null}}'
              : _emptyRss,
          200,
        );
      });

      final snapshot = await WeatherService(
        httpClient: httpClient,
      ).getWeather(lat: -34.6, lon: -58.4);

      expect(snapshot.current['wind_speed'], isNull);
      expect(snapshot.advisory['level'], 'caution');
      expect(snapshot.advisory['reasons'], ['windUnknown']);
    });
  });
}

const _calmOpenMeteoJson = '''
{
  "current": {
    "wind_speed_10m": 3.0,
    "wind_gusts_10m": 4.0,
    "wind_direction_10m": 180,
    "relative_humidity_2m": 50
  },
  "hourly": {
    "time": ["2024-06-01T12:00", "2024-06-01T13:00"],
    "wind_speed_10m": [3.0, 3.5],
    "wind_gusts_10m": [4.0, 4.5],
    "wind_direction_10m": [180, 190]
  }
}
''';

const _emptyRss = '''
<?xml version="1.0"?>
<rss version="2.0"><channel></channel></rss>
''';

const _noAlertsRss = _emptyRss;

/// What the SMN publishes when there are no notices.
const _noNoticesRss = '''
<rss version="2.0"><channel><item>
<title>Aviso Meteorologico a muy Corto Plazo</title>
<link>https://www.smn.gob.ar/rss</link>
<description>No se han emitido Avisos Meteorologicos a corto plazo en la REPUBLICA ARGENTINA</description>
</item></channel></rss>
''';

const _alertsRss = '''
<rss version="2.0"><channel><item>
<title>Viento</title>
<link>https://ssl.smn.gob.ar/feeds/CAP/alertas/CAP_20261230210547_Viento_Patagonia_alertas.xml</link>
<description>El área será afectada por vientos.</description>
</item></channel></rss>
''';

const _windAlert = '''
<alert xmlns="urn:oasis:names:tc:emergency:cap:1.2">
<sent>2026-12-30T21:05:18-03:00</sent>
<status>Actual</status><msgType>Update</msgType>
<info>
<event>Viento</event><severity>Moderate</severity>
<onset>2026-12-31T09:00:00-03:00</onset>
<expires>2026-12-31T20:59:59-03:00</expires>
<description>El área será afectada por vientos con ráfagas de 90 km/h.</description>
<area><areaDesc></areaDesc>
<polygon>-44,-70 -44,-66 -46,-66 -46,-70 -44,-70</polygon></area>
</info>
</alert>
''';
