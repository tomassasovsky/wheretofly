import 'dart:async';
import 'dart:math' show Point;

import 'package:flutter/widgets.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:where_to_fly/map/cubit/map_cubit.dart';
import 'package:where_to_fly/map/map_camera_controller.dart';
import 'package:where_to_fly/map/map_config.dart';
import 'package:where_to_fly/map/map_initializer.dart';
import 'package:where_to_fly/map/map_theme.dart';
import 'package:where_to_fly/map/map_visible_bounds.dart';
import 'package:where_to_fly/map/map_zone_overlay_builder.dart';
import 'package:where_to_fly/map/map_zoom_limits.dart';
import 'package:where_to_fly/map/view/widgets/map_pin.dart';
import 'package:where_to_fly/map/view/widgets/map_zone_layer.dart';
import 'package:where_to_fly/map/wind/open_meteo_wind_tile_provider.dart';
import 'package:where_to_fly/map/wind_map_config.dart';

/// Full-screen [FlutterMap] with zone overlays and camera tracking.
class FlutterMapLayer extends StatefulWidget {
  const FlutterMapLayer({
    required this.controller,
    required this.brightness,
    required this.state,
    required this.onTap,
    required this.padding,
    this.onBasemapAvailable,
    this.basemapReset,
    this.showWindLayer = false,
    super.key,
  });

  /// When true, skips network [TileLayer] loads (widget tests).
  @visibleForTesting
  static bool debugSkipNetworkTiles = false;

  final MapCameraController controller;
  final Brightness brightness;
  final MapState state;
  final ValueChanged<LatLng> onTap;
  final EdgeInsets padding;

  /// Called with false when the basemap tiles stop loading, and with true when
  /// one loads again.
  final ValueChanged<bool>? onBasemapAvailable;

  /// Loads the basemap tiles again on each event.
  final Stream<void>? basemapReset;

  /// When true, draws Open-Meteo gust tiles on the map.
  final bool showWindLayer;

  @override
  State<FlutterMapLayer> createState() => _FlutterMapLayerState();
}

/// Nearest-neighbor scaling keeps gust colors stable when tiles are upscaled.
Widget _windTileBuilder(
  BuildContext context,
  Widget tileWidget,
  TileImage tileImage,
) {
  if (tileImage.loadError && tileImage.errorImage != null) {
    return tileWidget;
  }
  final image = tileImage.imageInfo?.image;
  if (image == null) return tileWidget;

  final layerOpacity = tileImage.opacity;
  return RawImage(
    image: image,
    fit: BoxFit.fill,
    filterQuality: FilterQuality.none,
    opacity: layerOpacity == 1 ? null : AlwaysStoppedAnimation(layerOpacity),
  );
}

