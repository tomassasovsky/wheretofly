import 'package:equatable/equatable.dart';
import 'package:latlong2/latlong.dart';

/// One part of a zone outline: an [outer] ring minus its [holes].
class ZonePolygon extends Equatable {
  const ZonePolygon({required this.outer, this.holes = const []});

  final List<LatLng> outer;

  /// Enclaves inside [outer] that are not part of the zone.
  final List<List<LatLng>> holes;

  /// Whether [point] is inside [outer] and outside every hole.
  bool contains(LatLng point) =>
      _inRing(point, outer) && !holes.any((hole) => _inRing(point, hole));

  /// Even-odd ray casting in lon/lat space. Adequate at zone scale, where the
  /// planar approximation error is far below the source data resolution.
  static bool _inRing(LatLng p, List<LatLng> ring) {
    final x = p.longitude;
    final y = p.latitude;
    var inside = false;
    for (var i = 0, j = ring.length - 1; i < ring.length; j = i++) {
      final xi = ring[i].longitude;
      final yi = ring[i].latitude;
      final xj = ring[j].longitude;
      final yj = ring[j].latitude;
      final crosses =
          (yi > y) != (yj > y) && x < (xj - xi) * (y - yi) / (yj - yi) + xi;
      if (crosses) inside = !inside;
    }
    return inside;
  }

  @override
  List<Object?> get props => [outer, holes];
}
