import 'dart:async';
import 'dart:math' as math;
import 'dart:math' show Point;

import 'package:flutter/widgets.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:where_to_fly/theme/app_tokens.dart';

/// Imperative handle for the [FlutterMap] layer (camera moves and bounds).
class MapCameraController {
  MapController? _map;
  TickerProvider? _vsync;
  EdgeInsets _padding = EdgeInsets.zero;
  static const _buttonsWidth = AppSize.mapControl + AppSpacing.xs;
  AnimationController? _cameraAnimation;

  static const _moveDuration = Duration(milliseconds: 450);
  static const _zoomDuration = Duration(milliseconds: 200);

  void registerNativeController(
    MapController map, {
    required TickerProvider vsync,
  }) {
    _map = map;
    _vsync = vsync;
  }

  void clearNativeController() {
    _stopCameraAnimation();
    _map = null;
    _vsync = null;
  }

  /// Part of the map covered by controls. Camera moves centre their target in
  /// what is left.
  // ignore: use_setters_to_change_properties — called from layout callbacks
  void setPadding(EdgeInsets padding) => _padding = padding;

  /// Jumps instead of moving, for reduced motion.
  bool reduceMotion = false;

  void disposeNative() {
    clearNativeController();
  }

  Future<void> moveTo(LatLng target, {required double zoom}) async {
    final map = _map;
    if (map == null) return;
    final endCenter = _mapCenterForVisiblePoint(map.camera, target, zoom);
    await _animateCamera(
      target: target,
      endCenter: endCenter,
      endZoom: zoom,
      duration: _moveDuration,
    );
  }

  /// Moves the map if [point] is under a control or off screen.
  Future<void> ensureVisible(LatLng point) async {
    final map = _map;
    if (map == null) return;
    final camera = map.camera;
    final size = camera.nonRotatedSize;
    if (size.x <= 0) return;
    // The pin stands above its point.
    final visible = Rect.fromLTRB(
      _padding.left + 24,
      _padding.top + 64,
      size.x - _padding.right - 24,
      size.y - _padding.bottom - 24,
    );
    final position = camera.latLngToScreenPoint(point);
    if (visible.isEmpty || visible.contains(Offset(position.x, position.y))) {
      return;
    }
    await moveTo(point, zoom: camera.zoom);
  }

  /// Shows a circle of [radiusMeters] around [center] as large as fits between
  /// the map buttons and the same space on the other side.
  Future<void> showArea(LatLng center, double radiusMeters) async {
    final map = _map;
    if (map == null) return;
    final size = map.camera.nonRotatedSize;
    final room = math.min(
      size.x - _padding.horizontal - _buttonsWidth * 2,
      size.y - _padding.vertical,
    );
    if (room <= 0 || radiusMeters <= 0) return;
    final metersPerPixel = radiusMeters * 2.1 / room;
    final atZoomZero =
        156543.03392804097 * math.cos(center.latitude * math.pi / 180);
    final zoom = math.log(atZoomZero / metersPerPixel) / math.ln2;
    await moveTo(center, zoom: zoom.clamp(5, 15.5));
  }

  Future<void> zoomBy(double delta) async {
    final map = _map;
    if (map == null) return;
    try {
      final camera = map.camera;
      await _animateCamera(
        target: camera.center,
        endCenter: camera.center,
        endZoom: camera.zoom + delta,
        duration: _zoomDuration,
      );
    } on Exception {
      // Map widget was disposed during navigation.
    }
  }

  /// Geographic center so [point] sits in the padded viewport at [zoom].
  ///
  /// Matches [MapControllerImpl.moveRaw] padding math, but applied once at a
  /// fixed zoom so animated zoom does not drift.
  LatLng _mapCenterForVisiblePoint(
    MapCamera camera,
    LatLng point,
    double zoom,
  ) {
    final offset = _paddingOffset();
    if (offset == Offset.zero) return point;

    final projected = camera.project(point, zoom);
    return camera.unproject(
      camera.rotatePoint(
        projected,
        projected - Point(offset.dx, offset.dy),
      ),
      zoom,
    );
  }

  /// Moves the map so that [target] goes in a straight line across the screen.
  /// Moving the coordinates and the zoom apart would lose it on the way.
  Future<void> _animateCamera({
    required LatLng target,
    required LatLng endCenter,
    required double endZoom,
    required Duration duration,
  }) async {
    final map = _map;
    final vsync = _vsync;
    if (map == null) return;

    final camera = map.camera;
    final beginCenter = camera.center;
    final beginZoom = camera.zoom;

    if (beginCenter == endCenter && beginZoom == endZoom) return;

    if (vsync == null || reduceMotion) {
      map.move(endCenter, endZoom);
      return;
    }

    _stopCameraAnimation();

    final controller = AnimationController(duration: duration, vsync: vsync);
    _cameraAnimation = controller;
    final animation = CurvedAnimation(
      parent: controller,
      curve: Curves.easeInOut,
    );

    // Pixels from the centre of the map to the target.
    final beginOffset = camera.project(target, beginZoom) -
        camera.project(beginCenter, beginZoom);
    final endOffset =
        camera.project(target, endZoom) - camera.project(endCenter, endZoom);
    final zoomTween = Tween<double>(begin: beginZoom, end: endZoom);

    final completer = Completer<void>();

    void tick() {
      // Never pass [move] offset while zoom changes — pixel offsets drift.
      final zoom = zoomTween.evaluate(animation);
      final offset = beginOffset + (endOffset - beginOffset) * animation.value;
      map.move(
        camera.unproject(camera.project(target, zoom) - offset, zoom),
        zoom,
      );
    }

    controller
      ..addListener(tick)
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed ||
            status == AnimationStatus.dismissed) {
          controller
            ..removeListener(tick)
            ..dispose();
          if (_cameraAnimation == controller) {
            _cameraAnimation = null;
          }
          if (!completer.isCompleted) completer.complete();
        }
      });

    unawaited(controller.forward());
    return completer.future;
  }

  void _stopCameraAnimation() {
    final controller = _cameraAnimation;
    if (controller == null) return;
    controller
      ..stop()
      ..dispose();
    _cameraAnimation = null;
  }

  Offset _paddingOffset() {
    if (_padding == EdgeInsets.zero) return Offset.zero;
    return Offset(
      (_padding.left - _padding.right) / 2,
      (_padding.top - _padding.bottom) / 2,
    );
  }
}
