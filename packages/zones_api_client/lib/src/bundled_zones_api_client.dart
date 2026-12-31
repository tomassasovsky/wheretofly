import 'package:zones_api_client/src/madhel_aerodromes.g.dart';
import 'package:zones_api_client/src/models/zone_data.dart';
import 'package:zones_api_client/src/protected_areas.g.dart';

/// Data client that provides a bundled, offline snapshot of Argentine
/// drone-restriction zones, including the full ANAC MADHEL aerodrome catalog.
///
/// Aerodrome/heliport coordinates come from MADHEL and park boundaries from IGN;
/// government sites and infrastructure are curated manually. Always confirm against ANAC NOTAMs/AIP
/// before flying. Framework: Resolución ANAC 550/2025 and RAAC 100.
class BundledZonesApiClient {
  const BundledZonesApiClient();

  /// The bundled zones (synchronous).
  List<ZoneData> get zones => _zones;

  /// When the oldest source in the snapshot was downloaded.
  DateTime get snapshotDate => _snapshotDate;

  /// National park and reserve boundaries.
  List<ZoneData> get protectedAreas => _protectedAreas;

  static final DateTime _snapshotDate = [
    DateTime.parse(madhelSnapshotDate),
    DateTime.parse(protectedAreasSnapshotDate),
  ].reduce((a, b) => a.isBefore(b) ? a : b);

  /// Async surface mirroring `RemoteZonesApiClient`.
  Future<List<ZoneData>> fetchZones() async => _zones;

  static const _special = {'special_permit'};
  static const _none = <String>{};

  static final List<ZoneData> _madhelAerodromes = loadBundledMadhelAerodromes();
  static final List<ZoneData> _protectedAreas = loadBundledProtectedAreas();

  static final List<ZoneData> _zones = [
    // ----------------------------------------------------------------
    // Aerodromes / heliports — full ANAC MADHEL catalog (offline snapshot).
    // Regenerate: dart run packages/zones_api_client/tool/import_madhel.dart
    // ----------------------------------------------------------------
    ..._madhelAerodromes,

    // ----------------------------------------------------------------
    // Prohibited — national security / government / defence.
    // ----------------------------------------------------------------
    const ZoneData(
      id: 'prohibited_casa_rosada',
      name: 'Casa Rosada y Plaza de Mayo',
      categoryId: 'prohibited',
      latitude: -34.6080,
      longitude: -58.3702,
      radiusMeters: 700,
      allowedPermissionIds: _none,
      details: 'Sede del Poder Ejecutivo Nacional. Vuelo prohibido por '
          'seguridad.',
    ),
    const ZoneData(
      id: 'prohibited_quinta_olivos',
      name: 'Quinta de Olivos',
      categoryId: 'prohibited',
      latitude: -34.5093,
      longitude: -58.4856,
      radiusMeters: 2000,
      allowedPermissionIds: _none,
      details: 'Residencia presidencial. Vuelo prohibido por seguridad.',
    ),
    const ZoneData(
      id: 'prohibited_congreso',
      name: 'Congreso de la Nación',
      categoryId: 'prohibited',
      latitude: -34.6097,
      longitude: -58.3925,
      radiusMeters: 1000,
      allowedPermissionIds: _none,
      details: 'Edificio del Poder Legislativo Nacional.',
    ),
    const ZoneData(
      id: 'prohibited_campo_de_mayo',
      name: 'Campo de Mayo (guarnición militar)',
      categoryId: 'prohibited',
      latitude: -34.5200,
      longitude: -58.6700,
      radiusMeters: 6000,
      allowedPermissionIds: _none,
      details: 'Guarnición militar. Zona de defensa.',
    ),
    const ZoneData(
      id: 'military_puerto_belgrano',
      name: 'Base Naval Puerto Belgrano',
      categoryId: 'prohibited',
      latitude: -38.8950,
      longitude: -62.0950,
      radiusMeters: 8000,
      allowedPermissionIds: _none,
      details: 'Principal base naval del país. Zona de defensa.',
    ),

    // ----------------------------------------------------------------
    // Restricted — penitentiaries / security forces.
    // ----------------------------------------------------------------
    const ZoneData(
      id: 'restricted_penal_ezeiza',
      name: 'Complejo Penitenciario Federal de Ezeiza',
      categoryId: 'restricted',
      latitude: -34.8550,
      longitude: -58.5200,
      radiusMeters: 3000,
      allowedPermissionIds: _special,
      details: 'Establecimiento penitenciario federal. Zona restringida.',
    ),
    const ZoneData(
      id: 'military_moron',
      name: 'Guarnición Aérea Morón',
      categoryId: 'restricted',
      latitude: -34.6760,
      longitude: -58.6430,
      radiusMeters: 5000,
      allowedPermissionIds: _special,
      details: 'Instalación militar. Zona restringida.',
    ),

    // ----------------------------------------------------------------
    // Critical infrastructure.
    // ----------------------------------------------------------------
    const ZoneData(
      id: 'infra_atucha',
      name: 'Central Nuclear Atucha',
      categoryId: 'sensitive_infrastructure',
      latitude: -33.9670,
      longitude: -59.2030,
      radiusMeters: 5000,
      allowedPermissionIds: _none,
      details: 'Complejo nuclear. Infraestructura crítica de seguridad.',
    ),
    const ZoneData(
      id: 'infra_embalse',
      name: 'Central Nuclear Embalse',
      categoryId: 'sensitive_infrastructure',
      latitude: -32.2300,
      longitude: -64.4400,
      radiusMeters: 5000,
      allowedPermissionIds: _none,
      details: 'Central nuclear de Córdoba. Infraestructura crítica.',
    ),
    const ZoneData(
      id: 'infra_yacyreta',
      name: 'Represa de Yacyretá',
      categoryId: 'sensitive_infrastructure',
      latitude: -27.4830,
      longitude: -56.7170,
      radiusMeters: 6000,
      allowedPermissionIds: _none,
      details: 'Represa hidroeléctrica binacional. Infraestructura crítica.',
    ),
    const ZoneData(
      id: 'infra_salto_grande',
      name: 'Represa de Salto Grande',
      categoryId: 'sensitive_infrastructure',
      latitude: -31.2670,
      longitude: -57.9460,
      radiusMeters: 5000,
      allowedPermissionIds: _none,
      details: 'Represa hidroeléctrica binacional. Infraestructura crítica.',
    ),

    // ----------------------------------------------------------------
    // National parks and reserves — official IGN boundaries.
    // Regenerate:
    //   dart run packages/zones_api_client/tool/import_protected_areas.dart
    // ----------------------------------------------------------------
    ..._protectedAreas,
  ];
}