class _FlutterMapLayerState extends State<FlutterMapLayer>
    with TickerProviderStateMixin {
  final _mapController = MapController();
  var _zoom = MapZoomLimits.fallbackMinZoom;
  var _minZoom = MapZoomLimits.fallbackMinZoom;
  MapVisibleBounds? _visibleBounds;
  var _tileUrlTemplate = '';
  var _initialTilesPrimed = false;
  var _basemapErrors = 0;
  var _basemapFailed = false;

  /// One missing tile is normal. This many in a row mean no connection.
  static const _basemapErrorLimit = 4;

  /// After the user enables wind once, keep the [TileLayer] mounted and toggle
  /// opacity. Unmounting clears flutter_map tile state and the layer often
  /// stays blank until the camera moves.
  var _windLayerRetained = false;
  StreamSubscription<MapEvent>? _mapEvents;
  final _windLayerReset = StreamController<void>.broadcast();
  late final OpenMeteoWindTileProvider _windTileProvider =
      OpenMeteoWindTileProvider();

  @override
  void initState() {
    super.initState();
    widget.controller.setPadding(widget.padding);
    widget.controller.registerNativeController(
      _mapController,
      vsync: this,
    );
    _tileUrlTemplate = MapConfig.tileUrlTemplateFor(widget.brightness);
    _mapEvents = _mapController.mapEventStream.listen(_onMapEvent);
    _retainWindLayerIfNeeded();
  }

  @override
  void didUpdateWidget(FlutterMapLayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    final template = MapConfig.tileUrlTemplateFor(widget.brightness);
    if (template != _tileUrlTemplate) {
      setState(() => _tileUrlTemplate = template);
    }
    if (widget.showWindLayer && !oldWidget.showWindLayer) {
      _retainWindLayerIfNeeded();
    }
  }

  /// Mounts the gust [TileLayer] on first enable and primes tiles once.
  void _retainWindLayerIfNeeded() {
    if (!widget.showWindLayer || _windLayerRetained) return;
    _windLayerRetained = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _syncCameraState();
          _primeTileLayers();
        }
      });
    });
  }

  @override
  void dispose() {
    unawaited(_mapEvents?.cancel());
    unawaited(_windLayerReset.close());
    widget.controller.disposeNative();
    _mapController.dispose();
    super.dispose();
  }

  double _minZoomForSize(Point<double> mapSize) {
    if (mapSize.x <= 0 || mapSize.y <= 0) return _minZoom;
    return MapZoomLimits.minZoomFittingBoundsHeight(
      mapSize: mapSize,
      bounds: MapInitializer.argentinaBounds,
      padding: widget.padding,
    );
  }

  CameraFit? _initialCameraFitFor(Point<double> mapSize) {
    if (mapSize.x <= 0 || mapSize.y <= 0) return null;
    return CameraFit.insideBounds(
      bounds: MapInitializer.argentinaBounds,
      padding: widget.padding,
      minZoom: _minZoomForSize(mapSize),
    );
  }

  void _onMapEvent(MapEvent event) {
    if (event is! MapEventWithMove) return;
    final camera = event.camera;
    _syncCameraState();
    if (event is MapEventNonRotatedSizeChange) {
      _refitAfterViewportResize(camera.nonRotatedSize);
    }
    if (!_initialTilesPrimed && camera.nonRotatedSize.x > 0) {
      _initialTilesPrimed = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _primeTileLayers();
      });
    }
  }

  /// New or late-mounted [TileLayer]s may load tiles without a [MapEvent], so
  /// nothing repaints until the camera moves. Nudge the camera and pulse reset.
  void _primeTileLayers() {
    final camera = _mapController.camera;
    if (camera.nonRotatedSize.x <= 0) return;

    final center = camera.center;
    final zoom = camera.zoom;
    const epsilon = 1e-7;

    _mapController
      ..move(center, zoom + epsilon, id: 'tile_prime')
      ..move(center, zoom, id: 'tile_prime_restore');

    if (widget.showWindLayer && !_windLayerReset.isClosed) {
      _windLayerReset.add(null);
    }
  }

  void _syncCameraState() {
    final camera = _mapController.camera;
    if (camera.nonRotatedSize.x <= 0) return;
    final bounds = camera.visibleBounds;
    setState(() {
      _zoom = camera.zoom;
      _visibleBounds = MapVisibleBounds(
        southWest: bounds.southWest,
        northEast: bounds.northEast,
      );
    });
  }

  void _refitAfterViewportResize(Point<double> mapSize) {
    if (mapSize.x <= 0 || mapSize.y <= 0) return;

    final computed = _minZoomForSize(mapSize);
    if ((computed - _minZoom).abs() <= 0.001) return;

    setState(() => _minZoom = computed);
    _mapController.fitCamera(
      CameraFit.insideBounds(
        bounds: MapInitializer.argentinaBounds,
        padding: widget.padding,
        minZoom: computed,
      ),
    );
  }

  void _onBasemapTileError() {
    _basemapErrors++;
    if (_basemapFailed || _basemapErrors < _basemapErrorLimit) return;
    _setBasemapFailed(failed: true);
  }

  Widget _basemapTileBuilder(BuildContext _, Widget tile, TileImage image) {
    if (image.imageInfo != null && !image.loadError) {
      _basemapErrors = 0;
      if (_basemapFailed) _setBasemapFailed(failed: false);
    }
    return tile;
  }

  void _setBasemapFailed({required bool failed}) {
    _basemapFailed = failed;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onBasemapAvailable?.call(!failed);
    });
  }

  @override
  Widget build(BuildContext context) {
    final placeholder = MapTheme.placeholderFor(widget.brightness);

    return ColoredBox(
      color: placeholder,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final mapSize = Point(
            constraints.maxWidth,
            constraints.maxHeight,
          );
          final effectiveMinZoom = _minZoomForSize(mapSize);

          return FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              interactionOptions: MapConfig.interactionOptions,
              minZoom: effectiveMinZoom,
              backgroundColor: placeholder.withValues(alpha: 0),
              maxZoom: 18,
              initialCenter: MapInitializer.argentinaCenter,
              initialZoom: effectiveMinZoom,
              initialCameraFit: _initialCameraFitFor(mapSize),
              cameraConstraint: CameraConstraint.containCenter(
                bounds: MapInitializer.argentinaBounds,
              ),
              onTap: (_, point) => widget.onTap(point),
              onPositionChanged: (_, __) => _syncCameraState(),
            ),
            children: [
              if (!FlutterMapLayer.debugSkipNetworkTiles)
                TileLayer(
                  urlTemplate: _tileUrlTemplate,
                  tms: MapConfig.tilesUseTmsRows,
                  userAgentPackageName: MapConfig.tileUserAgentPackageName,
                  evictErrorTileStrategy:
                      EvictErrorTileStrategy.notVisibleRespectMargin,
                  reset: widget.basemapReset,
                  tileBuilder: _basemapTileBuilder,
                  errorTileCallback: (_, __, ___) => _onBasemapTileError(),
                ),
              if (WindMapConfig.enabled && _windLayerRetained)
                _WindGustTileLayer(
                  visible: widget.showWindLayer,
                  tileProvider: _windTileProvider,
                  reset: _windLayerReset.stream,
                ),
              MapZoneLayer(
                styles: MapZoneOverlayBuilder.circles(
                  widget.state,
                  visibleBounds: _visibleBounds,
                  zoom: _zoom,
                  isDark: widget.brightness == Brightness.dark,
                ),
              ),
              if (MapZoneOverlayBuilder.selectedPoint(widget.state)
                  case final point?)
                MarkerLayer(
                  markers: [
                    Marker(
                      point: point,
                      width: MapPin.width,
                      height: MapPin.height,
                      // The dot at the bottom of the pin is the point.
                      alignment: const Alignment(0, -0.85),
                      child: IgnorePointer(
                        child: MapPin(
                          status: widget.state.assessment?.status,
                        ),
                      ),
                    ),
                  ],
                ),
            ],
          );
        },
      ),
    );
  }
}

