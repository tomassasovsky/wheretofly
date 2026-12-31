import 'dart:convert';
import 'dart:io';

import 'package:backend/db/database.dart';
import 'package:backend/services/zone_service.dart';
import 'package:postgres/postgres.dart';
import 'package:zones_api_client/zones_api_client.dart';

/// Refreshes the published zone GeoJSON feed from bundled + live external
/// feeds.
class ZoneIngestService {
  /// Creates an ingest pipeline with optional zone source clients.
  ZoneIngestService({
    required Database database,
    required ZoneService zoneService,
    BundledZonesApiClient? bundled,
    MadhelZonesApiClient? madhel,
    OpenAipZonesApiClient? openaip,
  }) : _db = database,
       _zoneService = zoneService,
       _bundled = bundled ?? const BundledZonesApiClient(),
       _madhel = madhel ?? MadhelZonesApiClient(),
       _openaip = openaip;

  final Database _db;
  final ZoneService _zoneService;
  final BundledZonesApiClient _bundled;
  final MadhelZonesApiClient _madhel;
  final OpenAipZonesApiClient? _openaip;

  /// Merges bundled, MADHEL, and OpenAIP zones, writes [outputPath], bumps
  /// version.
  ///
  /// Throws when a live source fails, and leaves the published feed alone.
  /// Publishing without that source would drop its restrictions and date the
  /// result as current.
  ///
  /// The AIP zones have no live source, so the feed is dated no later than the
  /// last check of those.
  Future<String> ingestAndPublish({required String outputPath}) async {
    final bundledZones = await _bundled.fetchZones();
    final liveMadhel = await _madhel.fetchZones();
    final liveOpenAip = await _openaip?.fetchZones() ?? const <ZoneData>[];
    final merged = <String, ZoneData>{
      for (final zone in bundledZones) zone.id: zone,
    };
    for (final zone in [...liveMadhel, ...liveOpenAip]) {
      merged[zone.id] = zone;
    }

    final features = merged.values.map(ZoneGeoJson.encodeFeature).toList();

    final now = DateTime.now().toUtc();
    final version = now.toIso8601String();
    final aipCheckedAt = _bundled.aipCheckedAt.toUtc();
    final updatedAt = aipCheckedAt.isBefore(now) ? aipCheckedAt : now;
    final collection = {
      'type': 'FeatureCollection',
      'name': 'argentina_drone_zones',
      'version': version,
      'dataUpdatedAt': updatedAt.toIso8601String(),
      'features': features,
    };
    final body = jsonEncode(collection);

    final file = File(outputPath);
    await file.parent.create(recursive: true);
    await file.writeAsString(body);

    await _zoneService.updateFeedVersion(version);
    await _db.connection.execute(
      Sql.named('''
        UPDATE zone_feed_meta
        SET version = @version, updated_at = NOW()
        WHERE id = 1
      '''),
      parameters: {'version': version},
    );

    return version;
  }
}
