import 'package:flight_rules_repository/flight_rules_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:where_to_fly/map/approach_outline.dart';
import 'package:where_to_fly/map/cubit/map_cubit.dart';
import 'package:where_to_fly/map/map_zone_circle_style.dart';
import 'package:where_to_fly/map/map_zone_overlay_builder.dart';
import 'package:zones_api_client/zones_api_client.dart';

import 'helpers/test_zones.dart';

void main() {
  group(ApproachOutline, () {
    // Three squares side by side, 0.01 degrees each.
    FlyZone cell(int column, double floor) {
      final west = -58.65 + column * 0.01;
      final east = -58.65 + (column + 1) * 0.01;
      return FlyZone(
        id: 'approach_SABE_13_${floor.round()}',
        name: 'Approach',
        category: ZoneCategory.controlledAirspace,
        center: LatLng(-34.555, (west + east) / 2),
        radiusMeters: 800,
        permissionsThatAllowFlight: const {PermissionLevel.specialPermit},
        details: 'Details',
        lowerLimitMetersAgl: floor,
        boundary: [
          ZonePolygon(
            outer: [
              LatLng(-34.55, west),
              LatLng(-34.55, east),
              LatLng(-34.56, east),
              LatLng(-34.56, west),
            ],
          ),
        ],
      );
    }

    final cells = [cell(0, 80), cell(1, 60), cell(2, 100)];

    test('joins the cells of a surface into one outline', () {
      final joined = ApproachOutline.joined([testZone('other'), ...cells]);

      expect(joined.map((zone) => zone.id), ['other', 'approach_SABE_13']);
      final surface = joined.last;
      expect(surface.lowerLimitMetersAgl, 60);
      expect(surface.boundary, hasLength(1));
      // The two inner edges are gone. Their four ends stay on the outline.
      expect(surface.boundary!.single.outer, hasLength(8));
      for (final cell in cells) {
        expect(surface.boundary!.single.contains(cell.center), isTrue);
      }
    });

    test('covers the same ground as the cells in the bundled zones', () async {
      final zones = FlightRulesRepository.fromZoneData(
        await const BundledZonesApiClient().fetchZones(),
      ).zones;
      final parts =
          zones.where((zone) => zone.id.startsWith('approach_')).toList();
      final joined = ApproachOutline.joined(zones);
      final surfaces = {
        for (final zone in joined)
          if (zone.id.startsWith('approach_')) zone.id: zone,
      };

      expect(parts, isNotEmpty);
      expect(joined.length - surfaces.length, zones.length - parts.length);
      for (final part in parts) {
        final surface = surfaces[ApproachOutline.surfaceIdOf(part.id)]!;
        for (final polygon in part.boundary!) {
          final corners = polygon.outer;
          final middle = LatLng(
            corners.map((c) => c.latitude).reduce((a, b) => a + b) /
                corners.length,
            corners.map((c) => c.longitude).reduce((a, b) => a + b) /
                corners.length,
          );
          // The map fills the rings with the even-odd rule.
          final ringsAround =
              surface.boundary!.where((ring) => ring.contains(middle)).length;
          expect(ringsAround.isOdd, isTrue, reason: part.id);
        }
      }
    });

    test('highlights only the cell that decides the answer', () {
      final styles = MapZoneOverlayBuilder.circles(
        MapState(
          zones: cells,
          selectedPoint: cells.first.center,
        ).withAssessment(
          testAssessment(VerdictStatus.blocked, zones: [cells.first]),
          heightAdvice: null,
        ),
        visibleBounds: null,
        zoom: 13,
        isDark: false,
      );

      expect(
        {for (final style in styles) style.id: style.emphasis},
        {
          'approach_SABE_13': ZoneEmphasis.normal,
          'approach_SABE_13_80': ZoneEmphasis.strong,
        },
      );
    });
  });
}
