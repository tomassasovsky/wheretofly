import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';

/// Map tile configuration for flutter_map.
///
/// The basemap is Argenmap, published by the Instituto Geográfico Nacional
/// (IGN). It needs no API key and uses Argentina's official place names.
abstract final class MapConfig {
  /// North-up only: pinch-zoom and pan without accidental two-finger rotation.
  static const interactionOptions = InteractionOptions(
    flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
  );

  static const _ignTmsBaseUrl =
      'https://wms.ign.gob.ar/geoserver/gwc/service/tms/1.0.0';

  /// Argenmap in greys. The standard Argenmap style fills cities in pink, which
  /// hides the red restriction zones.
  static const lightTileUrl =
      '$_ignTmsBaseUrl/mapabase_gris@EPSG%3A3857@png/{z}/{x}/{y}.png';

  /// Argenmap in dark tones.
  static const darkTileUrl =
      '$_ignTmsBaseUrl/argenmap_oscuro@EPSG%3A3857@png/{z}/{x}/{y}.png';

  /// IGN serves TMS, which counts tile rows from the south.
  static const tilesUseTmsRows = true;

  /// Credit shown on the map.
  static const attribution = '© Instituto Geográfico Nacional';

  /// TileLayer user-agent package name (required on some platforms).
  static const tileUserAgentPackageName = 'dev.aquiles.where_to_fly';

  /// Resolves the basemap tile URL template for [brightness].
  static String tileUrlTemplateFor(Brightness brightness) =>
      brightness == Brightness.dark ? darkTileUrl : lightTileUrl;
}
