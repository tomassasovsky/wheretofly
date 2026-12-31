// Writes the bundled zones as a zone feed, one zone per line.
//
// Usage (from the app root):
//   dart run packages/zones_api_client/tool/export_geojson.dart \
//     feed/zones.geojson backend/data/zones.geojson
import 'dart:convert';
import 'dart:io';

import 'package:zones_api_client/zones_api_client.dart';

void main(List<String> paths) {
  const client = BundledZonesApiClient();
  final updatedAt = client.snapshotDate.toUtc().toIso8601String();
  final features = [
    for (final zone in client.zones)
      jsonEncode(ZoneGeoJson.encodeFeature(zone)),
  ];
  for (final path in paths) {
    File(path).writeAsStringSync('''
{
  "type": "FeatureCollection",
  "name": "argentina_drone_zones",
  "dataUpdatedAt": "$updatedAt",
  "features": [
    ${features.join(',\n    ')}
  ]
}
''');
    stdout.writeln('$path: ${features.length} zones, data of $updatedAt');
  }
}
