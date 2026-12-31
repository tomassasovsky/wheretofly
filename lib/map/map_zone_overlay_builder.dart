import 'dart:ui' show Brightness;

import 'package:latlong2/latlong.dart';
import 'package:where_to_fly/map/cubit/map_cubit.dart';
import 'package:where_to_fly/map/map_visible_bounds.dart';
import 'package:where_to_fly/map/map_zone_circle_style.dart';
import 'package:where_to_fly/map/map_zone_display.dart';
import 'package:where_to_fly/map/verdict_summary.dart';
import 'package:where_to_fly/theme/app_theme.dart';

/// Builds platform-neutral zone styles from [MapState].
abstract final class MapZoneOverlayBuilder {
  static List<MapZoneCircleStyle> circles(
    MapState state, {
    required MapVisibleBounds? visibleBounds,
    required double zoom,
    required bool isDark,
  }) {
    final assessment = state.assessment;
    final atPoint = {
      ...?assessment?.zones.map((zone) => zone.id),
      ...?assessment?.skippedByAltitude.map((zone) => zone.id),
    };
    final strongId = state.focusedZone?.id ??
        (assessment == null
            ? null
            : VerdictSummary.of(assessment).decidingZone?.id);
    final visible = MapZoneDisplay.visibleZones(
      zones: state.zones,
      bounds: visibleBounds,
      zoom: zoom,
      highlightIds: atPoint,
    );

    ZoneEmphasis emphasisOf(String id) {
      if (id == strongId) return ZoneEmphasis.strong;
      if (state.focusedZone != null) return ZoneEmphasis.faint;
      if (assessment == null || atPoint.contains(id)) {
        return ZoneEmphasis.normal;
      }
      return ZoneEmphasis.faint;
    }

    return visible.map((zone) {
      final emphasis = emphasisOf(zone.id);
      final strong = emphasis == ZoneEmphasis.strong;
      final faintness = emphasis == ZoneEmphasis.faint ? 0.5 : 1.0;
      final color = AppTheme.zoneColor(
        zone.category,
        brightness: isDark ? Brightness.dark : Brightness.light,
      );
      return MapZoneCircleStyle(
        zone: zone,
        color: color,
        fillColor: color.withValues(
          alpha: faintness *
              MapZoneDisplay.fillAlpha(
                zone,
                isDark: isDark,
                highlighted: strong,
                zoom: zoom,
              ),
        ),
        strokeColor: color.withValues(
          alpha: faintness *
              MapZoneDisplay.strokeAlpha(
                isDark: isDark,
                highlighted: strong,
                zone: zone,
                zoom: zoom,
              ),
        ),
        strokeWidth: strong ? 2.5 : 1.25,
        emphasis: emphasis,
      );
    }).toList();
  }

  static LatLng? selectedPoint(MapState state) => state.selectedPoint;
}
