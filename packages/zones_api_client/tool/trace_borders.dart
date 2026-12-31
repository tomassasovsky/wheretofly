// Traces the zone borders that the AIP describes with words ("following the
// tracks of...") along the OpenStreetMap line of that road, railway, river or
// coast. Writes traced_borders.json, which import_aip_airspace.dart reads.
//
// Usage (from the app root):
//   dart run packages/zones_api_client/tool/trace_borders.dart
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:http/http.dart' as http;
import 'package:zones_api_client/src/aip_zone_parser.dart';
import 'package:zones_api_client/src/geo.dart';
import 'package:zones_api_client/src/outline_buffer.dart';

/// Points this close to the line that is left are removed.
const _toleranceMeters = 2.0;

/// Mapped lines have breaks, such as a lifted track. Ends this close are
/// joined, at a cost, so a continuous line wins.
const _maxGapMeters = 400.0;
const _gapCost = 4.0;

/// A published position this far from the line it names means a wrong line.
const _maxSnapMeters = 600.0;

/// One border: between `from` and `to` along the ways that `ways` selects
/// inside `box`. Without a position it starts or ends where it meets the
/// previous or next border of the same group.
typedef _Border = ({
  String id,
  String box,
  List<String> ways,
  String? from,
  String? to,
});

const _capital = '-34.72,-58.55,-34.50,-58.28';
const _west = '-34.72,-58.62,-34.44,-58.45';
const _south = '-34.86,-58.48,-34.64,-58.10';
const _cordoba = '-31.72,-64.60,-31.35,-63.95';

/// Selects the edges of rivers and other water mapped as areas.
const _banks = 'banks';
const _coast = ['"natural"="coastline"'];
const _cintura = ['"highway"]["ref"~"RP4"'];
const _route5 = ['"highway"~"trunk|primary"]["ref"~"RP5"'];
const _altaGracia = ['"highway"~"trunk|primary|secondary"]["ref"~"C45"'];
const _route20 = ['"highway"~"motorway|trunk|primary"]["ref"~"RN20|RN38"'];
const _mitre = [r'"railway"~"rail|disused|abandoned"]["ref"~"GM-(24|9)$"'];

