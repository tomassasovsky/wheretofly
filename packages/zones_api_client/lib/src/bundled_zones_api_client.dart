import 'package:zones_api_client/src/aip_airspace.g.dart';
import 'package:zones_api_client/src/approach_surfaces.g.dart';
import 'package:zones_api_client/src/geo.dart';
import 'package:zones_api_client/src/madhel_aerodromes.g.dart';
import 'package:zones_api_client/src/models/zone_data.dart';
import 'package:zones_api_client/src/protected_areas.g.dart';
import 'package:zones_api_client/src/sites.g.dart';
import 'package:zones_api_client/src/zone_permission_ids.dart';

/// Data client that provides a bundled, offline snapshot of Argentine
/// drone-restriction zones, including the full ANAC MADHEL aerodrome catalog.
///
/// Aerodromes and heliports come from MADHEL, control zones and prohibited and
/// restricted areas from the AIP, park boundaries from IGN, and protected sites
/// from IGN and OpenStreetMap. Always confirm against ANAC NOTAMs before
/// flying.
/// Framework: Resolución ANAC 550/2025 as amended by 904/2026.
class BundledZonesApiClient {
  const BundledZonesApiClient();

  /// The bundled zones (synchronous).
  List<ZoneData> get zones => _zones;

  /// When the oldest source in the snapshot was downloaded.
  DateTime get snapshotDate => _snapshotDate;

  /// National park and reserve boundaries.
  List<ZoneData> get protectedAreas => _protectedAreas;

  /// When the AIP zones were last checked against the published documents.
  DateTime get aipCheckedAt => DateTime.parse(aipAirspaceCheckedAt);

  static final DateTime _snapshotDate = [
    DateTime.parse(madhelSnapshotDate),
    DateTime.parse(protectedAreasSnapshotDate),
    DateTime.parse(sitesSnapshotDate),
    DateTime.parse(aipAirspaceCheckedAt),
  ].reduce((a, b) => a.isBefore(b) ? a : b);

  /// Async surface mirroring `RemoteZonesApiClient`.
  Future<List<ZoneData>> fetchZones() async => _zones;

  static final List<ZoneData> _madhelAerodromes = loadBundledMadhelAerodromes();
  static final List<ZoneData> _aipAirspace = loadBundledAipAirspace();
  static final List<ZoneData> _protectedAreas = loadBundledProtectedAreas();

  static final List<ZoneData> _zones = [
    // ----------------------------------------------------------------
    // Aerodromes / heliports — full ANAC MADHEL catalog (offline snapshot).
    // Regenerate: dart run packages/zones_api_client/tool/import_madhel.dart
    // ----------------------------------------------------------------
    ..._madhelAerodromes,

    // ----------------------------------------------------------------
    // Control zones and prohibited, restricted and dangerous areas (AIP).
    // Regenerate:
    //   dart run packages/zones_api_client/tool/import_aip_airspace.dart
    // ----------------------------------------------------------------
    ..._aipAirspace,

    // ----------------------------------------------------------------
    // Military, security and prison sites with 2 km around them; energy,
    // water and industrial plants; government and diplomatic buildings.
    // Regenerate: dart run packages/zones_api_client/tool/import_sites.dart
    // ----------------------------------------------------------------
    ...loadBundledSites(),

    // ----------------------------------------------------------------
    // Approach and take-off climb surfaces of instrument runways, past the
    // 5 km of the aerodrome zones (RAAC 100.17 a, RAAC 154).
    // Regenerate:
    // dart run packages/zones_api_client/tool/import_approach_surfaces.dart
    // ----------------------------------------------------------------
    ..._approachSurfaces(),

    // ----------------------------------------------------------------
    // National parks and reserves — official IGN boundaries.
    // Regenerate:
    //   dart run packages/zones_api_client/tool/import_protected_areas.dart
    // ----------------------------------------------------------------
    ..._protectedAreas,
  ];

  static Iterable<ZoneData> _approachSurfaces() sync* {
    for (final (:icao, :runway, :hasIls, :floorMeters, :parts)
        in approachSurfaces) {
      final bounds = Geo.boundingCircle([for (final part in parts) ...part]);
      yield ZoneData(
        id: 'approach_${icao}_${runway}_$floorMeters',
        name: 'Aproximación y despegue, pista $runway ($icao)',
        categoryId: 'controlled_airspace',
        latitude: bounds.center[1],
        longitude: bounds.center[0],
        radiusMeters: bounds.radiusMeters,
        boundary: [
          for (final part in parts) [part],
        ],
        allowedPermissionIds: ZonePermissionIds.siteClearanceOnly,
        lowerLimitMetersAgl: floorMeters.toDouble(),
        details: 'No se puede volar dentro de las superficies de aproximación '
            'y de ascenso en el despegue de un aeródromo (RAAC 100.17 a). En '
            'esta parte la superficie pasa a $floorMeters m o más del suelo. '
            'Dimensiones de la RAAC 154 para pistas por instrumentos. '
            '${hasIls ? 'Cabecera con sistema de aterrizaje por instrumentos '
                'según la AIP.' : 'La AIP no dice en texto si esta cabecera '
                'es por instrumentos; se la incluye por precaución.'} '
            'Terreno: modelo de elevación de unos 30 m por píxel.',
      );
    }
  }
}
