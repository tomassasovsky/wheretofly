// Downloads the sites that RAAC 100.17 (g), (h), (i) and (j) protect and writes
// the bundled snapshot.
//
// The Instituto Geográfico Nacional (IGN) publishes official positions but no
// outlines. The outlines come from OpenStreetMap (ODbL, © OpenStreetMap
// contributors): of the site itself or, when it is mapped as a point, of the
// building the point is in. `traced_sites.json` has outlines read from
// satellite images. A site with none of those is drawn from its position.
//
// Usage (from the app root):
//   dart run packages/zones_api_client/tool/import_sites.dart
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:http/http.dart' as http;
import 'package:zones_api_client/src/geo.dart';
import 'package:zones_api_client/src/outline_buffer.dart';
import 'package:zones_api_client/src/zone_permission_ids.dart';
import 'package:zones_api_client/zones_api_client.dart';

/// RAAC 100.17 (g).
const _forcesDistanceMeters = 2000.0;

/// A point this close to a building is taken as a point on its facade.
const _facadeMeters = 5.0;

/// An IGN power plant this close to one in OpenStreetMap that shares its name
/// is that one.
const _sameNameMeters = 1500.0;

/// An industrial area larger than this is not one plant.
const _maxPlantSquareMeters = 500000.0;

/// An IGN position this close to an outline of the same kind is that site.
const _sameSiteMeters = 300.0;

/// The distance the regulation recommends keeping from the sites of (h), (i)
/// and (j). Drawn around power lines and sites with only a position.
const _marginMeters = 25.0;

/// What the name of a military site mapped as a single point must contain. Some
/// of those points are shops or notes.
final _militaryName = RegExp(
  'ej[eé]rcito|regimiento|batall|brigada|artiller|caballer|naval|a[eé]rea|'
  'escuadr|compañía de|sección de|destacamento|puesto militar|estado mayor|'
  'fabricaciones militares|refugio militar|liceo|zapadores',
  caseSensitive: false,
);

/// Outlines are simplified so no removed point is further than this from the
/// result.
const _outlineToleranceMeters = 1.0;
const _lineToleranceMeters = 3.0;

final _overpass = Uri.parse('https://overpass-api.de/api/interpreter');

const _queries = {
  'forces': 'nwr["landuse"="military"](area.a);nwr["military"](area.a);'
      'nwr["amenity"="prison"](area.a);'
      'nwr["amenity"="police"]["name"~"gendarmer|prefectura",i](area.a);'
      'nwr["amenity"="police"]["operator"~"gendarmer|prefectura",i](area.a);',
  'plants': 'nwr["power"="plant"](area.a);'
      // Yacyretá and Salto Grande, mapped on the other side of the border.
      'rel(id:5671743,7646101);'
      'wr["power"="substation"](area.a);'
      'way["power"="line"](area.a);'
      'nwr["man_made"~"^(water_works|wastewater_plant)"](area.a);'
      'nwr["industrial"~"^(refinery|petroleum_terminal|oil_storage|'
      r'gas_storage|fuel_depot|chemical|petrochemical|gas_plant|gas)$"]'
      '(area.a);',
  'state': 'nwr["office"="diplomatic"](area.a);'
      'nwr["amenity"="embassy"](area.a);'
      'rel(id:2337969,2468981,9677674);',
  'offices': 'nwr["office"="government"](area.a);'
      r'nwr["amenity"~"^(townhall|courthouse|police)$"](area.a);'
      'nwr["building"="government"](area.a);',
};

/// The points of [_queries] whose building is looked up.
const _pointsQuery = r'(node["office"~"^(government|diplomatic)$"](area.a);'
    r'node["amenity"~"^(townhall|courthouse|police|embassy|prison)$"](area.a);'
    'node["building"="government"](area.a);'
    'node["landuse"="military"](area.a);node["military"](area.a);'
    'node["man_made"~"^(water_works|wastewater_plant)"](area.a);'
    'node["power"="plant"](area.a);)->.n;';

