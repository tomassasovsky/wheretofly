import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:storage/storage.dart';
import 'package:zones_api_client/zones_api_client.dart';

/// Loads zones from the Dónde Volar backend (`GET /v1/zones`) with ETag
/// caching and offline fallback to the last cached GeoJSON body.
class BackendZonesApiClient implements ZonesFeedClient {
  BackendZonesApiClient({
    required this.baseUrl,
    required this.storage,
    this.accessTokenProvider,
    http.Client? httpClient,
  }) : _httpClient = httpClient ?? http.Client();

  static const _etagKey = 'zone_feed_etag';
  static const _bodyKey = 'zone_feed_body';
  static const _versionKey = 'zone_feed_version';
  static const _updatedAtKey = 'zone_feed_updated_at';
  static const _notamsKey = 'notam_feed_body';

  final Uri baseUrl;
  final Future<String?> Function()? accessTokenProvider;
  final Storage storage;
  final http.Client _httpClient;

  @override
  ZoneFeedMetadata get lastMetadata {
    final version = storage.read(_versionKey);
    final updatedRaw = storage.read(_updatedAtKey);
    final updatedAt = updatedRaw == null ? null : DateTime.tryParse(updatedRaw);
    return ZoneFeedMetadata(
      version: version,
      updatedAt: updatedAt,
      etag: storage.read(_etagKey),
    );
  }

  @override
  Future<List<ZoneData>> fetchZones() async {
    final token =
        accessTokenProvider == null ? null : await accessTokenProvider!();

    final uri = baseUrl.replace(path: '/v1/zones');
    final etag = storage.read(_etagKey);
    final headers = <String, String>{
      if (token != null) 'Authorization': 'Bearer $token',
      if (etag != null) 'If-None-Match': etag,
    };

    http.Response response;
    try {
      response = await _httpClient
          .get(uri, headers: headers)
          .timeout(const Duration(seconds: 30));
    } on TimeoutException {
      return _parseCachedBody();
    } catch (_) {
      return _parseCachedBody();
    }

    if (response.statusCode == 304) {
      return _parseCachedBody();
    }
    if (response.statusCode != 200) {
      return _parseCachedBody();
    }

    final newEtag = response.headers['etag'] ?? response.headers['ETag'];
    final version = response.headers['x-zone-version'] ??
        response.headers['X-Zone-Version'];
    final updatedAtHeader = response.headers['x-zone-updated-at'] ??
        response.headers['X-Zone-Updated-At'];

    if (newEtag != null) await storage.write(_etagKey, newEtag);
    if (version != null) await storage.write(_versionKey, version);
    if (updatedAtHeader != null) {
      await storage.write(_updatedAtKey, updatedAtHeader);
    }
    // GeoJSON is always UTF-8, but `response.body` reads it as Latin-1 when the
    // header has no charset.
    final body = utf8.decode(response.bodyBytes);
    // Compressed: iOS does not reliably keep preferences of more than 4 MB.
    await storage.write(
      _bodyKey,
      base64Encode(gzip.encode(response.bodyBytes)),
    );

    return ZoneGeoJson.decode(body);
  }

  @override
  Future<({List<ZoneData> zones, DateTime checkedAt})?> fetchNotams() async {
    try {
      final response = await _httpClient
          .get(baseUrl.replace(path: '/v1/zones/notams'))
          .timeout(const Duration(seconds: 12));
      if (response.statusCode == 200) {
        final body = utf8.decode(response.bodyBytes);
        final notams = _parseNotams(body);
        await storage.write(_notamsKey, body);
        return notams;
      }
    } catch (_) {
      // The saved ones carry the date they were read.
    }
    final cached = storage.read(_notamsKey);
    return cached == null ? null : _parseNotams(cached);
  }

  static ({List<ZoneData> zones, DateTime checkedAt}) _parseNotams(
    String body,
  ) {
    final json = jsonDecode(body) as Map<String, dynamic>;
    return (
      zones: ZoneGeoJson.decode(body, allowEmpty: true),
      checkedAt: DateTime.parse(json['dataUpdatedAt'] as String),
    );
  }

  Future<List<ZoneData>> _parseCachedBody() async {
    final cached = storage.read(_bodyKey);
    if (cached == null || cached.isEmpty) return const [];
    try {
      return ZoneGeoJson.decode(
        // Older versions of the app saved it as plain text.
        cached.startsWith('{')
            ? cached
            : utf8.decode(gzip.decode(base64Decode(cached))),
      );
    } catch (_) {
      return const [];
    }
  }
}
