import 'dart:convert';
import 'dart:io';

import 'package:backend/config/app_config.dart';
import 'package:backend/db/database.dart';
import 'package:backend/util/zone_feed_path.dart';
import 'package:crypto/crypto.dart';
import 'package:postgres/postgres.dart';

/// Serves the zone GeoJSON feed with versioning metadata.
class ZoneService {
  /// Creates a zone feed service bound to [database] and [config].
  ZoneService({required Database database, required AppConfig config})
    : _db = database,
      _config = config;

  final Database _db;
  final AppConfig _config;

  /// Returns the zone feed or a 304-style not-modified response.
  ///
  /// The ETag is a hash of the file, so deploying a new feed file is enough for
  /// clients to download it. The date comes from the file's `dataUpdatedAt`,
  /// because the database keeps its old date when only the file changes.
  Future<ZoneFeedResponse> getFeed({String? ifNoneMatch}) async {
    final meta = await _db.connection.execute(
      'SELECT version, updated_at FROM zone_feed_meta WHERE id = 1',
    );
    final version = meta.isEmpty ? 'bundled-v1' : meta.first[0]! as String;
    validateZoneFeedPath(_config.zoneFeedPath);
    final geojson = await File(_config.zoneFeedPath).readAsString();
    final etag = '"${sha256.convert(utf8.encode(geojson))}"';
    // Proxies that compress the body turn the ETag into a weak one (W/"…").
    if (ifNoneMatch?.replaceFirst('W/', '') == etag) {
      return ZoneFeedResponse.notModified(etag: etag, version: version);
    }
    final updatedAt =
        _dataUpdatedAt(geojson) ??
        (meta.isEmpty ? null : meta.first[1]! as DateTime);
    return ZoneFeedResponse(
      etag: etag,
      version: version,
      updatedAt: updatedAt,
      geojson: geojson,
      notModified: false,
    );
  }

  static DateTime? _dataUpdatedAt(String geojson) {
    final feed = jsonDecode(geojson);
    if (feed is! Map<String, dynamic>) return null;
    return DateTime.tryParse('${feed['dataUpdatedAt']}');
  }

  /// Persists a new feed [version] after ingest or manual publish.
  Future<void> updateFeedVersion(String version) async {
    await _db.connection.execute(
      Sql.named('''
        UPDATE zone_feed_meta
        SET version = @version, updated_at = NOW()
        WHERE id = 1
      '''),
      parameters: {'version': version},
    );
  }
}

/// Result of a zone feed read, including conditional GET metadata.
class ZoneFeedResponse {
  /// Creates a full feed response with GeoJSON body.
  const ZoneFeedResponse({
    required this.etag,
    required this.version,
    required this.updatedAt,
    required this.geojson,
    required this.notModified,
  });

  /// Builds a not-modified response when ETags match.
  factory ZoneFeedResponse.notModified({
    required String etag,
    required String version,
  }) {
    return ZoneFeedResponse(
      etag: etag,
      version: version,
      updatedAt: null,
      geojson: '',
      notModified: true,
    );
  }

  /// Builds an empty feature collection when the feed file is missing.
  factory ZoneFeedResponse.empty({
    required String etag,
    required String version,
  }) {
    return ZoneFeedResponse(
      etag: etag,
      version: version,
      updatedAt: null,
      geojson: '{"type":"FeatureCollection","features":[]}',
      notModified: false,
    );
  }

  /// ETag value clients may send as `If-None-Match`.
  final String etag;

  /// Published feed version string.
  final String version;

  /// When the zones were last checked against their sources, if known.
  final DateTime? updatedAt;

  /// GeoJSON feature collection body (empty when not modified).
  final String geojson;

  /// True when the client already has the current feed.
  final bool notModified;
}
