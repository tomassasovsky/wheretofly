import 'package:equatable/equatable.dart';

/// GeoJSON `MultiPolygon` coordinates: polygons, each a list of rings (the
/// outer ring, then any holes), each a list of `[longitude, latitude]` points.
typedef ZoneBoundary = List<List<List<List<double>>>>;

/// Raw data-transfer object for a flight-restriction zone.
///
/// This is a *data layer* model: it uses primitive types and string ids only,
/// with no knowledge of the app's domain enums. The repository maps it to a
/// domain model.
class ZoneData extends Equatable {
  const ZoneData({
    required this.id,
    required this.name,
    required this.categoryId,
    required this.latitude,
    required this.longitude,
    required this.radiusMeters,
    required this.allowedPermissionIds,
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
  final String categoryId;

  /// Bounding-circle centre latitude. When [boundary] is set this is the
  /// approximate centroid; it is still used for culling and as a fallback.
  final double latitude;

  /// Bounding-circle centre longitude. See [latitude].
  final double longitude;

  /// Bounding-circle radius in metres. With [boundary] present this is the
  /// enclosing radius (used only for viewport culling and fallback rendering).
  final double radiusMeters;

  /// Exact outline, when the source provides one. `null` for zones that are a
  /// circle around a point (aerodromes, landmarks).
  final ZoneBoundary? boundary;

  /// Ids of the permission levels that allow flight in this zone.
  final Set<String> allowedPermissionIds;

  final String details;

  /// Vertical limits from OpenAIP (optional). When all null, the zone applies
  /// at every altitude inside the horizontal circle.
  final double? lowerLimitMetersAgl;
  final double? upperLimitMetersAgl;
  final double? lowerLimitMetersMsl;
  final double? upperLimitMetersMsl;

  /// When a temporary zone (NOTAM) starts and ends, in UTC. `null` for a
  /// permanent zone.
  final DateTime? activeFrom;
  final DateTime? activeTo;

  bool get hasVerticalLimits =>
      lowerLimitMetersAgl != null ||
      upperLimitMetersAgl != null ||
      lowerLimitMetersMsl != null ||
      upperLimitMetersMsl != null;

  @override
  List<Object?> get props => [
        id,
        name,
        categoryId,
        latitude,
        longitude,
        radiusMeters,
        boundary,
        allowedPermissionIds,
        details,
        lowerLimitMetersAgl,
        upperLimitMetersAgl,
        lowerLimitMetersMsl,
        upperLimitMetersMsl,
        activeFrom,
        activeTo,
      ];
}
