import 'package:where_to_fly/map/cubit/map_search_cubit.dart';

/// Rules for which panels can be over the map at once.
abstract final class MapOverlayPolicy {
  /// The search results cover the map, so nothing else shows with them.
  static bool showZoneLegend({
    required bool legendToggleOn,
    required bool windLegendToggleOn,
    required MapSearchState search,
  }) {
    return legendToggleOn && !search.showResults;
  }

  /// The full legend includes the wind scale, so the small one hides.
  static bool showWindLegend({
    required bool windLegendToggleOn,
    required bool legendToggleOn,
    required MapSearchState search,
  }) {
    return windLegendToggleOn && !legendToggleOn && !search.showResults;
  }

  static bool showStaleBanner({
    required bool searchFocused,
    required MapSearchState search,
  }) {
    return !(searchFocused && search.showResults);
  }
}
