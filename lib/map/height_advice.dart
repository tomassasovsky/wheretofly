import 'package:equatable/equatable.dart';
import 'package:flight_rules_repository/flight_rules_repository.dart';

/// The answer at a point is different below a certain height.
class HeightAdvice extends Equatable {
  const HeightAdvice({
    required this.minMetersAgl,
    required this.maxMetersAgl,
    required this.status,
    required this.zone,
  });

  /// Band in which [status] applies.
  final int minMetersAgl;
  final int maxMetersAgl;

  /// Answer for the band, never [VerdictStatus.blocked].
  final VerdictStatus status;

  /// The zone that starts above the band.
  final FlyZone zone;

  /// Height at which [zone] starts, rounded down so it is never overstated.
  static int startOf(FlyZone zone) => zone.lowerLimitMetersAgl!.floor();

  /// Highest whole metre below the lower limit of [zone]. The rules count a
  /// flight that reaches the limit as inside the zone.
  static int highestMetersBelow(FlyZone zone) =>
      zone.lowerLimitMetersAgl!.ceil() - 1;

  /// The zone in [zones] that starts lowest above ground. Null when one of
  /// them has no known height above ground or is already reached at
  /// [aboveMeters].
  static FlyZone? lowestStarting(
    Iterable<FlyZone> zones, {
    required double aboveMeters,
  }) {
    FlyZone? lowest;
    for (final zone in zones) {
      final limit = zone.lowerLimitMetersAgl;
      if (limit == null || highestMetersBelow(zone) <= aboveMeters) return null;
      if (lowest == null || limit < lowest.lowerLimitMetersAgl!) lowest = zone;
    }
    return lowest;
  }

  @override
  List<Object?> get props => [minMetersAgl, maxMetersAgl, status, zone];
}