final _groups = <List<_Border>>[
  [
    (
      id: 'coast_capital',
      box: '-34.68,-58.48,-34.51,-58.28',
      ways: _coast,
      from: '343140S 0582734W',
      to: '343928S 0581902W',
    ),
  ],
  [
    (
      id: 'general_paz',
      box: _capital,
      ways: ['"highway"="motorway"]["name"="Avenida General Paz"'],
      from: '344216S 0582738W',
      to: '343158S 0582750W',
    ),
  ],
  [
    (
      id: 'general_paz_crovara',
      box: _capital,
      ways: ['"highway"="motorway"]["name"="Avenida General Paz"'],
      from: '343158S 0582750W',
      to: '344029S 0583008W',
    ),
  ],
  [
    (
      id: 'coast_north',
      box: '-34.55,-58.53,-34.42,-58.44',
      ways: [..._coast, _banks],
      from: '342652S 0583033W',
      to: '343140S 0582734W',
    ),
  ],
  [
    (
      id: 'crovara',
      box: _west,
      ways: ['"highway"]["name"~"Esteban Crovara"'],
      from: '344029S 0583008W',
      to: '344201S 0583228W',
    ),
  ],
  [
    (
      id: 'cintura_south',
      box: _west,
      ways: _cintura,
      from: '344201S 0583228W',
      to: '344011S 0583548W',
    ),
  ],
  [
    (
      id: 'acceso_oeste',
      box: _west,
      ways: ['"highway"="motorway"]["ref"="RN7"'],
      from: '343755S 0583507W',
      to: '343754S 0583433W',
    ),
  ],
  [
    (
      id: 'cintura_north',
      box: _west,
      ways: _cintura,
      from: '343205S 0583433W',
      to: '342948S 0583315W',
    ),
  ],
  [
    (
      id: 'sucre',
      box: _west,
      ways: ['"highway"]["name"="Avenida Sucre"'],
      from: '342948S 0583315W',
      to: '342813S 0583319W',
    ),
  ],
  [
    (
      id: 'coast_quilmes',
      box: _south,
      ways: _coast,
      from: '343928S 0581902W',
      to: '344128S 0581514W',
    ),
    (
      id: 'acceso_ribera',
      box: _south,
      ways: ['"highway"]["name"="Avenida Tomás Espora"'],
      from: '344128S 0581514W',
      to: null,
    ),
    (
      id: 'autopista_la_plata',
      box: _south,
      ways: ['"highway"="motorway"]["name"~"Ricardo Balbín"'],
      from: null,
      to: null,
    ),
    (
      id: 'arroyo_gimenez',
      box: _south,
      ways: ['"waterway"]["name"~"^Arroyo Jim"'],
      from: null,
      to: null,
    ),
    (
      id: 'avenida_mitre',
      box: '-34.80,-58.26,-34.73,-58.15',
      ways: ['"highway"]["ref"="RP18"'],
      from: null,
      to: null,
    ),
    (
      id: 'hudson_gutierrez',
      box: '-34.86,-58.22,-34.77,-58.15',
      ways: ['"highway"="motorway"]["ref"="RNA004"'],
      from: null,
      to: null,
    ),
    (
      id: 'roca',
      box: '-34.86,-58.41,-34.76,-58.14',
      ways: ['"railway"="rail"]["name"~"Roca"'],
      from: null,
      to: '344634S 0582345W',
    ),
  ],
  [
    (
      id: 'sarmiento',
      box: '-34.80,-58.46,-34.74,-58.38',
      ways: ['"railway"="rail"]["name"~"Roca"'],
      from: '344634S 0582345W',
      to: '344710S 0582532W',
    ),
  ],
  [
    (
      id: 'route_210',
      box: _south,
      ways: ['"highway"="motorway"]["name"~"Camino Negro"'],
      from: '344340S 0582632W',
      to: '344216S 0582738W',
    ),
  ],
  [
    (
      id: 'campana_river',
      box: '-34.20,-59.02,-34.11,-58.90',
      ways: [_banks],
      from: '340904S 0585732W',
      // Where the bank meets the 3000 m arc.
      to: '340847S 0585548W',
    ),
  ],
  [
    (
      id: 'campana_tracks',
      box: '-34.22,-59.02,-34.11,-58.90',
      ways: ['"railway"="rail"]["name"~"Mitre"'],
      // Where the tracks meet the 3000 m arc.
      from: '341030S 0585616W',
      to: '340922S 0585738W',
    ),
  ],
  [
    (
      id: 'mitre_east',
      box: _cordoba,
      ways: _mitre,
      from: '313846S 0640103W',
      to: '313840S 0642033W',
    ),
  ],
  [
    (
      id: 'route_5',
      box: _cordoba,
      ways: _route5,
      from: '313616S 0642221W',
      to: '313010S 0641551W',
    ),
  ],
  [
    (
      id: 'alta_gracia_north',
      box: _cordoba,
      ways: _altaGracia,
      from: '313646S 0642633W',
      to: null,
    ),
    (
      id: 'route_20',
      box: _cordoba,
      ways: _route20,
      from: null,
      to: '312416S 0642815W',
    ),
  ],
  [
    (
      id: 'route_20_south',
      box: _cordoba,
      ways: _route20,
      from: '312416S 0642815W',
      to: null,
    ),
    (
      id: 'alta_gracia_middle',
      box: _cordoba,
      ways: _altaGracia,
      from: null,
      to: '313158S 0642703W',
    ),
  ],
  // The ring road of Córdoba, in quarters.
  for (final (index, (from, to)) in const [
    ('312441S 0641612W', '312117S 0641244W'),
    ('312117S 0641244W', '312343S 0640739W'),
    ('312343S 0640739W', '312804S 0641130W'),
    ('312804S 0641130W', '312441S 0641612W'),
  ].indexed)
    [
      (
        id: 'circunvalacion_${index + 1}',
        box: '-31.49,-64.30,-31.33,-64.08',
        ways: ['"highway"="motorway"]["name"~"Circunvalación"'],
        from: from,
        to: to,
      ),
    ],
  // The helicorridor over the river, between its two crossings with the ring.
  [
    (
      id: 'suquia',
      box: '-31.42,-64.26,-31.33,-64.10',
      ways: ['"waterway"="river"]["name"~"Suquía"'],
      from: '312142.3S 0641432.7W',
      to: '312424.2S 0640725.1W',
    ),
  ],
  // The border with Uruguay between the two points where it crosses the circle
  // of SAP 25.
  [
    (
      id: 'uruguay_river',
      box: '-31.31,-57.98,-31.24,-57.91',
      ways: ['"boundary"="administrative"]["admin_level"="2"'],
      from: '311545.95S 0575559.37W',
      to: '311704.39S 0575650.43W',
    ),
  ],
];

