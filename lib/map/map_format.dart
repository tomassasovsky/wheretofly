import 'package:flight_rules_repository/flight_rules_repository.dart';
import 'package:intl/intl.dart';
import 'package:latlong2/latlong.dart';
import 'package:where_to_fly/l10n/gen/app_localizations.dart';
import 'package:where_to_fly/l10n/localized_labels.dart';
import 'package:where_to_fly/map/cubit/map_cubit.dart';
import 'package:where_to_fly/map/height_advice.dart';
import 'package:where_to_fly/map/verdict_summary.dart';
import 'package:where_to_fly/map/zone_name_display.dart';

/// Sentences and numbers of the map screen, in the language of the app.
extension MapFormat on AppLocalizations {
  /// One decimal, with the decimal mark of the language.
  String decimal(double value) =>
      NumberFormat.decimalPatternDigits(locale: localeName, decimalDigits: 1)
          .format(value);

  String kilometers(double meters) => decimal(meters / 1000);

  String coordinatesOf(LatLng point) => '${point.latitude.toStringAsFixed(4)}, '
      '${point.longitude.toStringAsFixed(4)}';

  /// `Recreativo · VLOS · 0–122 m`
  String flightOf(MapState state) {
    return [
      state.permission.l10nShort(this),
      state.modality.l10nShort(this),
      altitudeOf(state.altitudeRange),
    ].join(' · ');
  }

  String altitudeOf(AltitudeRange range) => altitudeBand(
        range.minMetersAgl.round(),
        range.maxMetersAgl.round(),
      );

  /// Category of the zone and how far it reaches.
  String extentOf(FlyZone zone) {
    return [
      zone.category.l10nLabel(this),
      if (zone.boundary == null) zoneRadius(kilometers(zone.radiusMeters)),
      if (zone.hasVerticalLimits) zone.l10nVerticalExtent(this),
    ].join(' · ');
  }

  /// The one sentence under the answer.
  String reasonOf(MapState state, VerdictSummary summary) {
    final assessment = state.assessment!;
    final range = assessment.altitudeRange;
    final min = range.minMetersAgl.round();
    final max = range.maxMetersAgl.round();

    switch (summary.cause) {
      case VerdictCause.zoneNotCovered:
        final zone = summary.decidingZone!;
        final name = ZoneNameDisplay.label(this, zone);
        if (state.heightAdvice case final advice?) {
          return reasonHeight(
            min,
            max,
            ZoneNameDisplay.label(this, advice.zone),
          );
        }
        if (zone.permissionsThatAllowFlight.isEmpty) {
          return reasonClosedZone(zone.category.l10nLabel(this), name);
        }
        final more = summary.notCovered.length - 1;
        return more == 0
            ? reasonInsideZone(name)
            : reasonInsideZoneMore(name, more);
      case VerdictCause.modalityNotCovered:
        return modalityRequires(
          assessment.modality.l10nLabel(this),
          assessment.modality.minimumPermission.l10nLabel(this),
        );
      case VerdictCause.dataUnavailable:
        return reasonZoneDataUnavailable;
      case VerdictCause.dataOutdated:
        return switch (state.zonesDate) {
          final date? => reasonDataOld(date.toLocal()),
          null => reasonDataOldUnknown,
        };
      case VerdictCause.zonesCovered:
        return assessment.hasControlledAirspaceZones
            ? reasonCoveredAtc
            : reasonCovered;
      case VerdictCause.clear:
        if (summary.zoneAbove case final zone?) {
          return reasonClearBelow(
            HeightAdvice.highestMetersBelow(zone),
            ZoneNameDisplay.label(this, zone),
          );
        }
        return assessment.skippedByAltitude.isEmpty
            ? reasonNoZones
            : reasonNoZonesAtHeight(min, max);
    }
  }

  /// Everyone who has to authorise the flight, as one sentence.
  String authoritiesOf(VerdictSummary summary) {
    final names = summary.authorities.map(_authorityName).toList();
    if (names.isEmpty) return '';
    final sentence = names.length == 1
        ? names.single
        : listAnd(
            names.sublist(0, names.length - 1).join(', '),
            names.last,
          );
    return '${sentence[0].toUpperCase()}${sentence.substring(1)}.';
  }

  String _authorityName(ZoneAuthority authority) {
    return switch (authority) {
      ZoneAuthority.airTrafficControl => authorityAtc,
      ZoneAuthority.nationalParks => authorityParks,
      ZoneAuthority.aerodrome => authorityAerodrome,
      ZoneAuthority.heliport => authorityHeliport,
      ZoneAuthority.facility => authorityFacility,
      ZoneAuthority.area => authorityArea,
      ZoneAuthority.anac => authorityAnac,
    };
  }
}
