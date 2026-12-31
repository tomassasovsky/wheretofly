// Prints the bundled zone snapshot as a zone feed.
//
// Usage (from the app root):
//   dart run packages/zones_api_client/tool/export_geojson.dart > zones.geojson
import 'package:zones_api_client/zones_api_client.dart';

void main() {
  const client = BundledZonesApiClient();
  // ignore: avoid_print
  print(
    ZoneGeoJson.encode(client.zones, dataUpdatedAt: client.snapshotDate),
  );
}