Future<void> main(List<String> arguments) async {
  final client = http.Client();
  final traced = <String, List<GeoPoint>>{};
  var failed = false;
  try {
    final groups = [
      for (final group in _groups)
        if (arguments.isEmpty ||
            group.any((border) => arguments.contains(border.id)))
          group,
    ];
    final ways = await _fetch(client, groups.expand((g) => g).toList());
    for (final group in groups) {
      final lines = [for (final border in group) _Lines(ways[border.id]!)];
      for (final (index, border) in group.indexed) {
        final from = border.from == null
            ? _meeting(lines[index], lines[index - 1])
            : AipZoneParser.parsePosition(border.from!);
        final to = border.to == null
            ? index + 1 < group.length
                ? _meeting(lines[index], lines[index + 1])
                : null
            : AipZoneParser.parsePosition(border.to!);
        if (lines[index].isEmpty || from == null || to == null) {
          stderr.writeln('${border.id}: no line');
          failed = true;
          continue;
        }
        final route = lines[index].route(from, to);
        if (route == null) {
          stderr.writeln('${border.id}: not connected');
          failed = true;
          continue;
        }
        final straight = Geo.distanceMeters(from, to);
        final snaps = [
          if (border.from != null) Geo.distanceMeters(from, route.points.first),
          if (border.to != null) Geo.distanceMeters(to, route.points.last),
        ];
        stderr.writeln(
          '${border.id}: ${route.meters.round()} m '
          '(straight ${straight.round()} m), '
          'gaps ${route.gapMeters.round()} m, '
          'published points at ${snaps.map((m) => m.round()).join(' and ')} m',
        );
        if (snaps.any((meters) => meters > _maxSnapMeters)) failed = true;
        traced[border.id] = [
          for (final point
              in OutlineBuffer.simplify(route.points, _toleranceMeters))
            Geo.round(point),
        ];
      }
    }
  } finally {
    client.close();
  }
  if (failed) {
    stderr.writeln('Not written: some borders could not be traced.');
    exitCode = 1;
    return;
  }
  if (arguments.isNotEmpty) return;
  final file = File.fromUri(Platform.script.resolve('traced_borders.json'));
  final body = [
    for (final MapEntry(key: id, value: points) in traced.entries)
      ' "$id": ${jsonEncode(points)}',
  ].join(',\n');
  await file.writeAsString('''
{
 "_comment": "Generated by trace_borders.dart from OpenStreetMap (© OpenStreetMap contributors, ODbL) on ${DateTime.now().toUtc().toIso8601String().substring(0, 10)}. [longitude, latitude].",
$body
}
''');
  stderr.writeln('Wrote ${traced.length} borders: ${file.path}');
}

/// The ways of every border, in one request: the public Overpass server limits
/// how often an address may ask.
Future<Map<String, List<List<GeoPoint>>>> _fetch(
  http.Client client,
  List<_Border> borders,
) async {
  final query = StringBuffer('[out:json][timeout:100];');
  for (final border in borders) {
    query.write('(');
    for (final filter in border.ways) {
      query.write(
        filter == _banks
            ? 'way["natural"="water"](${border.box});'
                'rel["natural"="water"](${border.box});way(r)(${border.box});'
            : 'way[$filter](${border.box});',
      );
    }
    // The count marks where the ways of this border end.
    query.write(')->.b;way.b;out geom;.b out count;');
  }
  final response = await client.post(
    Uri.parse('https://overpass-api.de/api/interpreter'),
    headers: {'User-Agent': 'zone-import/1.0'},
    body: {'data': '$query'},
  ).timeout(const Duration(minutes: 2));
  if (response.statusCode != 200) {
    throw HttpException('Overpass: HTTP ${response.statusCode}');
  }
  final body =
      jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
  if (body['remark'] case final Object remark) {
    throw HttpException('Overpass: $remark');
  }

  final result = <String, List<List<GeoPoint>>>{};
  var ways = <List<GeoPoint>>[];
  for (final element
      in (body['elements'] as List).cast<Map<String, dynamic>>()) {
    if (element['type'] == 'count') {
      result[borders[result.length].id] = ways;
      ways = [];
      continue;
    }
    ways.add([
      for (final point
          in (element['geometry'] as List).cast<Map<String, dynamic>>())
        [(point['lon'] as num).toDouble(), (point['lat'] as num).toDouble()],
    ]);
  }
  return result;
}

/// The point of [lines] nearest to [others].
GeoPoint? _meeting(_Lines lines, _Lines others) {
  GeoPoint? best;
  var nearest = double.infinity;
  for (final point in lines.nodes) {
    final distance = others.nearest(point)?.meters ?? double.infinity;
    if (distance < nearest) {
      nearest = distance;
      best = point;
    }
  }
  return best;
}

