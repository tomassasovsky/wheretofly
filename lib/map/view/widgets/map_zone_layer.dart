import 'dart:math' as math;

import 'package:flight_rules_repository/flight_rules_repository.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart' hide Path;
import 'package:where_to_fly/map/map_zone_circle_style.dart';
import 'package:where_to_fly/ui/ui.dart';

/// Draws the zones: published outlines, true-size circles, and a badge with
/// the icon of the category where there is room for one.
class MapZoneLayer extends StatefulWidget {
  const MapZoneLayer({required this.styles, super.key});

  final List<MapZoneCircleStyle> styles;

  @override
  State<MapZoneLayer> createState() => _MapZoneLayerState();
}

class _MapZoneLayerState extends State<MapZoneLayer> {
  final _outlines = _OutlineCache();
  final _icons = _IconCache();

  @override
  void dispose() {
    _icons.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final camera = MapCamera.of(context);
    return MobileLayerTransformer(
      child: IgnorePointer(
        child: CustomPaint(
          size: Size(camera.size.x, camera.size.y),
          painter: _ZonePainter(
            styles: widget.styles,
            camera: camera,
            outlines: _outlines,
            icons: _icons,
            isDark: context.palette.isDark,
          ),
        ),
      ),
    );
  }
}

class _ZonePainter extends CustomPainter {
  _ZonePainter({
    required this.styles,
    required this.camera,
    required this.outlines,
    required this.icons,
    required this.isDark,
  });

  final List<MapZoneCircleStyle> styles;
  final MapCamera camera;
  final _OutlineCache outlines;
  final _IconCache icons;
  final bool isDark;

  static const _badgeRadius = 9.0;
  static const _badgeSpacing = 27.0;

  /// Below this radius on screen a circle cannot be made out.
  static const _dotRadius = 3.0;

  @override
  void paint(Canvas canvas, Size size) {
    final shapes = [
      for (final style in styles) _shapeOf(style),
    ]..sort((a, b) => _order(a.style).compareTo(_order(b.style)));

    // Each fill replaces the ones below it, so that overlapping zones do not
    // add up to a colour that means nothing.
    final fill = Paint()..blendMode = BlendMode.src;
    canvas.saveLayer(Offset.zero & size, Paint());
    for (final shape in shapes) {
      if (shape.isDot || shape.style.fillColor.a == 0) continue;
      _draw(canvas, shape, fill..color = shape.style.fillColor);
    }
    canvas.restore();

    final stroke = Paint()..style = PaintingStyle.stroke;
    for (final shape in shapes) {
      if (shape.isDot) {
        _drawDot(canvas, shape);
        continue;
      }
      _draw(
        canvas,
        shape,
        stroke
          ..color = shape.style.strokeColor
          ..strokeWidth = shape.style.strokeWidth,
        outline: true,
      );
    }
    _drawBadges(canvas, size, shapes.reversed);
  }

  /// Painted later means on top. The strong zone always wins.
  static int _order(MapZoneCircleStyle style) {
    if (style.emphasis == ZoneEmphasis.strong) return 100;
    return switch (style.zone.category) {
      ZoneCategory.prohibited => 50,
      ZoneCategory.controlledAirspace => 40,
      ZoneCategory.restricted => 30,
      ZoneCategory.nationalPark => 20,
      ZoneCategory.sensitiveInfrastructure => 10,
      ZoneCategory.open => 0,
    };
  }

  _Shape _shapeOf(MapZoneCircleStyle style) {
    final latitude = style.center.latitude * math.pi / 180;
    final metersPerPixel =
        156543.03392804097 * math.cos(latitude) / math.pow(2, camera.zoom);
    return _Shape(
      style: style,
      center: camera.getOffsetFromOrigin(style.center),
      radius: style.radiusMeters / metersPerPixel,
    );
  }

  void _draw(
    Canvas canvas,
    _Shape shape,
    Paint paint, {
    bool outline = false,
  }) {
    final style = shape.style;
    if (style.boundary == null && !(outline && style.startsAboveGround)) {
      canvas.drawCircle(shape.center, shape.radius, paint);
      return;
    }
    final cached = outlines.pathFor(style, camera);
    final scale = math.pow(2, camera.zoom - cached.zoom).toDouble();
    final width = paint.strokeWidth;
    canvas
      ..save()
      ..translate(shape.center.dx, shape.center.dy)
      ..scale(scale)
      ..drawPath(
        outline ? cached.outline : cached.path,
        paint..strokeWidth = width / scale,
      )
      ..restore();
    paint.strokeWidth = width;
  }

  /// Aerodromes stay visible as dots when the whole country is on screen.
  void _drawDot(Canvas canvas, _Shape shape) {
    if (!shape.style.id.startsWith('madhel_') &&
        shape.style.emphasis != ZoneEmphasis.strong) {
      return;
    }
    canvas.drawCircle(
      shape.center,
      1.75,
      Paint()..color = shape.style.strokeColor,
    );
  }

