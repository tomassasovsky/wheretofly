import 'package:argentina_bounds/argentina_bounds.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:settings_repository/settings_repository.dart';
import 'package:where_to_fly/map/map_theme.dart';
import 'package:where_to_fly/theme/app_theme.dart';

/// Shared map defaults before the platform map layer is shown.
abstract final class MapInitializer {
  static const argentinaCenter = LatLng(-38.4161, -63.6167);

  /// Geographic extent used for zoom limits and initial camera fit.
  static LatLngBounds get argentinaBounds {
    final e = ArgentinaBounds.geographicExtent;
    return LatLngBounds(
      LatLng(e.minLat, e.minLon),
      LatLng(e.maxLat, e.maxLon),
    );
  }

  /// Placeholder behind the map while tiles load (see MapTheme.placeholderFor).
  static Color placeholderColorFor(Brightness brightness) =>
      MapTheme.placeholderFor(brightness);

  /// Resolves map appearance from the in-app setting and the device.
  static Brightness mapBrightnessFor(
    BuildContext context,
    AppThemeMode themeMode,
  ) =>
      AppTheme.brightnessFor(
        themeMode,
        MediaQuery.platformBrightnessOf(context),
      );
}
