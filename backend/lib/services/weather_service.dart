import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:backend/services/smn_alert_service.dart';
import 'package:http/http.dart' as http;

/// Drone flight advisory level derived from wind and SMN alerts.
enum WeatherAdvisoryLevel {
  /// Conditions are favorable for flight.
  good,

  /// Moderate wind — exercise caution.
  caution,

  /// Elevated wind — high caution advised.
  highCaution,

  /// Active alerts or strong wind — not recommended.
  notRecommended,
}

/// Weather snapshot returned by the API proxy.
class WeatherSnapshot {
  /// Creates an immutable weather payload for API responses.
  const WeatherSnapshot({
    required this.lat,
    required this.lon,
    required this.fetchedAt,
    required this.current,
    required this.hourly,
    required this.alerts,
    required this.alertsChecked,
    required this.advisory,
  });

  /// Query latitude in decimal degrees.
  final double lat;

  /// Query longitude in decimal degrees.
  final double lon;

  /// Timestamp when upstream data was fetched.
  final DateTime fetchedAt;

  /// Current conditions (wind in m/s, compatible with the Flutter client).
  /// A value the forecast does not have is null.
  final Map<String, dynamic> current;

  /// Hourly forecast entries (up to 24).
  final List<Map<String, dynamic>> hourly;

  /// SMN warnings in force at the point.
  final List<Map<String, dynamic>> alerts;

  /// Whether the SMN could be read. When false, [alerts] is empty but there may
  /// be warnings.
  final bool alertsChecked;

  /// Computed advisory level and machine-readable reason codes.
  ///
  /// Reason codes are localized client-side (e.g. `windHigh`, `favorable`).
  final Map<String, dynamic> advisory;

  /// Serializes the snapshot for JSON API responses.
  Map<String, dynamic> toJson() => {
    'location': {'lat': lat, 'lon': lon},
    'fetchedAt': fetchedAt.toUtc().toIso8601String(),
    'current': current,
    'hourly': hourly,
    'alerts': alerts,
    'alertsChecked': alertsChecked,
    'advisory': advisory,
  };
}

/// Proxies Open-Meteo forecast data and SMN CAP alerts with advisory scoring.
class WeatherService {
  /// Creates a weather proxy with optional HTTP client for tests.
  WeatherService({
    http.Client? httpClient,
    SmnAlertService? smnAlerts,
    String openMeteoHost = 'api.open-meteo.com',
    Duration cacheDuration = const Duration(minutes: 30),
  }) : _http = httpClient ?? http.Client(),
       _smnAlerts = smnAlerts ?? SmnAlertService(httpClient: httpClient),
       _openMeteoHost = openMeteoHost,
       _cacheDuration = cacheDuration;

  final http.Client _http;
  final SmnAlertService _smnAlerts;
  final String _openMeteoHost;
  final Duration _cacheDuration;
  final _cache = <String, _CacheEntry>{};
  final _inFlight = <String, Future<_Forecast>>{};

  static const _openMeteoTimeout = Duration(seconds: 8);

  /// Fetches (or returns cached) weather for [lat]/[lon].
  Future<WeatherSnapshot> getWeather({
    required double lat,
    required double lon,
  }) async {
    // Read at the same time. The warnings never throw.
    final pendingAlerts = _smnAlerts.alertsAt(lat: lat, lon: lon);
    final forecast = await _forecastFor(lat: lat, lon: lon);
    final alerts = await pendingAlerts;
    final alertPayloads = [
      for (final alert in alerts ?? const <SmnAlert>[])
        {
          'source': 'SMN',
          'event': alert.event,
          'description': alert.description,
          'severity': alert.severity,
          'expires': alert.expires.toUtc().toIso8601String(),
        },
    ];
    return WeatherSnapshot(
      lat: lat,
      lon: lon,
      fetchedAt: forecast.fetchedAt,
      current: forecast.current,
      hourly: forecast.hourly,
      alerts: alertPayloads,
      alertsChecked: alerts != null,
      advisory: _scoreAdvisory(
        current: forecast.current,
        alerts: alertPayloads,
      ),
    );
  }

  Future<_Forecast> _forecastFor({
    required double lat,
    required double lon,
  }) async {
    final cacheKey = '${lat.toStringAsFixed(2)},${lon.toStringAsFixed(2)}';
    final cached = _cache[cacheKey];
    if (cached != null && cached.expiresAt.isAfter(DateTime.now())) {
      return cached.forecast;
    }
    // The block returns nothing: `whenComplete` would wait for the removed
    // future, which is this one.
    return _inFlight[cacheKey] ??=
        _loadForecast(
          lat: lat,
          lon: lon,
          cacheKey: cacheKey,
        ).whenComplete(() {
          _inFlight.remove(cacheKey);
        });
  }

  Future<_Forecast> _loadForecast({
    required double lat,
    required double lon,
    required String cacheKey,
  }) async {
    final Map<String, dynamic> body;
    try {
      body = await _fetchOpenMeteoForecast(lat: lat, lon: lon);
    } on WeatherServiceException {
      final stale = _cache[cacheKey];
      if (stale != null) return stale.forecast;
      rethrow;
    }
    final forecast = _Forecast(
      fetchedAt: DateTime.now(),
      current: _mapCurrent(body['current']),
      hourly: _mapHourly(body['hourly'] as Map<String, dynamic>?),
    );
    _cache[cacheKey] = _CacheEntry(
      forecast: forecast,
      expiresAt: DateTime.now().add(_cacheDuration),
    );
    return forecast;
  }