/// Buildings that an IGN position can be in by a small error of the position.
const _otherBuildings = {
  'apartments', 'chapel', 'church', 'hospital', 'hotel', 'house', //
  'residential', 'school',
};

/// Casa Rosada, Congreso de la Nación and Quinta de Olivos.
const _stateSites = {2337969, 2468981, 9677674};

/// Listed as in use, but closed. La Tablada, in OpenStreetMap and the IGN: the
/// regiment moved to Pigüé in 1995; part of the site is a shopping centre and
/// the rest is abandoned.
const _closedSites = {'site_r5408889', 'site_ign_military_210'};

enum _Kind {
  military('Instalación militar'),
  security('Fuerza de seguridad'),
  prison('Establecimiento penitenciario'),
  energy('Central eléctrica'),
  substation('Subestación eléctrica'),
  powerLine('Línea de alta tensión'),
  water('Planta de agua'),
  industry('Planta de combustibles o química'),
  state('Edificio público'),
  police('Dependencia policial'),
  diplomatic('Representación diplomática');

  const _Kind(this.label);
  final String label;

  bool get hasDistance =>
      this == military || this == security || this == prison;
}

typedef _Site = ({
  String id,
  _Kind kind,
  String name,
  ZoneBoundary shape,
  _Outline outline,
});

/// Where the outline of a site comes from.
enum _Outline { mapped, building, traced, none }

typedef _Footprint = ({
  List<GeoPoint> ring,
  Map<String, String> tags,
  _Box box,
});

/// West, south, east and north.
typedef _Box = ({double w, double s, double e, double n});

_Box _boxOf(Iterable<GeoPoint> points) => points.fold(
      (w: 180, s: 90, e: -180, n: -90),
      (box, p) => (
        w: math.min(box.w, p[0]),
        s: math.min(box.s, p[1]),
        e: math.max(box.e, p[0]),
        n: math.max(box.n, p[1]),
      ),
    );

Future<void> main() async {
  final client = http.Client();
  try {
    final osm = <Map<String, dynamic>>[];
    // One at a time: the public Overpass server allows two per address.
    for (final query in _queries.values) {
      osm.addAll(await _fetchOsm(client, query));
    }
    final [military, prisons, security, power] = await Future.wait([
      _fetchIgn(client, 'instalacion_militar_SU001'),
      _fetchIgn(client, 'estructuras_operativas_y_defensivas_090101'),
      _fetchIgn(client, 'estructuras_operativas_y_defensivas_FA517'),
      _fetchIgn(client, 'puntos_de_energia_AD010'),
    ]);

    final buildings = _footprints(
      await _fetchOsm(
        client,
        'way["building"](around.n:60);rel["building"](around.n:60);',
        before: _pointsQuery,
      ),
    );
    final byId = {
      for (final element in osm)
        if (_parseOsm(element) case final site?
            when !_closedSites.contains(site.id))
          site.id: _withBuilding(site, buildings, withinMeters: _facadeMeters),
    };
    final sites = _withoutNested(byId.values.toList());
    final fromOsm = sites.length;
    final onlyInIgn = <_Site>[];
    for (final (kind, features) in [
      (_Kind.military, military),
      (_Kind.prison, prisons),
      (
        _Kind.security,
        // `tes`: 1 Gendarmería Nacional, 2 Prefectura Naval.
        security.where((f) => [1, 2].contains(_properties(f)['tes'])),
      ),
      (_Kind.energy, power),
    ]) {
      for (final feature in features) {
        final site = _parseIgn(kind, feature);
        if (site != null &&
            !_closedSites.contains(site.id) &&
            !_isKnown(site, sites.take(fromOsm))) {
          onlyInIgn.add(site);
        }
      }
    }
    final around = _footprints(
      await _fetchOsm(
        client,
        [
          for (final site in onlyInIgn)
            if (site.shape.single.single.single
                case [final lon, final lat]) ...[
              'way["building"](around:120,$lat,$lon);',
              if (site.kind == _Kind.energy)
                'way["landuse"="industrial"](around:500,$lat,$lon);',
            ],
        ].join(),
      ),
    )
        .where(
          (area) =>
              !_otherBuildings.contains(area.tags['building']) &&
              (area.tags.containsKey('building') ||
                  _squareMeters(area.ring) <= _maxPlantSquareMeters),
        )
        .toList();
    sites.addAll([
      for (final site in onlyInIgn) _withBuilding(site, around),
    ]);
    _useTraced(sites);

    final counts = {
      for (final kind in _Kind.values)
        kind: sites.where((site) => site.kind == kind).length,
    };
    stderr
      ..writeln('$counts')
      ..writeln('outlines: ${{
        for (final outline in _Outline.values)
          outline.name: sites.where((s) => s.outline == outline).length,
      }}');
    if (counts[_Kind.military]! < 200 ||
        counts[_Kind.prison]! < 180 ||
        counts[_Kind.security]! < 300 ||
        counts[_Kind.energy]! < 400 ||
        counts[_Kind.state]! < 4000 ||
        counts[_Kind.police]! < 2000 ||
        !_stateSites.every((id) => sites.any((s) => s.id == 'site_r$id'))) {
      stderr.writeln('Too few sites; did a source change?');
      exitCode = 1;
      return;
    }
    _write(sites);
  } finally {
    client.close();
  }
}