/// Gust raster overlay; stays in the tree once enabled (opacity toggle only).
class _WindGustTileLayer extends StatelessWidget {
  const _WindGustTileLayer({
    required this.visible,
    required this.tileProvider,
    required this.reset,
  });

  final bool visible;
  final OpenMeteoWindTileProvider tileProvider;
  final Stream<void> reset;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      ignoring: !visible,
      child: Opacity(
        opacity: visible ? WindMapConfig.windLayerOpacity : 0,
        child: TileLayer(
          tileProvider: tileProvider,
          reset: reset,
          // Gust data is rasterized only through z12; above that, z12 tiles are
          // scaled up. Do not cap [maxZoom] to 12 or the layer disappears when
          // the map zooms in further.
          maxNativeZoom: WindMapConfig.windMaxZoom,
          // Slow OM decodes can fail on first attempt; allow retries when tiles
          // leave the viewport instead of pinning error placeholders forever.
          evictErrorTileStrategy: EvictErrorTileStrategy.notVisible,
          tileDisplay: const TileDisplay.fadeIn(
            duration: Duration(milliseconds: 120),
          ),
          tileBuilder: _windTileBuilder,
          errorTileCallback: (tile, error, stackTrace) {
            assert(
              () {
                debugPrint(
                  'Wind tile error z=${tile.coordinates.z} '
                  'x=${tile.coordinates.x} y=${tile.coordinates.y}: '
                  '$error',
                );
                return true;
              }(),
              'Wind tile error',
            );
          },
        ),
      ),
    );
  }
}