  Map<String, dynamic> _mapCurrent(Object? raw) {
    final block = (raw as Map?)?.cast<String, dynamic>() ?? {};
    return {
      'wind_speed': (block['wind_speed_10m'] as num?)?.toDouble(),
      'wind_gust': (block['wind_gusts_10m'] as num?)?.toDouble(),
      'wind_deg': (block['wind_direction_10m'] as num?)?.toDouble(),
      'humidity': (block['relative_humidity_2m'] as num?)?.toDouble(),
    };
  }

  List<Map<String, dynamic>> _mapHourly(Map<String, dynamic>? hourly) {
    if (hourly == null) return const [];

    final times = hourly['time'];
    if (times is! List || times.isEmpty) return const [];

    final windSpeed = hourly['wind_speed_10m'];
    final windGust = hourly['wind_gusts_10m'];
    final windDir = hourly['wind_direction_10m'];
    final count = times.length < 24 ? times.length : 24;
    final entries = <Map<String, dynamic>>[];

    for (var i = 0; i < count; i++) {
      entries.add({
        'dt': _epochSeconds(times[i]),
        'wind_speed': _listValue(windSpeed, i),
        'wind_gust': _listValue(windGust, i),
        'wind_deg': _listValue(windDir, i),
      });
    }
    return entries;
  }

  static double? _listValue(Object? list, int index) {
    if (list is List && index < list.length) {
      return (list[index] as num?)?.toDouble();
    }
    return null;
  }

  static int _epochSeconds(Object? time) {
    if (time is String) {
      return DateTime.parse(time).millisecondsSinceEpoch ~/ 1000;
    }
    return 0;
  }

  Map<String, dynamic> _scoreAdvisory({
    required Map<String, dynamic> current,
    required List<Map<String, dynamic>> alerts,
  }) {
    if (alerts.isNotEmpty) {
      return {
        'level': WeatherAdvisoryLevel.notRecommended.name,
        'reasons': ['smnAlert'],
      };
    }
    final wind = (current['wind_speed'] as num?)?.toDouble();
    if (wind == null) {
      return {
        'level': WeatherAdvisoryLevel.caution.name,
        'reasons': ['windUnknown'],
      };
    }
    final gust = (current['wind_gust'] as num?)?.toDouble() ?? wind;
    final reasons = <String>[];
    WeatherAdvisoryLevel level;
    if (wind > 10.7 || gust > 12) {
      level = WeatherAdvisoryLevel.notRecommended;
      reasons.add('windHigh');
    } else if (wind > 8 || gust > 10) {
      level = WeatherAdvisoryLevel.highCaution;
      reasons.add('windElevated');
    } else if (wind > 5 || gust > 7) {
      level = WeatherAdvisoryLevel.caution;
      reasons.add('windModerate');
    } else {
      level = WeatherAdvisoryLevel.good;
      reasons.add('favorable');
    }
    return {'level': level.name, 'reasons': reasons};
  }

  Future<Map<String, dynamic>> _fetchOpenMeteoForecast({
    required double lat,
    required double lon,
  }) async {
    final uri = Uri.https(_openMeteoHost, '/v1/forecast', {
      'latitude': '$lat',
      'longitude': '$lon',
      'current':
          'wind_speed_10m,wind_gusts_10m,wind_direction_10m,'
          'relative_humidity_2m',
      'hourly': 'wind_speed_10m,wind_gusts_10m,wind_direction_10m',
      'wind_speed_unit': 'ms',
      'forecast_days': '2',
      'timezone': 'auto',
    });

    const attempts = 2;
    Object? lastError;
    for (var attempt = 0; attempt < attempts; attempt++) {
      if (attempt > 0) {
        await Future<void>.delayed(const Duration(milliseconds: 500));
      }
      try {
        final response = await _http.get(uri).timeout(_openMeteoTimeout);
        if (response.statusCode == 429) {
          throw WeatherServiceException('Weather upstream rate limited');
        }
        if (response.statusCode != 200) {
          throw WeatherServiceException(
            'Weather upstream error ${response.statusCode}',
          );
        }
        return jsonDecode(response.body) as Map<String, dynamic>;
      } on WeatherServiceException {
        rethrow;
      } on TimeoutException catch (e) {
        lastError = e;
      } on SocketException catch (e) {
        lastError = e;
      } on HandshakeException catch (e) {
        lastError = e;
      } on TlsException catch (e) {
        lastError = e;
      } on http.ClientException catch (e) {
        lastError = e;
      }
    }
    throw WeatherServiceException(
      'Weather upstream unavailable (${lastError.runtimeType})',
    );
  }
}

/// Thrown when the weather upstream fails or returns an error.
class WeatherServiceException implements Exception {
  /// Creates an exception with a diagnostic [message].
  WeatherServiceException(this.message);

  /// Human-readable failure description.
  final String message;
}

class _Forecast {
  const _Forecast({
    required this.fetchedAt,
    required this.current,
    required this.hourly,
  });

  final DateTime fetchedAt;
  final Map<String, dynamic> current;
  final List<Map<String, dynamic>> hourly;
}

class _CacheEntry {
  _CacheEntry({required this.forecast, required this.expiresAt});
  final _Forecast forecast;
  final DateTime expiresAt;
}