Future<List<Map<String, dynamic>>> _fetchOsm(
  http.Client client,
  String query, {
  String before = '',
}) async {
  final response = await client.post(
    _overpass,
    headers: {'User-Agent': 'zone-import/1.0'},
    body: {
      'data': '[out:json][timeout:100];'
          'area["ISO3166-1"="AR"][admin_level=2]->.a;$before($query);out geom;',
    },
  ).timeout(const Duration(minutes: 2));
  if (response.statusCode != 200) {
    throw HttpException('Overpass: HTTP ${response.statusCode}');
  }
  final body = jsonDecode(utf8.decode(response.bodyBytes)) as Map;
  // Overpass reports a query that ran out of time or memory in `remark`.
  if (body['remark'] case final Object remark) {
    throw HttpException('Overpass: $remark');
  }
  return (body['elements'] as List).cast<Map<String, dynamic>>();
}

Future<List<Map<String, dynamic>>> _fetchIgn(
  http.Client client,
  String layer,
) async {
  final response = await client
      .get(
        Uri.parse('https://wms.ign.gob.ar/geoserver/ows').replace(
          queryParameters: {
            'service': 'WFS',
            'version': '2.0.0',
            'request': 'GetFeature',
            'typeNames': 'ign:$layer',
            'srsName': 'EPSG:4326',
            'outputFormat': 'application/json',
          },
        ),
      )
      .timeout(const Duration(minutes: 2));
  if (response.statusCode != 200) {
    throw HttpException('IGN $layer: HTTP ${response.statusCode}');
  }
  final body = jsonDecode(utf8.decode(response.bodyBytes)) as Map;
  return (body['features'] as List).cast<Map<String, dynamic>>();
}

Map<String, dynamic> _properties(Map<String, dynamic> feature) =>
    feature['properties'] as Map<String, dynamic>;

_Site? _parseIgn(_Kind kind, Map<String, dynamic> feature) {
  final [lon, lat, ...] =
      ((feature['geometry'] as Map)['coordinates'] as List).cast<num>();
  if (_isForeign(lat.toDouble(), lon.toDouble())) return null;
  final properties = _properties(feature);
  final name = (properties['fna'] as String? ?? '')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
  return (
    id: 'site_ign_${kind.name}_${properties['gid']}',
    kind: kind,
    name: name.isEmpty ? kind.label : name,
    shape: [
      [
        [
          Geo.round([lon.toDouble(), lat.toDouble()]),
        ],
      ],
    ],
    outline: _Outline.none,
  );
}

/// The British military sites in the Malvinas, inside the control zone of
/// Monte Agradable (Mount Pleasant). They do not belong to Argentine forces.
bool _isForeign(double lat, double lon) => lat < -51 && lon > -62;

