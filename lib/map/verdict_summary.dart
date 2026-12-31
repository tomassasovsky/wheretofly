import 'package:equatable/equatable.dart';
import 'package:flight_rules_repository/flight_rules_repository.dart';
import 'package:where_to_fly/map/height_advice.dart';
import 'package:where_to_fly/map/zone_name_display.dart';

/// The one fact that decides an answer.
enum VerdictCause {
  /// A zone at the point is not covered by the pilot's permit.
  zoneNotCovered,

  /// The permit does not allow this type of flight anywhere.
  modalityNotCovered,

  /// There is no zone data.
  dataUnavailable,

  /// The zone data is too old, or its age is unknown.
  dataOutdated,

  /// There are zones at the point and the permit covers all of them.
  zonesCovered,

  /// There are no zones at the point.
  clear,
}

/// Who has to be asked before flying in a zone.
enum ZoneAuthority {
  airTrafficControl,
  nationalParks,
  aerodrome,
  heliport,
  facility,
  area,
  anac,
}

/// Orders the facts of a [FlightAssessment] for the screen. It adds no rule of
/// its own: status, zones and reasons come from the assessment.
class VerdictSummary extends Equatable {
  const VerdictSummary._({
    required this.cause,
    required this.decidingZone,
    required this.notCovered,
    required this.covered,
    required this.authorities,
    required this.secondaryReasons,
    required this.zoneAbove,
  });

  factory VerdictSummary.of(FlightAssessment assessment) {
    final notCovered = [...assessment.blockingZones]..sort(_mostRelevantFirst);
    final covered = assessment.zones
        .where((zone) => zone.allowsFlightFor(assessment.permission))
        .toList()
      ..sort(_mostRelevantFirst);
    final cause = _causeOf(assessment, notCovered);

    return VerdictSummary._(
      cause: cause,
      decidingZone:
          cause == VerdictCause.zoneNotCovered ? notCovered.first : null,
      notCovered: notCovered,
      covered: covered,
      authorities: {
        for (final zone in notCovered) authorityFor(zone),
        if (!assessment.modalityAllowed) ZoneAuthority.anac,
      }.toList(),
      secondaryReasons: [
        for (final reason in assessment.reasons)
          if (!_isShownAsCause(reason, cause)) reason,
      ],
      zoneAbove: _zoneAbove(assessment, cause),
    );
  }

  final VerdictCause cause;

  /// The zone named in the answer, when [cause] is
  /// [VerdictCause.zoneNotCovered].
  final FlyZone? decidingZone;

  /// Zones at the point that the permit does not cover, most relevant first.
  final List<FlyZone> notCovered;

  /// Zones at the point that the permit covers, most relevant first.
  final List<FlyZone> covered;

  /// Who can authorise the flight, without repetition.
  final List<ZoneAuthority> authorities;

  /// Reasons of the assessment that [cause] does not already state.
  final List<VerdictReason> secondaryReasons;

  /// The first zone the flight would enter by going higher than planned. Only
  /// set when nothing else is registered at the point.
  final FlyZone? zoneAbove;

  static FlyZone? _zoneAbove(FlightAssessment assessment, VerdictCause cause) {
    if (cause != VerdictCause.clear || assessment.hasMslAltitudeUncertainty) {
      return null;
    }
    return HeightAdvice.lowestStarting(
      assessment.skippedByAltitude,
      aboveMeters: assessment.altitudeRange.maxMetersAgl - 1,
    );
  }

  static VerdictCause _causeOf(
    FlightAssessment assessment,
    List<FlyZone> notCovered,
  ) {
    switch (assessment.status) {
      case VerdictStatus.blocked:
        return notCovered.isNotEmpty
            ? VerdictCause.zoneNotCovered
            : VerdictCause.modalityNotCovered;
      case VerdictStatus.uncertain:
        return assessment.reasons.contains(VerdictReason.zoneDataUnavailable)
            ? VerdictCause.dataUnavailable
            : VerdictCause.dataOutdated;
      case VerdictStatus.conditional:
        return VerdictCause.zonesCovered;
      case VerdictStatus.allowed:
        return assessment.zones.isEmpty
            ? VerdictCause.clear
            : VerdictCause.zonesCovered;
    }
  }

  static bool _isShownAsCause(VerdictReason reason, VerdictCause cause) {
    return switch (reason) {
      VerdictReason.zoneDataUnavailable =>
        cause == VerdictCause.dataUnavailable,
      VerdictReason.zoneDataOutdated => cause == VerdictCause.dataOutdated,
      VerdictReason.notamsNotChecked ||
      VerdictReason.mslGroundElevationUnknown =>
        false,
    };
  }

  /// Zones that no permit covers come first. Among the rest, the smallest zone
  /// is the most specific one for the point.
  static int _mostRelevantFirst(FlyZone a, FlyZone b) {
    final aClosed = a.permissionsThatAllowFlight.isEmpty;
    final bClosed = b.permissionsThatAllowFlight.isEmpty;
    if (aClosed != bClosed) return aClosed ? -1 : 1;
    final size = a.radiusMeters.compareTo(b.radiusMeters);
    return size != 0 ? size : a.name.compareTo(b.name);
  }

  static ZoneAuthority authorityFor(FlyZone zone) {
    if (ZoneNameDisplay.isHeliport(zone)) return ZoneAuthority.heliport;
    if (zone.id.startsWith('madhel_')) return ZoneAuthority.aerodrome;
    return switch (zone.category) {
      ZoneCategory.controlledAirspace => ZoneAuthority.airTrafficControl,
      ZoneCategory.nationalPark => ZoneAuthority.nationalParks,
      ZoneCategory.sensitiveInfrastructure => ZoneAuthority.facility,
      ZoneCategory.restricted ||
      ZoneCategory.prohibited ||
      ZoneCategory.open =>
        ZoneAuthority.area,
    };
  }

  @override
  List<Object?> get props => [
        cause,
        decidingZone,
        notCovered,
        covered,
        authorities,
        secondaryReasons,
        zoneAbove,
      ];
}
