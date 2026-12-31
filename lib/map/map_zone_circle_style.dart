import 'dart:ui';

import 'package:flight_rules_repository/flight_rules_repository.dart';
import 'package:latlong2/latlong.dart';

/// How much a zone stands out on the map.
enum ZoneEmphasis {
  /// The zone that decides the answer, or the one being looked at.
  strong,

  /// Zones while nothing is selected, and other zones at the selected point.
  normal,

  /// Zones that do not matter for the selected point.
  faint,
}

/// Platform-neutral look of one zone on the map.
class MapZoneCircleStyle {
  const MapZoneCircleStyle({
    required this.zone,
    required this.color,
    required this.fillColor,
    required this.strokeColor,
    required this.strokeWidth,
    this.emphasis = ZoneEmphasis.normal,
  });

  final FlyZone zone;

  /// Colour of the category, without transparency.
  final Color color;
  final Color fillColor;
  final Color strokeColor;
  final double strokeWidth;
  final ZoneEmphasis emphasis;

  String get id => zone.id;
  LatLng get center => zone.center;
  double get radiusMeters => zone.radiusMeters;

  /// Exact outline, drawn instead of a circle. When `null`, the zone is the
  /// circle given by [center] and [radiusMeters].
  List<ZonePolygon>? get boundary => zone.boundary;

  /// Zones that start above the ground have a dashed outline.
  bool get startsAboveGround =>
      (zone.lowerLimitMetersAgl ?? 0) > 0 ||
      (zone.lowerLimitMetersMsl ?? 0) > 0;
}