_Site? _parseOsm(Map<String, dynamic> element) {
  final tags = (element['tags'] as Map? ?? {}).cast<String, String>();
  final kind = _kindOf(element['id'] as int, tags);
  if (kind == null) return null;
  if (kind == _Kind.military &&
      element['type'] == 'node' &&
      !_militaryName.hasMatch(tags['name'] ?? '')) {
    return null;
  }
  final shape = _shapeOf(element);
  if (shape.isEmpty) return null;
  final [lon, lat] = shape.first.first.first;
  if (kind == _Kind.military && _isForeign(lat, lon)) return null;
  final type = element['type'] as String;
  return (
    id: 'site_${type[0]}${element['id']}',
    kind: kind,
    name: tags['name'] ??
        (kind == _Kind.powerLine ? _lineName(tags['voltage']) : null) ??
        tags['operator'] ??
        (tags['industrial'] == 'gas' ? 'Instalación de gas' : kind.label),
    shape: shape,
    outline: kind == _Kind.powerLine ||
            shape.any((polygon) => polygon.first.length > 3)
        ? _Outline.mapped
        : _Outline.none,
  );
}

List<_Footprint> _footprints(List<Map<String, dynamic>> elements) => [
      for (final element in elements)
        for (final polygon in _shapeOf(element))
          if (polygon.first.length > 3)
            (
              ring: polygon.first,
              tags: (element['tags'] as Map).cast<String, String>(),
              box: _boxOf(polygon.first),
            ),
    ];

/// [site] with the outline of the building it is in, when it is a point.
_Site _withBuilding(
  _Site site,
  List<_Footprint> buildings, {
  double withinMeters = 0,
}) {
  if (site.outline != _Outline.none) return site;
  final point = site.shape.first.first.first;
  const margin = 0.0002;
  final close = buildings.where(
    (b) =>
        point[0] > b.box.w - margin &&
        point[0] < b.box.e + margin &&
        point[1] > b.box.s - margin &&
        point[1] < b.box.n + margin,
  );
  List<GeoPoint>? nearest;
  var nearestMeters = double.infinity;
  for (final building in close) {
    final meters = OutlineBuffer.contains(building.ring, point)
        ? 0.0
        : OutlineBuffer.distanceMeters(point, [building.ring]);
    // Of two around the point, the smaller one: a building before its land.
    if (meters < nearestMeters ||
        meters == nearestMeters &&
            _squareMeters(building.ring) < _squareMeters(nearest!)) {
      nearest = building.ring;
      nearestMeters = meters;
    }
  }
  if (nearest == null || nearestMeters > withinMeters) return site;
  return (
    id: site.id,
    kind: site.kind,
    name: site.name,
    shape: [
      [nearest],
    ],
    outline: _Outline.building,
  );
}

double _squareMeters(List<GeoPoint> ring) {
  final (lon, lat) = Geo.metersPerDegree(ring.first[1]);
  var sum = 0.0;
  for (var i = 0; i < ring.length; i++) {
    final [x1, y1] = ring[i];
    final [x2, y2] = ring[(i + 1) % ring.length];
    sum += (x1 - ring.first[0]) * (y2 - ring.first[1]) -
        (x2 - ring.first[0]) * (y1 - ring.first[1]);
  }
  return sum.abs() / 2 * lon * lat;
}

/// Uses the outlines in `traced_sites.json` for the sites that have none.
void _useTraced(List<_Site> sites) {
  final file = File.fromUri(Platform.script.resolve('traced_sites.json'));
  final traced = (jsonDecode(file.readAsStringSync())
      as Map<String, dynamic>)['sites'] as Map<String, dynamic>;
  for (var i = 0; i < sites.length; i++) {
    final site = sites[i];
    final ring = traced[site.id] as List?;
    if (ring == null || site.outline != _Outline.none) continue;
    sites[i] = (
      id: site.id,
      kind: site.kind,
      name: site.name,
      shape: [
        [
          [
            for (final point in ring.cast<List<dynamic>>())
              [for (final value in point) (value as num).toDouble()],
          ],
        ],
      ],
      outline: _Outline.traced,
    );
  }
}