  void _drawBadges(Canvas canvas, Size size, Iterable<_Shape> shapes) {
    final placed = <Offset>[];
    final visible = (Offset.zero & size).inflate(_badgeRadius);
    for (final shape in shapes) {
      final style = shape.style;
      // The answer already marks the strong zone with the pin.
      if (style.emphasis == ZoneEmphasis.strong) continue;
      final room = style.zone.category == ZoneCategory.prohibited ? 7 : 22;
      if (shape.radius < room || !visible.contains(shape.center)) continue;
      final free = placed.every(
        (other) => (other - shape.center).distance > _badgeSpacing,
      );
      if (!free) continue;
      placed.add(shape.center);
      final opacity = style.emphasis == ZoneEmphasis.faint ? 0.55 : 1.0;
      canvas
        ..drawCircle(
          shape.center,
          _badgeRadius + 1.5,
          Paint()
            ..color =
                (isDark ? const Color(0xFF15181D) : const Color(0xFFFFFFFF))
                    .withValues(alpha: opacity),
        )
        ..drawCircle(
          shape.center,
          _badgeRadius,
          Paint()..color = style.color.withValues(alpha: opacity),
        );
      icons.paint(
        canvas,
        AppTheme.zoneIcon(style.zone.category),
        shape.center,
        isDark ? const Color(0xFF0E1116) : const Color(0xFFFFFFFF),
      );
    }
  }

  @override
  bool shouldRepaint(_ZonePainter oldDelegate) =>
      oldDelegate.styles != styles ||
      oldDelegate.camera != camera ||
      oldDelegate.isDark != isDark;
}

class _Shape {
  const _Shape({
    required this.style,
    required this.center,
    required this.radius,
  });

  final MapZoneCircleStyle style;
  final Offset center;

  /// Radius on screen, in logical pixels.
  final double radius;

  bool get isDot => style.boundary == null && radius < _ZonePainter._dotRadius;
}

class _CachedOutline {
  const _CachedOutline(this.path, this.outline, this.zoom);

  /// Shape relative to the centre of the zone, for fills.
  final Path path;

  /// The same shape for strokes, dashed when the zone starts above ground.
  final Path outline;

  /// Zoom level the paths were made for.
  final double zoom;
}

/// Projecting an outline is slow, so it is done once per whole zoom level and
/// scaled in between.
class _OutlineCache {
  final _paths = <String, _CachedOutline>{};
  double? _zoom;

  _CachedOutline pathFor(MapZoneCircleStyle style, MapCamera camera) {
    final zoom = camera.zoom.roundToDouble();
    if (zoom != _zoom) {
      _paths.clear();
      _zoom = zoom;
    }
    return _paths.putIfAbsent(style.id, () {
      final path = _build(style, camera, zoom);
      return _CachedOutline(
        path,
        style.startsAboveGround ? _dashed(path) : path,
        zoom,
      );
    });
  }

  static Path _build(MapZoneCircleStyle style, MapCamera camera, double zoom) {
    final center = camera.project(style.center, zoom);
    final path = Path()..fillType = PathFillType.evenOdd;
    final boundary = style.boundary;
    if (boundary == null) {
      final latitude = style.center.latitude * math.pi / 180;
      final metersPerPixel =
          156543.03392804097 * math.cos(latitude) / math.pow(2, zoom);
      return path
        ..addOval(
          Rect.fromCircle(
            center: Offset.zero,
            radius: style.radiusMeters / metersPerPixel,
          ),
        );
    }
    Offset local(LatLng point) {
      final projected = camera.project(point, zoom) - center;
      return Offset(projected.x, projected.y);
    }

    for (final part in boundary) {
      path.addPolygon(part.outer.map(local).toList(), true);
      for (final hole in part.holes) {
        path.addPolygon(hole.map(local).toList(), true);
      }
    }
    return path;
  }

  static const _dash = 7.0;
  static const _gap = 5.0;

  /// Longest outline that is dashed. Beyond it the dashes would be thousands,
  /// most of them off screen.
  static const _longestDashed = 24000.0;

  static Path _dashed(Path source) {
    final metrics = source.computeMetrics().toList();
    final length = metrics.fold<double>(0, (sum, m) => sum + m.length);
    if (length > _longestDashed) return source;
    final result = Path();
    for (final metric in metrics) {
      for (var at = 0.0; at < metric.length; at += _dash + _gap) {
        result.addPath(metric.extractPath(at, at + _dash), Offset.zero);
      }
    }
    return result;
  }
}

class _IconCache {
  final _painters = <(IconData, Color), TextPainter>{};

  void paint(Canvas canvas, IconData icon, Offset center, Color color) {
    final painter = _painters.putIfAbsent((icon, color), () {
      return TextPainter(
        textDirection: TextDirection.ltr,
        text: TextSpan(
          text: String.fromCharCode(icon.codePoint),
          style: TextStyle(
            fontFamily: icon.fontFamily,
            package: icon.fontPackage,
            fontSize: 11,
            height: 1,
            color: color,
          ),
        ),
      )..layout();
    });
    painter.paint(
      canvas,
      center - Offset(painter.width / 2, painter.height / 2),
    );
  }

  void dispose() {
    for (final painter in _painters.values) {
      painter.dispose();
    }
    _painters.clear();
  }
}
