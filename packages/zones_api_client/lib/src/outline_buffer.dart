import 'dart:math' as math;

import 'package:zones_api_client/src/geo.dart';
import 'package:zones_api_client/src/models/zone_data.dart';

/// Draws outlines at a fixed distance from a site.
abstract final class OutlineBuffer {
  static const _toleranceMeters = 2.0;

  /// The outline of every place inside [rings] or within [meters] of them. A
  /// ring with a single point stands for a site whose outline is not known.
  ///
  /// It measures the distance to the site on a grid of [stepMeters] and draws
  /// the contour at [meters]; with the default the result is within about three
  /// metres of that distance.
  static ZoneBoundary around(
    List<List<GeoPoint>> rings,
    double meters, {
    double stepMeters = 50,
  }) {
    final points = rings.expand((ring) => ring);
    final lats = points.map((p) => p[1]);
    final lons = points.map((p) => p[0]);
    final (lonScale, latScale) = Geo.metersPerDegree(
      (lats.reduce(math.min) + lats.reduce(math.max)) / 2,
    );
    final margin = meters * 1.02 + 2 * stepMeters;
    final west = lons.reduce(math.min) - margin / lonScale;
    final south = lats.reduce(math.min) - margin / latScale;
    final east = lons.reduce(math.max) + margin / lonScale;
    final north = lats.reduce(math.max) + margin / latScale;
    final columns = ((east - west) * lonScale / stepMeters).ceil() + 1;
    final rows = ((north - south) * latScale / stepMeters).ceil() + 1;
    GeoPoint at(double column, double row) => [
          west + column * stepMeters / lonScale,
          south + row * stepMeters / latScale,
        ];

    // Distance beyond [meters]: negative inside the result.
    final values = [
      for (var row = 0; row < rows; row++)
        [
          for (var column = 0; column < columns; column++)
            _distance(at(column.toDouble(), row.toDouble()), rings) - meters,
        ],
    ];

    // Marching squares. Each crossing is on a grid edge, named by its lower
    // left node and direction; the inside is kept on the left.
    final next = <(int, int, bool), (int, int, bool)>{};
    for (var y = 0; y < rows - 1; y++) {
      for (var x = 0; x < columns - 1; x++) {
        final corners = [
          values[y][x] < 0,
          values[y][x + 1] < 0,
          values[y + 1][x + 1] < 0,
          values[y + 1][x] < 0,
        ];
        final edges = [
          (x, y, true),
          (x + 1, y, false),
          (x, y + 1, true),
          (x, y, false),
        ];
        final starts = <int>[];
        final ends = <int>[];
        for (var i = 0; i < 4; i++) {
          final (from, to) = (corners[i], corners[(i + 1) % 4]);
          if (from && !to) starts.add(i);
          if (!from && to) ends.add(i);
        }
        for (final start in starts) {
          // With two crossings of each kind, join the nearest ones.
          final end = ends.reduce(
            (a, b) => (a - start) % 4 < (b - start) % 4 ? a : b,
          );
          next[edges[start]] = edges[end];
        }
      }
    }

    GeoPoint crossing((int, int, bool) edge) {
      final (x, y, horizontal) = edge;
      final a = values[y][x];
      final b = horizontal ? values[y][x + 1] : values[y + 1][x];
      final t = a / (a - b);
      return horizontal ? at(x + t, y.toDouble()) : at(x.toDouble(), y + t);
    }

    final outers = <List<GeoPoint>>[];
    final holes = <List<GeoPoint>>[];
    while (next.isNotEmpty) {
      final ring = <GeoPoint>[];
      var edge = next.keys.first;
      while (next.containsKey(edge)) {
        ring.add(crossing(edge));
        edge = next.remove(edge)!;
      }
      if (ring.length < 4) continue;
      final simplified = [
        for (final point in simplify([...ring, ring.first], _toleranceMeters))
          Geo.round(point),
      ];
      (_signedArea(ring) > 0 ? outers : holes).add(simplified);
    }
    return [
      for (final outer in outers)
        [
          outer,
          for (final hole in holes)
            if (contains(outer, hole.first)) hole,
        ],
    ];
  }

  /// The outline of every place within [meters] of the open line [line].
  static ZoneBoundary alongLine(List<GeoPoint> line, double meters) => around(
        // There and back: a ring with nothing inside.
        [
          [...line, ...line.reversed.skip(1)],
        ],
        meters,
        stepMeters: math.min(50, meters / 6),
      );

  /// Strips that cover every place within [meters] of the open line [line],
  /// with square ends. Much lighter than [alongLine] for long lines.
  ///
  /// One strip is enough for most lines. Where it would fold over itself, at a
  /// sharp corner or a loop, the line is divided.
  static ZoneBoundary strips(List<GeoPoint> line, double meters) {
    final strip = _strip(line, meters);
    if (line.length == 2 || _covers(strip, line, meters)) {
      return [
        [strip],
      ];
    }
    final middle = line.length ~/ 2;
    return [
      ...strips(line.sublist(0, middle + 1), meters),
      ...strips(line.sublist(middle), meters),
    ];
  }