/// "Línea de 132 kV"; the highest when it carries several.
String? _lineName(String? voltage) {
  final volts = [
    for (final part in (voltage ?? '').split(';'))
      if (int.tryParse(part.trim()) case final value?) value,
  ]..sort();
  return volts.isEmpty
      ? null
      : 'Línea de ${(volts.last / 1000).toString().replaceFirst('.0', '')} kV';
}

_Kind? _kindOf(int id, Map<String, String> tags) {
  final name = '${tags['name'] ?? ''} ${tags['operator'] ?? ''}';
  if (_stateSites.contains(id)) return _Kind.state;
  if (tags.keys.any((key) => RegExp('^(abandoned|disused)').hasMatch(key)) ||
      RegExp('abandonad|histórico', caseSensitive: false).hasMatch(name)) {
    return null;
  }
  if (tags['amenity'] == 'prison') return _Kind.prison;
  if (RegExp('gendarmer|prefectura', caseSensitive: false).hasMatch(name)) {
    return _Kind.security;
  }
  if (tags['landuse'] == 'military' ||
      const {
        'airfield', 'ammunition', 'barracks', 'base', 'naval_base', //
        'office', 'school',
      }.contains(tags['military'])) {
    return _Kind.military;
  }
  if (tags['office'] == 'diplomatic' || tags['amenity'] == 'embassy') {
    return tags['consulate'] == 'honorary_consul' ? null : _Kind.diplomatic;
  }
  if (tags['amenity'] == 'police') return _Kind.police;
  if (tags['office'] == 'government' ||
      tags['building'] == 'government' ||
      const {'townhall', 'courthouse'}.contains(tags['amenity'])) {
    return _Kind.state;
  }
  if (tags['power'] == 'plant') return _Kind.energy;
  if (tags['power'] == 'line') return _Kind.powerLine;
  if (tags['power'] == 'substation') {
    return tags['substation'] == 'minor_distribution' ? null : _Kind.substation;
  }
  if (tags.containsKey('man_made') &&
      RegExp('^(water_works|wastewater_plant)').hasMatch(tags['man_made']!)) {
    return _Kind.water;
  }
  if (tags.containsKey('industrial')) return _Kind.industry;
  return null;
}

ZoneBoundary _shapeOf(Map<String, dynamic> element) {
  List<GeoPoint> line(Object? geometry) => [
        for (final point
            in (geometry as List? ?? []).whereType<Map<String, dynamic>>())
          Geo.round([
            (point['lon'] as num).toDouble(),
            (point['lat'] as num).toDouble(),
          ]),
      ];

  switch (element['type']) {
    case 'node':
      return [
        [
          line([element]),
        ],
      ];
    case 'way':
      final ring = line(element['geometry']);
      return ring.isEmpty
          ? []
          : [
              [ring],
            ];
    default:
      List<List<GeoPoint>> rings(bool Function(String role) test) => _joined([
            for (final member in (element['members'] as List? ?? [])
                .cast<Map<String, dynamic>>())
              if (member['type'] == 'way' && test(member['role'] as String))
                line(member['geometry']),
          ]);
      final outers = rings((role) => role != 'inner');
      final inners = rings((role) => role == 'inner');
      return [
        for (final outer in outers)
          [
            outer,
            for (final inner in inners)
              if (OutlineBuffer.contains(outer, inner.first)) inner,
          ],
      ];
  }
}

/// Joins ways that share an end point into rings.
List<List<GeoPoint>> _joined(List<List<GeoPoint>> ways) {
  bool same(GeoPoint a, GeoPoint b) => a[0] == b[0] && a[1] == b[1];
  final open = ways.where((way) => way.length > 1).toList();
  final rings = <List<GeoPoint>>[];
  while (open.isNotEmpty) {
    var ring = open.removeLast();
    while (!same(ring.first, ring.last)) {
      final index = open.indexWhere(
        (way) => same(way.first, ring.last) || same(way.last, ring.last),
      );
      if (index < 0) break;
      final way = open.removeAt(index);
      ring = [
        ...ring,
        ...(same(way.first, ring.last) ? way : way.reversed).skip(1),
      ];
    }
    rings.add(ring);
  }
  return rings;
}