/// A network of lines to walk along.
class _Lines {
  _Lines(List<List<GeoPoint>> ways) {
    for (final way in ways) {
      for (var i = 1; i < way.length; i++) {
        _connect(way[i - 1], way[i], Geo.distanceMeters(way[i - 1], way[i]));
        _segments.add((way[i - 1], way[i]));
      }
    }
    final ends = [
      for (final way in ways) ...[way.first, way.last],
    ];
    for (var i = 0; i < ends.length; i++) {
      for (var j = i + 1; j < ends.length; j++) {
        if ((ends[i][1] - ends[j][1]).abs() > 0.004) continue;
        final meters = Geo.distanceMeters(ends[i], ends[j]);
        if (meters == 0 || meters > _maxGapMeters) continue;
        _connect(ends[i], ends[j], meters * _gapCost, isGap: true);
      }
    }
  }

  final _edges = <String, List<({GeoPoint to, double cost, bool isGap})>>{};
  final _nodes = <String, GeoPoint>{};
  final _segments = <(GeoPoint, GeoPoint)>[];

  bool get isEmpty => _segments.isEmpty;
  Iterable<GeoPoint> get nodes => _nodes.values;

  static String _key(GeoPoint p) => '${p[0]},${p[1]}';

  void _connect(GeoPoint a, GeoPoint b, double cost, {bool isGap = false}) {
    _nodes[_key(a)] = a;
    _nodes[_key(b)] = b;
    _edges.putIfAbsent(_key(a), () => []).add(
      (to: b, cost: cost, isGap: isGap),
    );
    _edges.putIfAbsent(_key(b), () => []).add(
      (to: a, cost: cost, isGap: isGap),
    );
  }

  /// The nearest point on the lines, with the segment it is on.
  ({GeoPoint point, double meters, (GeoPoint, GeoPoint) segment})? nearest(
    GeoPoint point,
  ) {
    ({GeoPoint point, double meters, (GeoPoint, GeoPoint) segment})? best;
    final (lonScale, latScale) = Geo.metersPerDegree(point[1]);
    for (final segment in _segments) {
      final (a, b) = segment;
      final (ax, ay) =
          ((a[0] - point[0]) * lonScale, (a[1] - point[1]) * latScale);
      final (bx, by) =
          ((b[0] - point[0]) * lonScale, (b[1] - point[1]) * latScale);
      final (dx, dy) = (bx - ax, by - ay);
      final length = dx * dx + dy * dy;
      final t =
          length == 0 ? 0.0 : (-(ax * dx + ay * dy) / length).clamp(0.0, 1.0);
      final (x, y) = (ax + t * dx, ay + t * dy);
      final meters = math.sqrt(x * x + y * y);
      if (best != null && meters >= best.meters) continue;
      best = (
        point: [point[0] + x / lonScale, point[1] + y / latScale],
        meters: meters,
        segment: segment,
      );
    }
    return best;
  }

  /// The shortest way along the lines between the points nearest to [from] and
  /// [to].
  ({List<GeoPoint> points, double meters, double gapMeters})? route(
    GeoPoint from,
    GeoPoint to,
  ) {
    for (final end in [from, to]) {
      final (:point, meters: _, :segment) = nearest(end)!;
      _connect(point, segment.$1, Geo.distanceMeters(point, segment.$1));
      _connect(point, segment.$2, Geo.distanceMeters(point, segment.$2));
    }
    final start = _key(nearest(from)!.point);
    final goal = _key(nearest(to)!.point);
    final cost = {start: 0.0};
    final previous = <String, ({String from, bool isGap})>{};
    final done = <String>{};
    final open = {start};
    while (open.isNotEmpty) {
      final current = open.reduce((a, b) => cost[a]! <= cost[b]! ? a : b);
      open.remove(current);
      if (current == goal) break;
      done.add(current);
      for (final edge in _edges[current]!) {
        final next = _key(edge.to);
        final total = cost[current]! + edge.cost;
        if (done.contains(next) || total >= (cost[next] ?? double.infinity)) {
          continue;
        }
        cost[next] = total;
        previous[next] = (from: current, isGap: edge.isGap);
        open.add(next);
      }
    }
    if (start != goal && !previous.containsKey(goal)) return null;

    final points = [_nodes[goal]!];
    var meters = 0.0;
    var gapMeters = 0.0;
    for (var at = goal; at != start; at = previous[at]!.from) {
      final step = previous[at]!;
      final length = Geo.distanceMeters(_nodes[at]!, _nodes[step.from]!);
      meters += length;
      if (step.isGap) gapMeters += length;
      points.add(_nodes[step.from]!);
    }
    return (
      points: points.reversed.toList(),
      meters: meters,
      gapMeters: gapMeters,
    );
  }
}
