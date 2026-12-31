import 'package:http/http.dart' as http;
import 'package:zones_api_client/src/models/zone_data.dart';
import 'package:zones_api_client/src/zone_geojson.dart';
import 'package:zones_api_client/src/zones_feed_client.dart';

/// Thrown when the remote zones feed cannot be fetched or parsed.
class RemoteZonesException implements Exception {
  const RemoteZonesException(this.message);
  final String message;
  @override
  String toString() => 'RemoteZonesException: $message';
}

/// Data client that loads the authoritative zone feed at runtime.
///
/// Expects the format that [ZoneGeoJson] reads.
///
/// Point this at an official ANAC/AIP-derived GeoJSON export to make the app a
/// live source of truth; otherwise the app uses `BundledZonesApiClient`.
class RemoteZonesApiClient implements ZonesFeedClient {
  RemoteZonesApiClient({required this.url, http.Client? httpClient})
      : _httpClient = httpClient ?? http.Client();

  /// The URL of the GeoJSON zones feed.
  final Uri url;

  final http.Client _httpClient;

  /// A plain GeoJSON file has no metadata, so its age is unknown.
  @override
  ZoneFeedMetadata get lastMetadata => const ZoneFeedMetadata();

  @override
  Future<({List<ZoneData> zones, DateTime checkedAt})?> fetchNotams() async =>
      null;

  /// This client saves nothing.
  @override
  Future<List<ZoneData>> cachedZones() async => const [];

  @override
  Future<({List<ZoneData> zones, DateTime checkedAt})?> cachedNotams() async =>
      null;

  @override
  Future<List<ZoneData>> fetchZones() async {
    final http.Response response;
    try {
      response = await _httpClient.get(url).timeout(const Duration(seconds: 8));
    } catch (e) {
      throw RemoteZonesException('network error: $e');
    }
    if (response.statusCode != 200) {
      throw RemoteZonesException('HTTP ${response.statusCode}');
    }

    try {
      return ZoneGeoJson.decode(response.body);
    } on FormatException catch (e) {
      throw RemoteZonesException(e.message);
    }
  }
}