/// Leaves out the sites inside another one of the same kind, such as the
/// buildings of a base or two offices in one building.
List<_Site> _withoutNested(List<_Site> sites) {
  final boxes = [
    for (final site in sites)
      _boxOf([for (final polygon in site.shape) ...polygon.first]),
  ];
  bool isNested(int i) {
    final site = sites[i];
    if (site.kind == _Kind.powerLine) return false;
    for (var j = 0; j < sites.length; j++) {
      final other = sites[j];
      if (i == j ||
          other.kind != site.kind ||
          other.outline == _Outline.none ||
          boxes[j].w > boxes[i].w ||
          boxes[j].s > boxes[i].s ||
          boxes[j].e < boxes[i].e ||
          boxes[j].n < boxes[i].n) {
        continue;
      }
      final isInside = site.shape.every(
        (polygon) => polygon.first.every((p) => _distance(p, other) == 0),
      );
      // Of two with the same outline, one stays.
      if (isInside &&
          (_distance(other.shape.first.first.first, site) > 0 ||
              other.id.compareTo(site.id) < 0)) {
        return true;
      }
    }
    return false;
  }

  return [
    for (var i = 0; i < sites.length; i++)
      if (!isNested(i)) sites[i],
  ];
}

double _distance(GeoPoint point, _Site site) => OutlineBuffer.distanceMeters(
      point,
      [for (final polygon in site.shape) polygon.first],
    );

/// A cheap check before measuring.
bool _isNear(_Site a, _Site b) {
  final [lonA, latA] = a.shape.first.first.first;
  final [lonB, latB] = b.shape.first.first.first;
  return (lonA - lonB).abs() < 1 && (latA - latB).abs() < 1;
}

/// Whether [site], an IGN position, is one of [others]. Forces share sites, so
/// a military outline also counts for a security force and the reverse.
bool _isKnown(_Site site, Iterable<_Site> others) => others.any(
      (other) =>
          (other.kind == site.kind ||
              other.kind.hasDistance && site.kind.hasDistance) &&
          _isNear(site, other) &&
          _distance(site.shape.first.first.first, other) <=
              (site.kind == _Kind.energy && _shareName(site.name, other.name)
                  ? _sameNameMeters
                  : _sameSiteMeters),
    );

/// Whether the names have a word in common that tells plants apart.
bool _shareName(String a, String b) {
  const common = {
    'central', 'centro', 'electrica', 'hidroelectrica', 'parque', 'planta', //
    'power', 'plant', 'solar', 'eolico', 'termica', 'termo', 'cooperativa',
    'usina', 'hidraulica', 'nuclear', 'fotovoltaico',
  };
  Set<String> words(String name) => name
      .toLowerCase()
      .replaceAllMapped(
        RegExp('[áéíóú]'),
        (m) => 'aeiou'['áéíóú'.indexOf(m[0]!)],
      )
      .split(RegExp('[^a-zñ]+'))
      .where((word) => word.length > 3 && !common.contains(word))
      .toSet();
  return words(a).intersection(words(b)).isNotEmpty;
}

