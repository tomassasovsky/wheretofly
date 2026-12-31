import 'dart:math' as math;

/// A `[longitude, latitude]` position in degrees, the GeoJSON order.
typedef GeoPoint = List<double>;

/// Geometry on the WGS84 ellipsoid, the datum of the AIP and of GPS.
abstract final class Geo {
  static const _a = 6378137.0;
  static const _f = 1 / 298.257223563;
  static const _b = _a * (1 - _f);

  static double _rad(double degrees) => degrees * math.pi / 180;
  static double _deg(double radians) => radians * 180 / math.pi;

  /// Geodesic distance in metres (Vincenty's inverse formula).
  static double distanceMeters(GeoPoint a, GeoPoint b) => _inverse(a, b).meters;

  /// Initial true bearing from [a] to [b], 0 to 360 degrees.
  static double bearing(GeoPoint a, GeoPoint b) => _inverse(a, b).bearing;

  static ({double meters, double bearing}) _inverse(GeoPoint a, GeoPoint b) {
    final l = _rad(b[0] - a[0]);
    final u1 = math.atan((1 - _f) * math.tan(_rad(a[1])));
    final u2 = math.atan((1 - _f) * math.tan(_rad(b[1])));
    final (sinU1, cosU1) = (math.sin(u1), math.cos(u1));
    final (sinU2, cosU2) = (math.sin(u2), math.cos(u2));

    var lambda = l;
    for (var i = 0; i < 100; i++) {
      final (sinL, cosL) = (math.sin(lambda), math.cos(lambda));
      final y = cosU2 * sinL;
      final x = cosU1 * sinU2 - sinU1 * cosU2 * cosL;
      final sinSigma = math.sqrt(y * y + x * x);
      if (sinSigma == 0) return (meters: 0, bearing: 0);
      final cosSigma = sinU1 * sinU2 + cosU1 * cosU2 * cosL;
      final sigma = math.atan2(sinSigma, cosSigma);
      final sinAlpha = cosU1 * cosU2 * sinL / sinSigma;
      final cos2Alpha = 1 - sinAlpha * sinAlpha;
      final cos2Sm =
          cos2Alpha == 0 ? 0.0 : cosSigma - 2 * sinU1 * sinU2 / cos2Alpha;
      final c = _f / 16 * cos2Alpha * (4 + _f * (4 - 3 * cos2Alpha));
      final next = l +
          (1 - c) *
              _f *
              sinAlpha *
              (sigma +
                  c *
                      sinSigma *
                      (cos2Sm + c * cosSigma * (2 * cos2Sm * cos2Sm - 1)));
      final converged = (next - lambda).abs() < 1e-12;
      lambda = next;
      if (!converged) continue;

      final (bigA, deltaSigma) =
          _seriesTerms(cos2Alpha, sinSigma, cosSigma, cos2Sm);
      return (
        meters: _b * bigA * (sigma - deltaSigma),
        bearing: _deg(math.atan2(y, x)) % 360,
      );
    }
    throw StateError('No geodesic between $a and $b');
  }

  static (double, double) _seriesTerms(
    double cos2Alpha,
    double sinSigma,
    double cosSigma,
    double cos2Sm,
  ) {
    final uSq = cos2Alpha * (_a * _a - _b * _b) / (_b * _b);
    final bigA =
        1 + uSq / 16384 * (4096 + uSq * (-768 + uSq * (320 - 175 * uSq)));
    final bigB = uSq / 1024 * (256 + uSq * (-128 + uSq * (74 - 47 * uSq)));
    final deltaSigma = bigB *
        sinSigma *
        (cos2Sm +
            bigB /
                4 *
                (cosSigma * (2 * cos2Sm * cos2Sm - 1) -
                    bigB /
                        6 *
                        cos2Sm *
                        (4 * sinSigma * sinSigma - 3) *
                        (4 * cos2Sm * cos2Sm - 3)));
    return (bigA, deltaSigma);
  }

