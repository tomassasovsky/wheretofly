import 'dart:convert';
import 'dart:developer';

import 'package:zones_api_client/zones_api_client.dart';

/// Keeps the current NOTAMs from ANAC, read at most once per [refreshAfter].
class NotamService {
  /// Creates a service that reads from [client].
  NotamService({
    NotamClient? client,
    DateTime Function() now = DateTime.now,
  }) : _client = client ?? NotamClient(),
       _now = now;

  /// How long a list is served before it is read again.
  static const refreshAfter = Duration(hours: 1);

  /// How long to leave ANAC's server alone after it fails.
  static const retryAfter = Duration(minutes: 15);

  final NotamClient _client;
  final DateTime Function() _now;

  String? _feed;
  DateTime? _checkedAt;
  DateTime? _failedAt;
  Future<void>? _refresh;

  /// The last list as a GeoJSON feed, dated by `dataUpdatedAt`. `null` when
  /// ANAC could not be read since the server started.
  ///
  /// When ANAC fails, the previous list is served with its own date, so clients
  /// can tell how old it is.
  Future<String?> getFeed() async {
    if (_isDue(_checkedAt, refreshAfter) && _isDue(_failedAt, retryAfter)) {
      await (_refresh ??= _read().whenComplete(() => _refresh = null));
    }
    return _feed;
  }

  bool _isDue(DateTime? last, Duration wait) =>
      last == null || _now().difference(last) >= wait;

  Future<void> _read() async {
    try {
      final result = await _client.fetchAll();
      final checkedAt = _now();
      _feed = jsonEncode({
        'type': 'FeatureCollection',
        'name': 'argentina_notams',
        'dataUpdatedAt': checkedAt.toUtc().toIso8601String(),
        // Read by people who check the feed; the app does not use it.
        'withoutArea': result.withoutArea,
        'features': [
          for (final zone in result.zones) ZoneGeoJson.encodeFeature(zone),
        ],
      });
      _checkedAt = checkedAt;
      _failedAt = null;
    } on NotamException catch (error) {
      _failedAt = _now();
      log('Could not read the NOTAMs: $error', name: 'NotamService');
    }
  }
}