ZoneData _toZone(_Site site) {
  final hasOutline = site.outline != _Outline.none;
  final distance = site.kind.hasDistance
      ? _forcesDistanceMeters
      : hasOutline
          ? 0.0
          : _marginMeters;
  final boundary = site.kind == _Kind.powerLine
      ? OutlineBuffer.strips(
          OutlineBuffer.simplify(
            site.shape.single.single,
            _lineToleranceMeters,
          ),
          _marginMeters + _lineToleranceMeters,
        )
      : !hasOutline
          ? null
          : distance > 0
              ? OutlineBuffer.around(
                  [for (final polygon in site.shape) polygon.first],
                  distance,
                )
              : [
                  for (final polygon in site.shape)
                    [
                      for (final ring in polygon)
                        OutlineBuffer.simplify(ring, _outlineToleranceMeters),
                    ],
                ];
  final bounds = boundary == null
      ? (center: site.shape.first.first.first, radiusMeters: distance)
      : Geo.boundingCircle(
          [for (final polygon in boundary) ...polygon.first],
        );
  final source = site.outline == _Outline.traced
      ? 'Contorno medido en imagen satelital, con unos 10 m de error.'
      : hasOutline
          ? 'Contorno'
              '${site.outline == _Outline.building ? ' del edificio' : ''}: '
              '© colaboradores de OpenStreetMap.'
          : site.id.startsWith('site_ign')
              ? 'Medido desde la posición publicada por el IGN; no hay '
                  'contorno publicado.'
              : 'Medido desde la posición en OpenStreetMap (© colaboradores); '
                  'no hay contorno publicado.';
  final rule = switch (site.kind) {
    _Kind.military ||
    _Kind.security ||
    _Kind.prison =>
      'No se puede volar sobre instalaciones de las Fuerzas Armadas, de '
          'Seguridad o penitenciarias ni a menos de 2 km de ellas, salvo '
          'autorización de la fuerza (RAAC 100.17 g).',
    _Kind.energy ||
    _Kind.water ||
    _Kind.industry =>
      'No se puede volar por encima sin autorización del propietario o '
          'explotador (RAAC 100.17 h). Se recomienda mantener 25 m de '
          'distancia.',
    _Kind.powerLine =>
      'No se puede volar por encima sin autorización del operador '
          '(RAAC 100.17 j). La franja incluye los 25 m de distancia '
          'recomendados a cada lado.',
    _Kind.substation =>
      'No se puede volar sobre transformadores ni líneas de alta tensión sin '
          'autorización del operador (RAAC 100.17 j). Se recomienda mantener '
          '25 m de distancia.',
    _Kind.state ||
    _Kind.police ||
    _Kind.diplomatic =>
      'No se puede volar por encima sin autorización (RAAC 100.17 i). Se '
          'recomienda mantener 25 m de distancia.',
  };
  return ZoneData(
    id: site.id,
    name: site.name,
    categoryId: switch (site.kind) {
      _Kind.military || _Kind.security || _Kind.prison => 'restricted',
      _Kind.state || _Kind.police || _Kind.diplomatic => 'restricted',
      _ => 'sensitive_infrastructure',
    },
    latitude: bounds.center[1],
    longitude: bounds.center[0],
    radiusMeters: bounds.radiusMeters,
    boundary: boundary,
    allowedPermissionIds: ZonePermissionIds.siteClearanceOnly,
    details: '${site.kind.label}. $rule $source',
  );
}

void _write(List<_Site> sites) {
  final zones = [
    for (final site in sites..sort((a, b) => a.id.compareTo(b.id)))
      _toZone(site),
  ];
  final lines = [
    for (final zone in zones) jsonEncode(ZoneGeoJson.encodeFeature(zone)),
  ];
  final file = File.fromUri(Platform.script.resolve('../lib/src/sites.g.dart'))
    ..writeAsStringSync('''
// GENERATED CODE - DO NOT MODIFY BY HAND
//
// Generated by: dart run packages/zones_api_client/tool/import_sites.dart
// Sources: Instituto Geográfico Nacional (positions) and OpenStreetMap
// (outlines, © OpenStreetMap contributors, ODbL)
// Entries: ${zones.length}

import 'package:zones_api_client/src/models/zone_data.dart';
import 'package:zones_api_client/src/zone_geojson.dart';

/// When this snapshot was downloaded.
const sitesSnapshotDate = '${DateTime.now().toUtc().toIso8601String()}';

const _snapshotGeoJson = r\'\'\'
{"type":"FeatureCollection","features":[
${lines.join(',\n')}
]}\'\'\';

/// Parses the bundled military, security, prison, energy, water, industrial,
/// government and diplomatic sites.
List<ZoneData> loadBundledSites() => ZoneGeoJson.decode(_snapshotGeoJson);
''');
  stderr.writeln('Wrote ${zones.length} sites: ${file.path}');
}
