import 'dart:ui' show Brightness;

import 'package:latlong2/latlong.dart';
import 'package:where_to_fly/map/approach_outline.dart';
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
      for (final zone in [
        ...?assessment?.zones,
        ...?assessment?.skippedByAltitude,
      ])
        ApproachOutline.surfaceIdOf(zone.id),
    };
    final strong = state.focusedZone ??
        (assessment == null
            ? null
            : VerdictSummary.of(assessment).decidingZone);
    final zones = ApproachOutline.joined(state.zones);
    // Only the cell that matters is highlighted, not its whole surface.
    final strongCell =
        strong != null && ApproachOutline.surfaceIdOf(strong.id) != strong.id
            ? strong
            : null;
    final visible = MapZoneDisplay.visibleZones(
      zones: strongCell == null ? zones : [...zones, strongCell],
      bounds: visibleBounds,
      zoom: zoom,
      highlightIds: {...atPoint, if (strongCell != null) strongCell.id},
    );

    ZoneEmphasis emphasisOf(String id) {
      if (id == strong?.id) return ZoneEmphasis.strong;
      if (state.focusedZone != null) return ZoneEmphasis.faint;
      if (assessment == null || atPoint.contains(id)) {
        return ZoneEmphasis.normal;
      }
      return ZoneEmphasis.faint;
    }

    return visible.map((zone) {
      final emphasis = emphasisOf(zone.id);
      final isStrong = emphasis == ZoneEmphasis.strong;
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
                highlighted: isStrong,
                zoom: zoom,
              ),
        ),
        strokeColor: color.withValues(
          alpha: faintness *
              MapZoneDisplay.strokeAlpha(
                isDark: isDark,
                highlighted: isStrong,
                zone: zone,
                zoom: zoom,
              ),
        ),
        strokeWidth: isStrong ? 2.5 : 1.25,
        emphasis: emphasis,
      );
    }).toList();
  }

  static LatLng? selectedPoint(MapState state) => state.selectedPoint;
}
