import 'dart:math' as math;

import 'package:equatable/equatable.dart';
import 'package:flight_rules_repository/src/models/permission_level.dart';
import 'package:flight_rules_repository/src/models/zone_category.dart';
import 'package:flight_rules_repository/src/models/zone_polygon.dart';
import 'package:latlong2/latlong.dart';

/// Domain model: a geofenced area with a flight restriction. The footprint is
/// the [boundary] when present, otherwise a circle of [radiusMeters]
/// around [center].
class FlyZone extends Equatable {
  const FlyZone({
    required this.id,
    required this.name,
    required this.category,
    required this.center,
    required this.radiusMeters,
    required this.permissionsThatAllowFlight,
    required this.details,
    this.boundary,
    this.lowerLimitMetersAgl,
    this.upperLimitMetersAgl,
    this.lowerLimitMetersMsl,
    this.upperLimitMetersMsl,
    this.activeFrom,
    this.activeTo,
  });

  final String id;
  final String name;
  final ZoneCategory category;

  /// Bounding-circle centre. With [boundary] set this is the approximate
  /// centroid, retained for culling and as a circular fallback.
  final LatLng center;

  /// Bounding-circle radius in metres. See [center].
  final double radiusMeters;

  /// Exact outline, or `null` for circular zones. A zone can have several
  /// separate parts.
  final List<ZonePolygon>? boundary;

  /// The permission levels under which flight in this zone is allowed. An empty
  /// set means flight is never allowed here without a bespoke clearance.
  final Set<PermissionLevel> permissionsThatAllowFlight;

  final String details;

  final double? lowerLimitMetersAgl;
  final double? upperLimitMetersAgl;
  final double? lowerLimitMetersMsl;
  final double? upperLimitMetersMsl;

  /// When a temporary zone starts and ends. `null` for a permanent zone.
  final DateTime? activeFrom;
  final DateTime? activeTo;

  bool get hasVerticalLimits =>
      lowerLimitMetersAgl != null ||
      upperLimitMetersAgl != null ||
      lowerLimitMetersMsl != null ||
      upperLimitMetersMsl != null;

  /// Whether [point] falls inside this zone: inside any part of [boundary]
  /// when present, otherwise within [radiusMeters] of [center].
  bool contains(LatLng point) {
    if (!_isNearby(point)) return false;
    final polygons = boundary;
    if (polygons == null) {
      return _vincenty(center, point) <= radiusMeters;
    }
    return polygons.any((polygon) => polygon.contains(point));
  }

  /// Whether this zone applies at [time]. Only temporary zones have an end.
  bool isActiveAt(DateTime time) =>
      !(activeFrom?.isAfter(time) ?? false) &&
      !(activeTo?.isBefore(time) ?? false);

  /// A cheap check that leaves out almost every zone: whether [point] is in the
  /// box around the bounding circle, taken 1% larger.
  bool _isNearby(LatLng point) {
    final degrees = radiusMeters * 1.01 / _minMetersPerDegree;
    if ((point.latitude - center.latitude).abs() > degrees) return false;
    final scale = math.cos(center.latitudeInRad);
    return (point.longitude - center.longitude).abs() * scale <= degrees * 1.05;
  }

  /// Length of the shortest degree of latitude on WGS84.
  static const _minMetersPerDegree = 110574.0;

  /// Geodesic distance on WGS84.
  static double _vincenty(LatLng a, LatLng b) =>
      const Vincenty().distance(a, b);

  /// Whether any part of [[minAgl], [maxAgl]] overlaps this zone vertically.
  bool overlapsAltitudeRange(
    double minAgl,
    double maxAgl, {
    double groundElevationMslMeters = 0,
  }) {
    if (!hasVerticalLimits) return true;
    final minMsl = minAgl + groundElevationMslMeters;
    final maxMsl = maxAgl + groundElevationMslMeters;

    if (lowerLimitMetersAgl != null || upperLimitMetersAgl != null) {
      if (!_intervalsOverlap(
        minAgl,
        maxAgl,
        lowerLimitMetersAgl ?? 0,
        upperLimitMetersAgl ?? double.infinity,
      )) {
        return false;
      }
    }
    if (lowerLimitMetersMsl != null || upperLimitMetersMsl != null) {
      if (!_intervalsOverlap(
        minMsl,
        maxMsl,
        lowerLimitMetersMsl ?? 0,
        upperLimitMetersMsl ?? double.infinity,
      )) {
        return false;
      }
    }
    return true;
  }

  static bool _intervalsOverlap(
    double aMin,
    double aMax,
    double bMin,
    double bMax,
  ) =>
      aMin <= bMax && bMin <= aMax;

  /// Whether a pilot holding [permission] may fly inside this zone.
  bool allowsFlightFor(PermissionLevel permission) =>
      permissionsThatAllowFlight.contains(permission);

  @override
  List<Object?> get props => [
        id,
        name,
        category,
        center.latitude,
        center.longitude,
        radiusMeters,
        boundary,
        permissionsThatAllowFlight,
        details,
        lowerLimitMetersAgl,
        upperLimitMetersAgl,
        lowerLimitMetersMsl,
        upperLimitMetersMsl,
        activeFrom,
        activeTo,
      ];
}
