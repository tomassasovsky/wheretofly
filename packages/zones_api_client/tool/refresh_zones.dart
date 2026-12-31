// Refreshes every zone source and rebuilds the feed files. When a source does
// not answer, a document of the AIP changed or too many zones disappear, it
// puts back the files as they were, with their dates, and ends with an error.
//
// Usage (from this package or from the app root):
//   dart run tool/refresh_zones.dart [options]
//
//   --report=<file>    write a summary in Markdown, of the changes or the error
//   --madhel=<file>    use a saved copy of the MADHEL list
//   --aip=<folder>     use saved AIP indexes, ad.html and enr.html
//   --accept-drops     keep the result when many zones disappear, after a
//                      person checked that they really are gone
//
// Saved copies are dated by their modification time. They are for running this
// where ANAC does not answer.
import 'dart:convert';
import 'dart:io';

import 'package:zones_api_client/zones_api_client.dart';

import 'src/zone_changes.dart';

/// After this the app no longer says that a flight is allowed.
const _maxAge = Duration(days: 28);

Future<void> main(List<String> args) async {
  String? option(String name) => args
      .where((arg) => arg.startsWith('--$name='))
      .firstOrNull
      ?.substring(name.length + 3);

  final tool = File.fromUri(Platform.script).parent;
  final package = tool.parent;
  final root = package.parent.parent;
  final feed = File('${root.path}/feed/zones.geojson');
  final outputs = [
    for (final name in [
      'madhel_aerodromes',
      'aerodrome_runways',
      'aip_airspace',
      'protected_areas',
      'sites',
      'approach_surfaces',
    ])
      File('${package.path}/lib/src/$name.g.dart'),
    File('${tool.path}/traced_borders.json'),
    File('${root.path}/backend/data/zones.geojson'),
    feed,
  ];
  final previous = {for (final file in outputs) file: file.readAsBytesSync()};
  final before = _Feed.read(feed);

  // ANAC first: when it does not answer there is no reason to load the others.
  // The runways need the MADHEL list, and the AIP zones the traced borders.
  final steps = [
    ('import_madhel', [option('madhel')]),
    ('trace_borders', <String?>[]),
    ('import_aip_airspace', [option('aip')]),
    ('import_aerodrome_runways', <String?>[]),
    ('import_protected_areas', <String?>[]),
    ('import_sites', <String?>[]),
    ('import_approach_surfaces', <String?>[]),
    (
      'export_geojson',
      <String?>[feed.path, '${root.path}/backend/data/zones.geojson'],
    ),
  ];

  String report;
  try {
    for (final (name, arguments) in steps) {
      await _run('${tool.path}/$name.dart', [...arguments.nonNulls]);
    }
    final after = _Feed.read(feed);
    if (!after.updatedAt.isAfter(before.updatedAt)) {
      throw _Failure(
        'The new data is from ${after.updatedAt}, not newer than the current.',
      );
    }
    final changes = ZoneChanges.between(before.zones, after.zones);
    final drops = changes.suspiciousDrops;
    if (drops.isNotEmpty && !args.contains('--accept-drops')) {
      throw _Failure(
        'Too many zones or outlines disappeared:\n\n'
        '${drops.map((drop) => '- $drop').join('\n')}\n\n'
        'If they really are gone, run it again accepting the drops.\n\n'
        '${changes.toMarkdown()}',
      );
    }
    report = '''
Zones checked on ${_day(after.updatedAt)}. The app can use them until ${_day(after.updatedAt.add(_maxAge))}. The current ones are from ${_day(before.updatedAt)}.

${drops.isEmpty ? '' : 'Drops accepted by hand:\n\n${drops.map((drop) => '- $drop').join('\n')}\n\n'}${changes.isEmpty ? 'No zone changed; only the date did.\n\n' : ''}${changes.toMarkdown()}''';
  } on Object catch (error) {
    for (final MapEntry(key: file, value: bytes) in previous.entries) {
      file.writeAsBytesSync(bytes);
    }
    report = '''
The zones were not refreshed. Nothing changed: they are still the ones from ${_day(before.updatedAt)}, and the app stops using them on ${_day(before.updatedAt.add(_maxAge))}.

$error
''';
    exitCode = 1;
  }
  (exitCode == 0 ? stdout : stderr).writeln(report);
  if (option('report') case final path?) {
    File(path).writeAsStringSync(report);
  }
}

/// Runs one script with its output shown here, and throws with the last lines
/// of its errors when it fails.
Future<void> _run(String script, List<String> arguments) async {
  final name = script.split('/').last;
  stdout.writeln('== $name');
  final process = await Process.start(Platform.resolvedExecutable, [
    if (Platform.packageConfig case final config?) '--packages=$config',
    script,
    ...arguments,
  ]);
  final errors = <String>[];
  final output = process.stdout.listen(stdout.add).asFuture<void>();
  await process.stderr
      .transform(const Utf8Decoder(allowMalformed: true))
      .transform(const LineSplitter())
      .forEach((line) {
    stderr.writeln(line);
    errors.add(line);
  });
  await output;
  if (await process.exitCode != 0) {
    final last = errors.where((line) => !line.startsWith('#')).toList();
    throw _Failure(
      '`$name` failed:\n\n```\n'
      '${last.skip(last.length > 15 ? last.length - 15 : 0).join('\n')}\n```',
    );
  }
}

String _day(DateTime time) => time.toUtc().toIso8601String().substring(0, 10);

class _Failure implements Exception {
  const _Failure(this.message);
  final String message;

  @override
  String toString() => message;
}

class _Feed {
  _Feed.read(File file) : this._(file.readAsStringSync());

  _Feed._(String body)
      : zones = ZoneGeoJson.decode(body),
        updatedAt = DateTime.parse(
          (jsonDecode(body) as Map<String, dynamic>)['dataUpdatedAt'] as String,
        );

  final List<ZoneData> zones;
  final DateTime updatedAt;
}
