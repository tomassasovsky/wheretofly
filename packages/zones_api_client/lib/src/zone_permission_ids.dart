/// Standard permission id sets used when mapping raw zone feeds.
abstract final class ZonePermissionIds {
  /// Control zones, aerodromes, restricted areas, parks: case-by-case
  /// clearance only. A Specific Category authorization is not enough on its own
  /// (RAAC 100.15 (g), 101.10).
  static const siteClearanceOnly = {'special_permit'};

  static const none = <String>{};
}
