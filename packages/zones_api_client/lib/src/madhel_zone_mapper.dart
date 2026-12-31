import 'package:zones_api_client/src/aerodrome_runways.g.dart';
import 'package:zones_api_client/src/geo.dart';
import 'package:zones_api_client/src/models/zone_data.dart';
import 'package:zones_api_client/src/zone_permission_ids.dart';

/// Maps ANAC MADHEL aerodrome and heliport records to [ZoneData], with the
/// distances of Resolución ANAC 904/2026.
///
/// The control zone (CTR) of a controlled aerodrome is a separate zone, taken
/// from the AIP.
///
/// Source: https://datos.anac.gob.ar/madhel/api/v2/airports/
abstract final class MadhelZoneMapper {
  /// RAAC 100.15 (g): 5 km from the runway thresholds.
  static const _aerodromeRadiusMeters = 5000.0;

  /// Added when no source has the runway (four strips in farmland). The rule
  /// counts from the thresholds and MADHEL gives one point; three out of four
  /// known runways end closer than this to that point.
  static const _unknownRunwayMarginMeters = 850.0;

  /// RAAC 100.17 (c) (i): 1 nautical mile from the heliport reference point.
  static const _heliportRadiusMeters = 1852.0;

  /// RAAC 100.17 (c) (ii): up to 2 nautical miles, no higher than 150 ft.
  static const _heliportOuterRadiusMeters = 3704.0;
  static const _heliportOuterCeilingMeters = 45.72;

  /// Aerodromes whose identifier starts with H, the letter MADHEL uses for
  /// heliports. The list has no type field, so these are written down: HDS and
  /// HGS are `AD` in their MADHEL record, and IGN maps an airfield and no
  /// heliport at the other five.
  static const _aerodromesStartingWithH = {
    'HDS', 'HGS', 'HSJ', 'HUE', 'HUG', 'HUI', 'HUM', //
  };

  static final _outOfService = RegExp('CLSD|CERRADO|INHABILITADO');

  /// Whether [localId] identifies a heliport.
  static bool isHeliport(String localId) =>
      localId.startsWith('H') && !_aerodromesStartingWithH.contains(localId);

  /// The zones of one entry of the MADHEL list (`results[]`): one for an
  /// aerodrome, two for a heliport, none when it is out of service or has no
  /// position.
  static List<ZoneData> fromListEntry(Map<String, dynamic> entry) {
    final localId = entry['local_identifier'];
    if (localId is! String || localId.isEmpty) return const [];

    final rawName = entry['human_readable_identifier'];
    final name = rawName is String && rawName.isNotEmpty ? rawName : localId;
    if (_outOfService.hasMatch(name.toUpperCase())) return const [];

    final position = _position(entry);
    if (position == null) return const [];

    return isHeliport(localId)
        ? _heliport(localId, name, position)
        : [_aerodrome(localId, name, position)];
  }

  /// Parses a list with the shape of the list API's `results`.
  static List<ZoneData> fromSnapshotJson(List<dynamic> entries) => [
        for (final entry in entries.whereType<Map<String, dynamic>>())
          ...fromListEntry(entry),
      ];

  static GeoPoint? _position(Map<String, dynamic> entry) {
    if (entry
        case {
          'the_geom': {
            'geometry': {'coordinates': [final num lon, final num lat, ...]},
          },
        }) {
      return [lon.toDouble(), lat.toDouble()];
    }
    return null;
  }

  static ZoneData _aerodrome(String localId, String name, GeoPoint position) {
    final upper = name.toUpperCase();
    final isControlled =
        upper.contains('CONTROLADO') && !upper.contains('NO CONTROLADO');
    final authority = isControlled
        ? 'del control de tránsito aéreo'
        : 'del jefe del aeródromo';
    final thresholds = aerodromeThresholds[localId];
    final boundary = thresholds == null
        ? null
        : [
            [Geo.unionOfCircles(thresholds.points, _aerodromeRadiusMeters)],
          ];
    final bounds = boundary == null
        ? (
            center: position,
            radiusMeters: _aerodromeRadiusMeters + _unknownRunwayMarginMeters,
          )
        : Geo.boundingCircle(boundary.single.single);
    final measured = switch (thresholds?.source) {
      'aip' => '5 km desde los umbrales de pista publicados en la AIP',
      'osm' => '5 km desde los extremos de pista en OpenStreetMap '
          '(© colaboradores)',
      'ign' => '5 km desde los extremos de pista del IGN',
      'imagery' => '5 km desde los extremos de pista medidos en imagen '
          'satelital',
      _ => '5 km desde la pista, que no figura en ninguna fuente; se suman '
          '850 m a la posición publicada en MADHEL',
    };
    return ZoneData(
      id: 'madhel_$localId',
      name: name,
      categoryId: isControlled ? 'controlled_airspace' : 'restricted',
      latitude: bounds.center[1],
      longitude: bounds.center[0],
      radiusMeters: bounds.radiusMeters,
      boundary: boundary,
      allowedPermissionIds: ZonePermissionIds.siteClearanceOnly,
      details: 'Aeródromo ${isControlled ? '' : 'no '}controlado: $measured. '
          'La Categoría Abierta no puede operar acá (RAAC 101.10). Las demás '
          'operaciones necesitan autorización previa $authority y tienen un '
          'máximo de 43 m sobre la elevación del umbral más cercano; no se '
          'puede volar en las superficies de aproximación y ascenso '
          '(RAAC 100.15 y 100.17). Fuente: MADHEL (ANAC).',
    );
  }

  static List<ZoneData> _heliport(
    String localId,
    String name,
    GeoPoint position,
  ) =>
      [
        ZoneData(
          id: 'madhel_$localId',
          name: name,
          categoryId: 'restricted',
          latitude: position[1],
          longitude: position[0],
          radiusMeters: _heliportRadiusMeters,
          allowedPermissionIds: ZonePermissionIds.siteClearanceOnly,
          details: 'Helipuerto: no se puede volar a menos de 1 milla náutica '
              '(1,85 km) sin coordinarlo antes con el control de tránsito '
              'aéreo o con el titular del helipuerto (RAAC 100.17). '
              'Fuente: MADHEL (ANAC).',
        ),
        ZoneData(
          id: 'madhel_${localId}_outer',
          name: name,
          categoryId: 'restricted',
          latitude: position[1],
          longitude: position[0],
          radiusMeters: _heliportOuterRadiusMeters,
          lowerLimitMetersAgl: _heliportOuterCeilingMeters,
          allowedPermissionIds: ZonePermissionIds.siteClearanceOnly,
          details: 'Cerca de un helipuerto: entre 1 y 2 millas náuticas '
              '(1,85 a 3,7 km) no se puede volar a más de 150 ft (45 m) sin '
              'coordinarlo antes con el control de tránsito aéreo o con el '
              'titular del helipuerto (RAAC 100.17). Fuente: MADHEL (ANAC).',
        ),
      ];
}