  static bool _covers(
    List<GeoPoint> strip,
    List<GeoPoint> line,
    double meters,
  ) {
    for (var i = 0; i + 1 < line.length; i++) {
      final (x, y, length) = _direction(line[i], line[i + 1]);
      final (lonScale, latScale) = Geo.metersPerDegree(line[i][1]);
      for (final along in [0.02, 0.25, 0.5, 0.75, 0.98]) {
        for (final side in [-0.9 * meters, 0.0, 0.9 * meters]) {
          final point = [
            line[i][0] + (x * length * along - y * side) / lonScale,
            line[i][1] + (y * length * along + x * side) / latScale,
          ];
          if (!contains(strip, point)) return false;
        }
      }
    }
    return true;
  }

  static List<GeoPoint> _strip(List<GeoPoint> line, double meters) {
    final left = <GeoPoint>[];
    final right = <GeoPoint>[];
    for (var i = 0; i < line.length; i++) {
      final (ax, ay, _) =
          _direction(line[math.max(0, i - 1)], line[math.max(1, i)]);
      final last = line.length - 1;
      final (bx, by, _) =
          _direction(line[math.min(i, last - 1)], line[math.min(i + 1, last)]);
      // The corner is on the bisector, farther out the sharper the turn. Very
      // sharp corners are cut at twice the width.
      final reach = meters / (1 + math.max(-0.5, ax * bx + ay * by));
      // The ends go [meters] past the line.
      final past = i == 0
          ? -meters
          : i == last
              ? meters
              : 0;
      final (lonScale, latScale) = Geo.metersPerDegree(line[i][1]);
      GeoPoint corner(int side) => Geo.round([
            line[i][0] + (ax * past - side * (ay + by) * reach) / lonScale,
            line[i][1] + (ay * past + side * (ax + bx) * reach) / latScale,
          ]);
      left.add(corner(1));
      right.add(corner(-1));
    }
    return [...left, ...right.reversed];
  }

  /// Unit vector (east, north) and length in metres from [a] to [b].
  static (double, double, double) _direction(GeoPoint a, GeoPoint b) {
    final (lonScale, latScale) = Geo.metersPerDegree(a[1]);
    final x = (b[0] - a[0]) * lonScale;
    final y = (b[1] - a[1]) * latScale;
    final length = math.sqrt(x * x + y * y);
    return length == 0 ? (1, 0, 0) : (x / length, y / length, length);
  }

  /// Whether [point] is inside [ring].
  static bool contains(List<GeoPoint> ring, GeoPoint point) {
    var inside = false;
    for (var i = 0, j = ring.length - 1; i < ring.length; j = i++) {
      final [xi, yi] = ring[i];
      final [xj, yj] = ring[j];
      if ((yi > point[1]) != (yj > point[1]) &&
          point[0] < (xj - xi) * (point[1] - yi) / (yj - yi) + xi) {
        inside = !inside;
      }
    }
    return inside;
  }

  /// Distance in metres from [point] to a site, 0 inside it.
  static double distanceMeters(GeoPoint point, List<List<GeoPoint>> rings) =>
      _distance(point, rings);

  /// Removes the points of [line] that are within [tolerance] metres of the
  /// line that is left (Douglas-Peucker).
  static List<GeoPoint> simplify(List<GeoPoint> line, double tolerance) {
    if (line.length < 3) return line;
    final keep = List.filled(line.length, false);
    keep[0] = keep[line.length - 1] = true;
    final pending = [(0, line.length - 1)];
    while (pending.isNotEmpty) {
      final (first, last) = pending.removeLast();
      var worst = tolerance;
      var index = -1;
      for (var i = first + 1; i < last; i++) {
        final d = Geo.distanceToSegmentMeters(line[i], line[first], line[last]);
        if (d > worst) {
          worst = d;
          index = i;
        }
      }
      if (index < 0) continue;
      keep[index] = true;
      pending
        ..add((first, index))
        ..add((index, last));
    }
    return [
      for (final (i, point) in line.indexed)
        if (keep[i]) point,
    ];
  }

  static double _distance(GeoPoint point, List<List<GeoPoint>> rings) {
    var nearest = double.infinity;
    for (final ring in rings) {
      if (ring.length == 1) {
        nearest = math.min(nearest, Geo.distanceMeters(point, ring.first));
        continue;
      }
      if (contains(ring, point)) return 0;
      for (var i = 0, j = ring.length - 1; i < ring.length; j = i++) {
        nearest = math.min(
          nearest,
          Geo.distanceToSegmentMeters(point, ring[j], ring[i]),
        );
      }
    }
    return nearest;
  }

  static double _signedArea(List<GeoPoint> ring) {
    var area = 0.0;
    for (var i = 0, j = ring.length - 1; i < ring.length; j = i++) {
      area += ring[j][0] * ring[i][1] - ring[i][0] * ring[j][1];
    }
    return area;
  }
}
