part of 'map_cubit.dart';

/// State for the map screen.
class MapState extends Equatable {
  const MapState({
    this.permission = PermissionLevel.recreational,
    this.modality = FlightModality.vlos,
    this.altitudeRange = AltitudeRange.openCategoryDefault,
    this.zones = const [],
    this.zonesDate,
    this.zonesAreOutdated = false,
    this.syncing = false,
    this.selectedPoint,
    this.assessment,
    this.heightAdvice,
    this.focusedZone,
  });

  /// The permission level the user has selected they hold.
  final PermissionLevel permission;

  /// The flight modality the user intends to fly.
  final FlightModality modality;

  /// Planned altitude band (m AGL): takeoff through cruise.
  final AltitudeRange altitudeRange;

  /// All zones to draw on the map.
  final List<FlyZone> zones;

  /// When [zones] were last checked against their sources, if known.
  final DateTime? zonesDate;

  /// Whether [zones] are too old to support a clear answer.
  final bool zonesAreOutdated;

  /// Whether newer zones and temporary restrictions are being read.
  final bool syncing;

  /// The point the user tapped to check (if any).
  final LatLng? selectedPoint;

  /// The assessment for [selectedPoint] under [permission]/[modality] (if any).
  final FlightAssessment? assessment;

  /// The lower band in which the answer is better (if any).
  final HeightAdvice? heightAdvice;

  /// The zone the user picked in the answer, highlighted on the map (if any).
  final FlyZone? focusedZone;

  /// This state with a new answer for [selectedPoint].
  MapState withAssessment(
    FlightAssessment assessment, {
    required HeightAdvice? heightAdvice,
  }) {
    return MapState(
      permission: permission,
      modality: modality,
      altitudeRange: altitudeRange,
      zones: zones,
      zonesDate: zonesDate,
      zonesAreOutdated: zonesAreOutdated,
      syncing: syncing,
      selectedPoint: selectedPoint,
      assessment: assessment,
      heightAdvice: heightAdvice,
      focusedZone: focusedZone,
    );
  }

  MapState copyWith({
    PermissionLevel? permission,
    FlightModality? modality,
    AltitudeRange? altitudeRange,
    List<FlyZone>? zones,
    DateTime? zonesDate,
    bool? zonesAreOutdated,
    bool? syncing,
    LatLng? selectedPoint,
    FlyZone? focusedZone,
    bool clearFocusedZone = false,
    bool clearSelection = false,
  }) {
    return MapState(
      permission: permission ?? this.permission,
      modality: modality ?? this.modality,
      altitudeRange: altitudeRange ?? this.altitudeRange,
      zones: zones ?? this.zones,
      zonesDate: zonesDate ?? this.zonesDate,
      zonesAreOutdated: zonesAreOutdated ?? this.zonesAreOutdated,
      syncing: syncing ?? this.syncing,
      selectedPoint:
          clearSelection ? null : (selectedPoint ?? this.selectedPoint),
      assessment: clearSelection ? null : assessment,
      heightAdvice: clearSelection ? null : heightAdvice,
      focusedZone: clearSelection || clearFocusedZone
          ? null
          : (focusedZone ?? this.focusedZone),
    );
  }

  @override
  List<Object?> get props => [
        permission,
        modality,
        altitudeRange,
        zones,
        zonesDate,
        zonesAreOutdated,
        syncing,
        selectedPoint,
        assessment,
        heightAdvice,
        focusedZone,
      ];
}
