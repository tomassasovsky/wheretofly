import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

/// Reads the sources of the zones. Asks again, after a wait, when a source is
/// busy or does not answer, and throws when it still fails or when its answer
/// is incomplete.
class SourceClient {
  SourceClient({
    http.Client? client,
    Future<void> Function(Duration)? wait,
    DateTime Function()? now,
  })  : _client = client ?? http.Client(),
        _wait = wait ?? Future<void>.delayed,
        _now = now ?? DateTime.now;

  final http.Client _client;
  final Future<void> Function(Duration) _wait;
  final DateTime Function() _now;

  /// Few and far apart: ANAC and Overpass stop answering an address that asks
  /// too often.
  static const _waits = [Duration(minutes: 1), Duration(minutes: 5)];

  /// Overpass copies OpenStreetMap every few minutes. A copy older than this
  /// has stopped, and would be dated as current.
  static const _maxOverpassAge = Duration(days: 2);

  static final _overpass = Uri.parse('https://overpass-api.de/api/interpreter');

  Future<List<int>> get(
    Uri url, {
    Map<String, String>? headers,
    Duration timeout = const Duration(minutes: 1),
  }) =>
      _send(url, () => _client.get(url, headers: headers).timeout(timeout));

  /// The elements that an Overpass [query] finds.
  Future<List<Map<String, dynamic>>> overpass(String query) async {
    final bytes = await _send(
      _overpass,
      () => _client.post(
        _overpass,
        headers: {'User-Agent': 'zone-import/1.0'},
        body: {'data': query},
      ).timeout(const Duration(minutes: 2)),
    );
    final body = jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>;
    // Overpass reports a query that ran out of time or memory in `remark`.
    if (body['remark'] case final Object remark) {
      throw HttpException('Overpass: $remark');
    }
    final copiedAt =
        DateTime.parse((body['osm3s'] as Map)['timestamp_osm_base'] as String);
    if (_now().difference(copiedAt) > _maxOverpassAge) {
      throw HttpException('Overpass: its data is from $copiedAt');
    }
    return (body['elements'] as List).cast();
  }

  /// All the features of a layer of the Instituto Geográfico Nacional.
  Future<List<Map<String, dynamic>>> ign(String layer) async {
    final bytes = await get(
      Uri.parse('https://wms.ign.gob.ar/geoserver/ows').replace(
        queryParameters: {
          'service': 'WFS',
          'version': '2.0.0',
          'request': 'GetFeature',
          'typeNames': 'ign:$layer',
          'srsName': 'EPSG:4326',
          'outputFormat': 'application/json',
        },
      ),
      timeout: const Duration(minutes: 3),
    );
    final body = jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>;
    final features = (body['features'] as List).cast<Map<String, dynamic>>();
    if (body['numberMatched'] case final int matched
        when matched != features.length) {
      throw HttpException('IGN $layer: ${features.length} of $matched');
    }
    return features;
  }

  void close() => _client.close();

  Future<List<int>> _send(
    Uri url,
    Future<http.Response> Function() request,
  ) async {
    for (var attempt = 0;; attempt++) {
      String problem;
      try {
        final response = await request();
        if (response.statusCode == 200) return response.bodyBytes;
        problem = 'HTTP ${response.statusCode}';
        final isBusy = response.statusCode == 429 || response.statusCode >= 500;
        if (!isBusy) throw HttpException('$problem from ${url.host}', uri: url);
      } on TimeoutException {
        problem = 'no answer in time';
      } on SocketException catch (error) {
        problem = error.message;
      } on http.ClientException catch (error) {
        problem = error.message;
      }
      if (attempt == _waits.length) {
        throw HttpException('$problem from ${url.host}', uri: url);
      }
      stderr.writeln(
        '${url.host}: $problem; asking again in ${_waits[attempt].inMinutes} '
        'min',
      );
      await _wait(_waits[attempt]);
    }
  }
}
