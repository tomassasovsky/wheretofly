import 'package:flight_rules_repository/src/models/altitude_range.dart';
import 'package:flight_rules_repository/src/models/flight_assessment.dart';
import 'package:flight_rules_repository/src/models/flight_modality.dart';
import 'package:flight_rules_repository/src/models/fly_zone.dart';
import 'package:flight_rules_repository/src/models/permission_level.dart';
import 'package:flight_rules_repository/src/models/zone_category.dart';
import 'package:flight_rules_repository/src/models/zone_polygon.dart';
import 'package:flight_rules_repository/src/zone_deduplicator.dart';
import 'package:latlong2/latlong.dart';
import 'package:zones_api_client/zones_api_client.dart';

/// Repository: loads zone data from the backend feed, maps raw [ZoneData] to
/// domain [FlyZone]s, and applies flight-verdict business rules.
class FlightRulesRepository {
  /// Builds the repository from the bundled offline snapshot (synchronous).
  FlightRulesRepository({
    BundledZonesApiClient bundled = const BundledZonesApiClient(),
    DateTime Function() now = DateTime.now,
  }) : this._(bundled.zones, zonesDate: bundled.snapshotDate, now: now);

  FlightRulesRepository._(
    List<ZoneData> data, {
    required this.zonesDate,
    required DateTime Function() now,
    this.notamsDate,
  })  : _zones = ZoneDeduplicator.dedupe(data).map(_toFlyZone).toList(),
        _now = now;

  /// Builds a repository from raw [ZoneData] (tests and tooling). The data
  /// counts as current unless [zonesDate] says otherwise.
  factory FlightRulesRepository.fromZoneData(
    List<ZoneData> data, {
    DateTime? zonesDate,
    DateTime? notamsDate,
    DateTime Function() now = DateTime.now,
  }) =>
      FlightRulesRepository._(
        data,
        zonesDate: zonesDate ?? now(),
        notamsDate: notamsDate,
        now: now,
      );

  /// Zones older than this no longer support a clear answer. Aeronautical
  /// publications change on a 28-day cycle (AIRAC).
  static const maxZonesAge = Duration(days: 28);

  /// NOTAMs are published at any time, so an older list proves nothing.
  static const maxNotamsAge = Duration(hours: 24);

  final List<FlyZone> _zones;
  final DateTime Function() _now;

  /// When the zones were last checked against their sources. `null` when that
  /// is unknown.
  final DateTime? zonesDate;

  /// When the temporary restrictions were last read. `null` when never.
  final DateTime? notamsDate;

  /// Whether the temporary restrictions were read within [maxNotamsAge].
  bool get notamsAreCurrent {
    final date = notamsDate;
    return date != null && _now().difference(date) <= maxNotamsAge;
  }

  /// Whether the zones are older than [maxZonesAge], or of unknown age.
  bool get zonesAreOutdated {
    final date = zonesDate;
    return date == null || _now().difference(date) > maxZonesAge;
  }

  /// Loads the newest zones: those of the backend [feed] or the bundled ones of
  /// [offlineFallback].
  ///
  /// With [savedOnly] it does not use the network: it takes what the feed saved
  /// before.
  static Future<FlightRulesRepository> load({
    required ZonesFeedClient feed,
    BundledZonesApiClient offlineFallback = const BundledZonesApiClient(),
    bool savedOnly = false,
    DateTime Function() now = DateTime.now,
  }) async {
    // Reading the saved zones takes time, so only when they can be the newest.
    final skipFeed = savedOnly && !_isNewer(feed, offlineFallback);
    final (fromFeed, notams) = await (
      skipFeed
          ? Future.value(const <ZoneData>[])
          : _safe(savedOnly ? feed.cachedZones : feed.fetchZones),
      (savedOnly ? feed.cachedNotams() : feed.fetchNotams())
          .onError((_, __) => null),
    ).wait;
    final fromBundle = await _safe(offlineFallback.fetchZones);
    final useFeed = fromFeed.isNotEmpty &&
        (fromBundle.isEmpty ||
            (_isNewer(feed, offlineFallback) && !_hasParkCircles(fromFeed)));
    return FlightRulesRepository._(
      [...useFeed ? fromFeed : fromBundle, ...?notams?.zones],
      zonesDate:
          useFeed ? feed.lastMetadata.updatedAt : offlineFallback.snapshotDate,
      notamsDate: notams?.checkedAt,
      now: now,
    );
  }

  static bool _isNewer(ZonesFeedClient feed, BundledZonesApiClient bundled) =>
      feed.lastMetadata.updatedAt?.isAfter(bundled.snapshotDate) ?? false;

  /// Servers from before 2027 describe parks as circles. Their feed has a
  /// fraction of the zones, whatever its date.
  static bool _hasParkCircles(List<ZoneData> feed) => feed.any(
        (zone) =>
            zone.categoryId == ZoneCategory.nationalPark.id &&
            zone.boundary == null,
      );

