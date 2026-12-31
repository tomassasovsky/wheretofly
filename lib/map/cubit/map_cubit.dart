import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flight_rules_repository/flight_rules_repository.dart';
import 'package:latlong2/latlong.dart';
import 'package:settings_repository/settings_repository.dart';
import 'package:where_to_fly/map/height_advice.dart';

part 'map_state.dart';

/// Business logic for the map screen: holds the selected permission level and
/// flight modality, the zones to render, and the assessment for the tapped
/// point.
class MapCubit extends Cubit<MapState> {
  MapCubit(this._repository, {SettingsRepository? settingsRepository})
      : _settings = settingsRepository,
        super(
          MapState(
            zones: _repository.zones,
            zonesDate: _repository.zonesDate,
            zonesAreOutdated: _repository.zonesAreOutdated,
            permission:
                PermissionLevel.fromId(settingsRepository?.permissionId),
            modality: FlightModality.fromId(settingsRepository?.modalityId),
            altitudeRange: _initialAltitudeRange(settingsRepository),
          ),
        );

  FlightRulesRepository _repository;
  final SettingsRepository? _settings;

  static AltitudeRange _initialAltitudeRange(SettingsRepository? settings) {
    final permission = PermissionLevel.fromId(settings?.permissionId);
    if (settings == null) {
      return AltitudeRange.openCategoryDefault.clampedFor(permission);
    }
    final stored = settings.flightAltitudeRangeAgl;
    return AltitudeRange(
      minMetersAgl: stored.min,
      maxMetersAgl: stored.max,
    ).clampedFor(permission);
  }

  /// Change the permission level the pilot holds and re-evaluate.
  void selectPermission(PermissionLevel permission) {
    unawaited(_settings?.setPermissionId(permission.id));
    final range = state.altitudeRange.clampedFor(permission);
    _persistAltitude(range);
    emit(
      _reassessed(
        state.copyWith(permission: permission, altitudeRange: range),
      ),
    );
  }

  /// Change the flight modality and re-evaluate.
  void selectModality(FlightModality modality) {
    if (state.permission.rank < modality.minimumPermission.rank) return;
    unawaited(_settings?.setModalityId(modality.id));
    emit(_reassessed(state.copyWith(modality: modality)));
  }

  /// Change the planned altitude band (m AGL) and re-evaluate.
  void selectAltitudeRange(double minMetersAgl, double maxMetersAgl) {
    final range = AltitudeRange(
      minMetersAgl: minMetersAgl,
      maxMetersAgl: maxMetersAgl,
    ).clampedFor(state.permission);
    _persistAltitude(range);
    emit(_reassessed(state.copyWith(altitudeRange: range)));
  }

  /// Evaluate the tapped [point] under the current permission and modality.
  void checkPoint(LatLng point) => emit(
        _reassessed(
          state.copyWith(selectedPoint: point, clearFocusedZone: true),
        ),
      );

  /// Highlight one zone of the answer on the map. Null removes the highlight.
  void focusZone(FlyZone? zone) => emit(
        state.copyWith(focusedZone: zone, clearFocusedZone: zone == null),
      );

  /// Clear the current selection / assessment.
  void clearSelection() => emit(state.copyWith(clearSelection: true));

  /// Says whether newer zones and temporary restrictions are being read.
  void setSyncing({required bool syncing}) =>
      emit(state.copyWith(syncing: syncing));

  /// Switches to newly synced zones and re-evaluates.
  void updateZones(FlightRulesRepository repository) {
    _repository = repository;
    emit(
      _reassessed(
        state.copyWith(
          clearFocusedZone: true,
          zones: repository.zones,
          zonesDate: repository.zonesDate,
          zonesAreOutdated: repository.zonesAreOutdated,
        ),
      ),
    );
  }

  void _persistAltitude(AltitudeRange range) {
    unawaited(
      _settings?.setFlightAltitudeRangeAgl(
        minMetersAgl: range.minMetersAgl,
        maxMetersAgl: range.maxMetersAgl,
      ),
    );
  }

  /// Recomputes the assessment for the current selection (if any).
  MapState _reassessed(MapState next) {
    final point = next.selectedPoint;
    if (point == null) return next;
    final assessment = _assess(point, next, next.altitudeRange);
    return next.withAssessment(
      assessment,
      heightAdvice: _heightAdvice(point, next, assessment),
    );
  }

  FlightAssessment _assess(LatLng point, MapState next, AltitudeRange range) =>
      _repository.assess(
        point,
        next.permission,
        next.modality,
        altitudeRange: range,
      );

  /// Looks for a lower band with a better answer, when every zone that blocks
  /// the flight starts above ground. The rules are asked again for that band.
  HeightAdvice? _heightAdvice(
    LatLng point,
    MapState next,
    FlightAssessment assessment,
  ) {
    if (assessment.status != VerdictStatus.blocked ||
        !assessment.modalityAllowed) {
      return null;
    }
    final min = next.altitudeRange.minMetersAgl;
    final zone = HeightAdvice.lowestStarting(
      assessment.blockingZones,
      aboveMeters: min,
    );
    if (zone == null) return null;
    final max = HeightAdvice.highestMetersBelow(zone);
    final lower = _assess(
      point,
      next,
      AltitudeRange(minMetersAgl: min, maxMetersAgl: max.toDouble()),
    );
    if (lower.status != VerdictStatus.allowed &&
        lower.status != VerdictStatus.conditional) {
      return null;
    }
    if (lower.reasons.contains(VerdictReason.mslGroundElevationUnknown)) {
      return null;
    }
    return HeightAdvice(
      minMetersAgl: min.round(),
      maxMetersAgl: max,
      status: lower.status,
      zone: zone,
    );
  }
}
