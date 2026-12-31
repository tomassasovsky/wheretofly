// Replaces the national parks in a published zone feed with the bundled IGN
// boundaries. Every other zone in the file is left as it is.
//
// Usage (from the app root):
//   dart run packages/zones_api_client/tool/update_feed_protected_areas.dart \
//     feed/zones.geojson backend/data/zones.geojson
import 'dart:convert';
import 'dart:io';

import 'package:zones_api_client/zones_api_client.dart';

void main(List<String> paths) {
  final parks = const BundledZonesApiClient().protectedAreas;
  for (final path in paths) {
    final file = File(path);
    final feed = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
    final features = (feed['features'] as List).cast<Map<String, dynamic>>();
    bool isPark(Map<String, dynamic> feature) =>
        (feature['properties'] as Map)['categoryId'] == 'national_park';

    // Boundaries go on one line each; the other zones keep their formatting.
    const indented = JsonEncoder.withIndent('  ');
    final lines = [
      for (final f in features.where((f) => !isPark(f)))
        indented.convert(f).replaceAll('\n', '\n    '),
      for (final park in parks) jsonEncode(ZoneGeoJson.encodeFeature(park)),
    ];
    final header = [
      for (final MapEntry(:key, :value) in feed.entries)
        if (key != 'features') '  ${jsonEncode(key)}: ${jsonEncode(value)},\n',
    ].join();
    file.writeAsStringSync(
      '{\n$header  "features": [\n    ${lines.join(',\n    ')}\n  ]\n}\n',
    );
    stdout.writeln(
      '$path: ${features.where(isPark).length} parks replaced '
      'by ${parks.length}',
    );
  }
}
