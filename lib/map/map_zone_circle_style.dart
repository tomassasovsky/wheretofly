import 'dart:ui';

import 'package:flight_rules_repository/flight_rules_repository.dart';
import 'package:latlong2/latlong.dart';

/// Platform-neutral circle overlay for a single fly zone.
class MapZoneCircleStyle {
  const MapZoneCircleStyle({
    required this.id,
    required this.center,
    required this.radiusMeters,
    required this.fillColor,
    required this.strokeColor,
    required this.strokeWidth,
    this.boundary,
  });

  final String id;
  final LatLng center;
  final double radiusMeters;
  final Color fillColor;
  final Color strokeColor;
  final int strokeWidth;

  /// Exact outline, drawn instead of a circle. When `null`, the zone is the
  /// circle given by [center] and [radiusMeters].
  final List<ZonePolygon>? boundary;
}