  static Future<List<ZoneData>> _safe(
    Future<List<ZoneData>> Function() fetch,
  ) async {
    try {
      return await fetch();
    } catch (_) {
      return const [];
    }
  }

  /// All zones that apply now (domain models).
  List<FlyZone> get zones => List.unmodifiable(_activeZones);

  Iterable<FlyZone> get _activeZones {
    final now = _now();
    return _zones.where((zone) => zone.isActiveAt(now));
  }

  /// Returns all zones that apply now and whose horizontal footprint contains
  /// [point].
  List<FlyZone> zonesAt(LatLng point) =>
      _activeZones.where((z) => z.contains(point)).toList();

  /// Zones that contain [point] and overlap [altitude] vertically.
  List<FlyZone> zonesAtAltitude(
    LatLng point,
    AltitudeRange altitude, {
    double groundElevationMslMeters = 0,
  }) =>
      zonesAt(point)
          .where(
            (z) => z.overlapsAltitudeRange(
              altitude.minMetersAgl,
              altitude.maxMetersAgl,
              groundElevationMslMeters: groundElevationMslMeters,
            ),
          )
          .toList();

  /// Evaluates whether a pilot holding [permission] may fly [modality] at
  /// [point] through [altitudeRange] (takeoff to cruise).
  FlightAssessment assess(
    LatLng point,
    PermissionLevel permission,
    FlightModality modality, {
    AltitudeRange altitudeRange = AltitudeRange.openCategoryDefault,
    double groundElevationMslMeters = 0,
  }) {
    final horizontal = zonesAt(point);
    final hits = zonesAtAltitude(
      point,
      altitudeRange,
      groundElevationMslMeters: groundElevationMslMeters,
    );
    final skippedByAltitude =
        horizontal.where((z) => !hits.contains(z)).toList();
    final modalityAllowed = permission.rank >= modality.minimumPermission.rank;
    final zonesAllowed = hits.every((z) => z.allowsFlightFor(permission));
    final hasZoneData = _zones.isNotEmpty;
    final outdated = hasZoneData && zonesAreOutdated;
    final hasMslLimits = [...hits, ...skippedByAltitude].any(
      (z) => z.lowerLimitMetersMsl != null || z.upperLimitMetersMsl != null,
    );

    // Typed reasons (deduped, insertion-ordered). Future axes append here.
    final reasons = <VerdictReason>{
      if (!hasZoneData) VerdictReason.zoneDataUnavailable,
      if (outdated) VerdictReason.zoneDataOutdated,
      // The two reasons above already say to check everything.
      if (hasZoneData && !outdated && !notamsAreCurrent)
        VerdictReason.notamsNotChecked,
      if (hasMslLimits) VerdictReason.mslGroundElevationUnknown,
    }.toList();

    // Precedence ladder — definite blocks are never softened to uncertain.
    final VerdictStatus status;
    if (!modalityAllowed || !zonesAllowed) {
      status = VerdictStatus.blocked;
    } else if (!hasZoneData || outdated) {
      status = VerdictStatus.uncertain;
    } else if (hits.isNotEmpty) {
      status = VerdictStatus.conditional;
    } else {
      status = VerdictStatus.allowed;
    }

    return FlightAssessment(
      permission: permission,
      modality: modality,
      status: status,
      reasons: reasons,
      modalityAllowed: modalityAllowed,
      altitudeRange: altitudeRange,
      zones: hits,
      skippedByAltitude: skippedByAltitude,
    );
  }

  static ZonePolygon _toPolygon(List<List<List<double>>> rings) {
    final converted = [
      for (final ring in rings) [for (final p in ring) LatLng(p[1], p[0])],
    ];
    return ZonePolygon(
      outer: converted.first,
      holes: converted.sublist(1),
    );
  }

  static FlyZone _toFlyZone(ZoneData data) => FlyZone(
        id: data.id,
        name: data.name,
        category: ZoneCategory.fromId(data.categoryId),
        center: LatLng(data.latitude, data.longitude),
        radiusMeters: data.radiusMeters,
        boundary: data.boundary?.map(_toPolygon).toList(growable: false),
        permissionsThatAllowFlight:
            data.allowedPermissionIds.map(PermissionLevel.fromId).toSet(),
        details: data.details,
        lowerLimitMetersAgl: data.lowerLimitMetersAgl,
        upperLimitMetersAgl: data.upperLimitMetersAgl,
        lowerLimitMetersMsl: data.lowerLimitMetersMsl,
        upperLimitMetersMsl: data.upperLimitMetersMsl,
        activeFrom: data.activeFrom,
        activeTo: data.activeTo,
      );
}
