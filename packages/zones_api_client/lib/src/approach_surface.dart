import 'dart:math' as math;

import 'package:zones_api_client/src/geo.dart';

/// The approach and take-off climb surfaces beyond one end of an instrument
/// runway of 1,200 m or more (code 3 or 4), from RAAC 154, tables D-1 and D-2.
///
/// The aerodrome zone already covers everything within 5 km of the threshold.
/// The surfaces of visual and shorter runways end before that.
class ApproachSurface {
  ApproachSurface({
    required this.threshold,
    required GeoPoint oppositeThreshold,
    required this.elevationMeters,
    this.displacedMeters = 0,
    this.clearwayMeters = 0,
  }) : _bearing = Geo.bearing(oppositeThreshold, threshold);

  final GeoPoint threshold;

  /// Of the threshold, above sea level.
  final double elevationMeters;

  /// Distance from the threshold to the end of the runway behind it.
  final double displacedMeters;

  /// Length of the clearway beyond the end of the runway.
  final double clearwayMeters;

  final double _bearing;

  static const _inset = 60.0;

  /// Distance from the threshold where the approach surface ends.
  static const endMeters = _inset + 15000.0;

  /// Half the width of the approach surface [along] metres from the threshold.
  /// It is wider than the climb surface everywhere.
  static double halfWidthMeters(double along) => 140 + 0.15 * (along - _inset);

  /// Height above sea level of the lower of the two surfaces, [along] metres
  /// out from the threshold and [across] metres to the side.
  double heightMeters(double along, double across) {
    final approach = along - _inset;
    final approachHeight = approach <= 3000
        ? 0.02 * approach
        : math.min(60 + 0.025 * (approach - 3000), 150);
    // The climb surface starts 60 m past the runway, or where the clearway
    // ends. The final width is the one for departures that turn more than 15°.
    final climb = along - displacedMeters - math.max(_inset, clearwayMeters);
    final climbHalfWidth = math.min(90 + 0.125 * climb, 900);
    final height = across.abs() <= climbHalfWidth
        ? math.min(approachHeight, 0.02 * climb)
        : approachHeight;
    return elevationMeters + height;
  }

  /// The place [along] metres out from the threshold and [across] metres to
  /// the right.
  GeoPoint pointAt(double along, double across) => Geo.destination(
        threshold,
        _bearing + math.atan2(across, along) * 180 / math.pi,
        math.sqrt(along * along + across * across),
      );
}

/// Part of an [ApproachSurface], between two distances from the threshold and
/// two fractions (-1 to 1) of its half width.
class SurfaceCell {
  const SurfaceCell(this.from, this.to, this.left, this.right);

  final double from;
  final double to;
  final double left;
  final double right;

  List<GeoPoint> outline(ApproachSurface surface) {
    GeoPoint corner(double along, double side) => Geo.round(
          surface.pointAt(
            along,
            side * ApproachSurface.halfWidthMeters(along),
          ),
        );
    return [
      corner(from, left),
      corner(from, right),
      corner(to, right),
      corner(to, left),
    ];
  }

  /// Divides [surface] into cells whose [floor] is almost constant.
  ///
  /// The floor of a cell is the lowest height above ground of the surface over
  /// it, so a cell never allows more than the surface does. Where the floor
  /// varies too much inside a cell, the cell is divided, down to 400 m: finer
  /// than that, the terrain model shows trees and buildings. Cells with a floor
  /// over [ceilingMeters] are left out.
  static Iterable<({SurfaceCell cell, double floor})> divide(
    ApproachSurface surface,
    double Function(GeoPoint point) terrainMeters, {
    required double fromMeters,
    required double ceilingMeters,
  }) sync* {
    final pending = [
      SurfaceCell(fromMeters, ApproachSurface.endMeters, -1, 1),
    ];
    while (pending.isNotEmpty) {
      final cell = pending.removeLast();
      var lowest = double.infinity;
      var highest = double.negativeInfinity;
      final length = cell.to - cell.from;
      final width = (cell.right - cell.left) *
          ApproachSurface.halfWidthMeters((cell.from + cell.to) / 2);
      final rows = math.max(2, (length / _sampleMeters).ceil());
      final columns = math.max(2, (width / _sampleMeters).ceil());
      for (var i = 0; i <= rows; i++) {
        final along = cell.from + length * i / rows;
        final half = ApproachSurface.halfWidthMeters(along);
        for (var j = 0; j <= columns; j++) {
          final across =
              half * (cell.left + (cell.right - cell.left) * j / columns);
          final floor = surface.heightMeters(along, across) -
              terrainMeters(surface.pointAt(along, across));
          lowest = math.min(lowest, floor);
          highest = math.max(highest, floor);
        }
      }
      if (lowest >= ceilingMeters) continue;
      final spread = math.min(highest, ceilingMeters) - math.max(lowest, 0);
      if (spread <= (lowest < 150 ? 10 : 30) ||
          math.max(length, width) <= _smallestMeters) {
        yield (cell: cell, floor: math.max(0, lowest));
      } else if (length >= width) {
        final middle = (cell.from + cell.to) / 2;
        pending
          ..add(SurfaceCell(cell.from, middle, cell.left, cell.right))
          ..add(SurfaceCell(middle, cell.to, cell.left, cell.right));
      } else {
        final middle = (cell.left + cell.right) / 2;
        pending
          ..add(SurfaceCell(cell.from, cell.to, cell.left, middle))
          ..add(SurfaceCell(cell.from, cell.to, middle, cell.right));
      }
    }
  }

  static const _sampleMeters = 30.0;
  static const _smallestMeters = 400.0;
}
