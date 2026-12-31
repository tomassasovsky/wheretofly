import 'package:flight_rules_repository/flight_rules_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:where_to_fly/map/verdict_summary.dart';

import 'helpers/test_zones.dart';

void main() {
  group(VerdictSummary, () {
    test('names a zone that no permit covers before a smaller one', () {
      final closed = testZone(
        'closed',
        category: ZoneCategory.prohibited,
        permits: const {},
        radiusMeters: 9000,
      );
      final small = testZone('small', radiusMeters: 500);
      final summary = VerdictSummary.of(
        testAssessment(VerdictStatus.blocked, zones: [small, closed]),
      );

      expect(summary.cause, VerdictCause.zoneNotCovered);
      expect(summary.decidingZone, closed);
      expect(summary.notCovered, [closed, small]);
    });

    test('separates the zones the permit covers', () {
      final covered =
          testZone('covered', permits: PermissionLevel.values.toSet());
      final notCovered = testZone('not_covered');
      final summary = VerdictSummary.of(
        testAssessment(VerdictStatus.blocked, zones: [covered, notCovered]),
      );

      expect(summary.covered, [covered]);
      expect(summary.notCovered, [notCovered]);
    });

    test('blames the type of flight when no zone is in the way', () {
      final summary = VerdictSummary.of(
        testAssessment(
          VerdictStatus.blocked,
          modality: FlightModality.bvlosFpv,
          modalityAllowed: false,
        ),
      );

      expect(summary.cause, VerdictCause.modalityNotCovered);
      expect(summary.decidingZone, isNull);
      expect(summary.authorities, [ZoneAuthority.anac]);
    });

    test('keeps unread NOTAMs as a secondary reason', () {
      final summary = VerdictSummary.of(
        testAssessment(
          VerdictStatus.allowed,
          reasons: const [VerdictReason.notamsNotChecked],
        ),
      );

      expect(summary.cause, VerdictCause.clear);
      expect(summary.secondaryReasons, [VerdictReason.notamsNotChecked]);
    });

    test('tells missing data from old data', () {
      expect(
        VerdictSummary.of(
          testAssessment(
            VerdictStatus.uncertain,
            reasons: const [VerdictReason.zoneDataUnavailable],
          ),
        ).cause,
        VerdictCause.dataUnavailable,
      );
      expect(
        VerdictSummary.of(
          testAssessment(
            VerdictStatus.uncertain,
            reasons: const [VerdictReason.zoneDataOutdated],
          ),
        ).cause,
        VerdictCause.dataOutdated,
      );
    });

    test('keeps the unknown ground height as a second reason', () {
      final summary = VerdictSummary.of(
        testAssessment(
          VerdictStatus.allowed,
          reasons: const [VerdictReason.mslGroundElevationUnknown],
        ),
      );

      expect(summary.cause, VerdictCause.clear);
      expect(
        summary.secondaryReasons,
        [VerdictReason.mslGroundElevationUnknown],
      );
    });

    test('points out the lowest zone above a clear point', () {
      final low = testZone('low', fromMetersAgl: 300);
      final high = testZone('high', fromMetersAgl: 900);
      final summary = VerdictSummary.of(
        testAssessment(VerdictStatus.allowed, skipped: [high, low]),
      );

      expect(summary.zoneAbove, low);
    });

    test('does not point out a zone above when a height is not known', () {
      final summary = VerdictSummary.of(
        testAssessment(
          VerdictStatus.allowed,
          skipped: [
            testZone('low', fromMetersAgl: 300),
            testZone('msl', fromMetersMsl: 900),
          ],
        ),
      );

      expect(summary.zoneAbove, isNull);
    });
  });
}
