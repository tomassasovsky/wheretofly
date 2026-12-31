import 'package:flight_rules_repository/flight_rules_repository.dart';
import 'package:latlong2/latlong.dart';

const testPoint = LatLng(-34.55, -58.65);

/// Zone around [testPoint]. Needs a special permit unless told otherwise.
FlyZone testZone(
  String id, {
  String? name,
  ZoneCategory category = ZoneCategory.restricted,
  double radiusMeters = 5000,
  Set<PermissionLevel> permits = const {PermissionLevel.specialPermit},
  String details = 'Details',
  double? fromMetersAgl,
  double? fromMetersMsl,
}) {
  return FlyZone(
    id: id,
    name: name ?? id,
    category: category,
    center: testPoint,
    radiusMeters: radiusMeters,
    permissionsThatAllowFlight: permits,
    details: details,
    lowerLimitMetersAgl: fromMetersAgl,
    lowerLimitMetersMsl: fromMetersMsl,
  );
}

FlightAssessment testAssessment(
  VerdictStatus status, {
  PermissionLevel permission = PermissionLevel.recreational,
  FlightModality modality = FlightModality.vlos,
  bool modalityAllowed = true,
  List<FlyZone> zones = const [],
  List<FlyZone> skipped = const [],
  List<VerdictReason> reasons = const [],
}) {
  return FlightAssessment(
    permission: permission,
    modality: modality,
    status: status,
    modalityAllowed: modalityAllowed,
    altitudeRange: AltitudeRange.openCategoryDefault,
    zones: zones,
    skippedByAltitude: skipped,
    reasons: reasons,
  );
}
