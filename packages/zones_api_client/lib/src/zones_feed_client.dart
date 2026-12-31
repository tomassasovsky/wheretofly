import 'package:zones_api_client/src/models/zone_data.dart';

/// Common contract for runtime zone feeds (GeoJSON or backend API).
abstract class ZonesFeedClient {
  Future<List<ZoneData>> fetchZones();

  /// The temporary restrictions (NOTAMs) last read from ANAC, and when that
  /// was. `null` when there are none to read, which does not mean that there
  /// are no restrictions.
  Future<({List<ZoneData> zones, DateTime checkedAt})?> fetchNotams();

  /// The zones and restrictions saved by earlier reads, without using the
  /// network.
  Future<List<ZoneData>> cachedZones();
  Future<({List<ZoneData> zones, DateTime checkedAt})?> cachedNotams();

  /// Version and date of the zones the last [fetchZones] returned.
  ZoneFeedMetadata get lastMetadata;
}

/// Metadata from the last successful zone feed fetch.
class ZoneFeedMetadata {
  const ZoneFeedMetadata({
    this.version,
    this.updatedAt,
    this.etag,
  });

  final String? version;
  final DateTime? updatedAt;
  final String? etag;

  bool get isEmpty => version == null && updatedAt == null;
}