  /// The point [meters] away from [from] at true [bearing] (Vincenty's direct
  /// formula).
  static GeoPoint destination(GeoPoint from, double bearing, double meters) {
    final (sinA1, cosA1) = (math.sin(_rad(bearing)), math.cos(_rad(bearing)));
    final tanU1 = (1 - _f) * math.tan(_rad(from[1]));
    final cosU1 = 1 / math.sqrt(1 + tanU1 * tanU1);
    final sinU1 = tanU1 * cosU1;
    final sigma1 = math.atan2(tanU1, cosA1);
    final sinAlpha = cosU1 * sinA1;
    final cos2Alpha = 1 - sinAlpha * sinAlpha;

    var sigma = meters / _b;
    for (var i = 0; i < 100; i++) {
      final cos2Sm = math.cos(2 * sigma1 + sigma);
      final (bigA, deltaSigma) =
          _seriesTerms(cos2Alpha, math.sin(sigma), math.cos(sigma), cos2Sm);
      final next = meters / (_b * bigA) + deltaSigma;
      final converged = (next - sigma).abs() < 1e-12;
      sigma = next;
      if (converged) break;
    }

    final (sinS, cosS) = (math.sin(sigma), math.cos(sigma));
    final cos2Sm = math.cos(2 * sigma1 + sigma);
    final x = sinU1 * sinS - cosU1 * cosS * cosA1;
    final lat = math.atan2(
      sinU1 * cosS + cosU1 * sinS * cosA1,
      (1 - _f) * math.sqrt(sinAlpha * sinAlpha + x * x),
    );
    final lambda =
        math.atan2(sinS * sinA1, cosU1 * cosS - sinU1 * sinS * cosA1);
    final c = _f / 16 * cos2Alpha * (4 + _f * (4 - 3 * cos2Alpha));
    final l = lambda -
        (1 - c) *
            _f *
            sinAlpha *
            (sigma +
                c * sinS * (cos2Sm + c * cosS * (2 * cos2Sm * cos2Sm - 1)));
    return [from[0] + _deg(l), _deg(lat)];
  }

  /// Metres per degree of longitude and of latitude at [latitude].
  static (double, double) metersPerDegree(double latitude) {
    const e2 = _f * (2 - _f);
    final sinLat = math.sin(_rad(latitude));
    final w = math.sqrt(1 - e2 * sinLat * sinLat);
    return (
      _rad(1) * _a / w * math.cos(_rad(latitude)),
      _rad(1) * _a * (1 - e2) / (w * w * w),
    );
  }

  /// The outline of every place within [meters] of any of [centers], which must
  /// lie within [meters] of their mean. Off by less than two metres at 5 km.
  static List<GeoPoint> unionOfCircles(List<GeoPoint> centers, double meters) {
    const steps = 180;
    final middle = [
      for (final i in [0, 1])
        centers.map((c) => c[i]).reduce((a, b) => a + b) / centers.length,
    ];
    final (lonScale, latScale) = metersPerDegree(middle[1]);
    final offsets = [
      for (final c in centers)
        ((c[0] - middle[0]) * lonScale, (c[1] - middle[1]) * latScale),
    ];
    // Half-way between a chord drawn inside the circle and one outside it.
    final radius = meters * (1 + (1 - math.cos(math.pi / steps)) / 2);
    return [
      for (var i = 0; i < steps; i++)
        () {
          final angle = 2 * math.pi * i / steps;
          final (dx, dy) = (math.sin(angle), math.cos(angle));
          final reach = offsets.map((o) {
            final along = o.$1 * dx + o.$2 * dy;
            final across = o.$1 * dy - o.$2 * dx;
            return along + math.sqrt(radius * radius - across * across);
          }).reduce(math.max);
          return round(
            destination(middle, 360 * i / steps, reach),
          );
        }(),
    ];
  }

  /// Distance in metres from [point] to the segment [start]-[end]. For
  /// segments of a few kilometres.
  static double distanceToSegmentMeters(
    GeoPoint point,
    GeoPoint start,
    GeoPoint end,
  ) {
    final (lonScale, latScale) = metersPerDegree(point[1]);
    final ax = (start[0] - point[0]) * lonScale;
    final ay = (start[1] - point[1]) * latScale;
    final dx = (end[0] - start[0]) * lonScale;
    final dy = (end[1] - start[1]) * latScale;
    final lengthSquared = dx * dx + dy * dy;
    final t = lengthSquared == 0
        ? 0.0
        : (-(ax * dx + ay * dy) / lengthSquared).clamp(0.0, 1.0);
    final x = ax + t * dx;
    final y = ay + t * dy;
    return math.sqrt(x * x + y * y);
  }

  /// A circle that covers every point: the middle of the bounding box, and a
  /// radius rounded up to the next 100 m.
  static ({GeoPoint center, double radiusMeters}) boundingCircle(
    Iterable<GeoPoint> points,
  ) {
    final lons = points.map((p) => p[0]);
    final lats = points.map((p) => p[1]);
    final center = round([
      (lons.reduce(math.min) + lons.reduce(math.max)) / 2,
      (lats.reduce(math.min) + lats.reduce(math.max)) / 2,
    ]);
    final radius =
        points.map((p) => distanceMeters(center, p)).reduce(math.max);
    return (center: center, radiusMeters: (radius / 100).ceil() * 100);
  }

  /// Rounds to five decimals, about one metre.
  static GeoPoint round(GeoPoint point) =>
      [for (final v in point) (v * 1e5).roundToDouble() / 1e5];
}
