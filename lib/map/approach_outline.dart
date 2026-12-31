import 'dart:math' as math;

import 'package:flight_rules_repository/flight_rules_repository.dart';
import 'package:latlong2/latlong.dart';

/// Joins the cells of each approach surface for drawing.
///
/// The data divides a surface into cells, because each one starts at its own
/// height. On the map they are one area.
abstract final class ApproachOutline {
  static const _prefix = 'approach_';

  static final _joined = Expando<List<FlyZone>>();

  /// Id of the surface that the cell with [zoneId] belongs to. Other zones keep
  /// their own id.
  static String surfaceIdOf(String zoneId) => zoneId.startsWith(_prefix)
      ? zoneId.substring(0, zoneId.lastIndexOf('_'))
      : zoneId;

  /// [zones] with one zone for each approach surface. The result is kept while
  /// [zones] is in use.
  static List<FlyZone> joined(List<FlyZone> zones) =>
      _joined[zones] ??= _join(zones);

  static List<FlyZone> _join(List<FlyZone> zones) {
    final surfaces = <String, List<FlyZone>>{};
    final result = <FlyZone>[];
    for (final zone in zones) {
      if (zone.id.startsWith(_prefix) && zone.boundary != null) {
        surfaces.putIfAbsent(surfaceIdOf(zone.id), () => []).add(zone);
      } else {
        result.add(zone);
      }
    }
    for (final MapEntry(key: id, value: cells) in surfaces.entries) {
      result.add(_surface(id, cells));
    }
    return result;
  }

  static FlyZone _surface(String id, List<FlyZone> cells) {
    final rings = _outerRings([
      for (final cell in cells)
        for (final part in cell.boundary!) ...[part.outer, ...part.holes],
    ]);
    final points = rings.expand((ring) => ring);
    final latitudes = points.map((point) => point.latitude);
    final longitudes = points.map((point) => point.longitude);
    final center = LatLng(
      (latitudes.reduce(math.min) + latitudes.reduce(math.max)) / 2,
      (longitudes.reduce(math.min) + longitudes.reduce(math.max)) / 2,
    );
    const distance = Distance(roundResult: false);
    return FlyZone(
      id: id,
      name: cells.first.name,
      category: cells.first.category,
      center: center,
      radiusMeters:
          points.map((point) => distance(center, point)).reduce(math.max),
      permissionsThatAllowFlight: cells.first.permissionsThatAllowFlight,
      details: cells.first.details,
      boundary: [for (final ring in rings) ZonePolygon(outer: ring)],
      lowerLimitMetersAgl:
          cells.map((cell) => cell.lowerLimitMetersAgl ?? 0).reduce(math.min),
    );
  }

  /// Neighbouring cells share their edges, so an edge that appears twice is
  /// inside the surface. The rest are its outline.
  static List<List<LatLng>> _outerRings(List<List<LatLng>> rings) {
    final neighbours = <LatLng, Set<LatLng>>{};
    void toggle(LatLng from, LatLng to) {
      final others = neighbours.putIfAbsent(from, () => {});
      if (!others.remove(to)) others.add(to);
    }

    for (final ring in rings) {
      for (var i = 0; i < ring.length; i++) {
        final from = ring[i];
        final to = ring[(i + 1) % ring.length];
        if (from == to) continue;
        toggle(from, to);
        toggle(to, from);
      }
    }

    final result = <List<LatLng>>[];
    for (final start in neighbours.keys) {
      while (neighbours[start]!.isNotEmpty) {
        final ring = <LatLng>[];
        var at = start;
        do {
          ring.add(at);
          final next = neighbours[at]!.first;
          neighbours[at]!.remove(next);
          neighbours[next]!.remove(at);
          at = next;
        } while (at != start);
        result.add(ring);
      }
    }
    return result;
  }
}
