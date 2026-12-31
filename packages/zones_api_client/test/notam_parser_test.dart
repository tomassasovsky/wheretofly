import 'dart:io';

import 'package:test/test.dart';
import 'package:zones_api_client/src/geo.dart';
import 'package:zones_api_client/zones_api_client.dart';

String _row(String text) => '''
<tr><td id="place"><p>A1/2026</p><p>AVISOS FIR EZEIZA</p></td>
<td id="info"><p>Desde: 2026-03-23 10:00:00</p>
<p>Hasta: 2026-06-20 23:00:00   </p><p>$text</p></td></tr>''';

void main() {
  group(NotamParser, () {
    group('with a page from ANAC', () {
      late NotamParseResult result;

      setUp(() {
        final page = File('test/fixtures/notam_ef_sample.html');
        result = NotamParser.parse(page.readAsStringSync());
      });

      ZoneData zone(String id) => result.zones.singleWhere((z) => z.id == id);

      test('lists the notices that name no area', () {
        expect(result.withoutArea, ['A1980/2026', 'A1935/2026']);
      });

      test('draws a path with its width', () {
        final path = zone('notam_A1009_2026');
        final ring = path.boundary!.first.first;
        // 1,000 m wide, so 500 m from the first point of the path.
        final start = [
          -(60 + 43 / 60 + 27 / 3600),
          -(32 + 54 / 60 + 31 / 3600),
        ];
        final nearest = ring
            .map((p) => Geo.distanceMeters(start, p))
            .reduce((a, b) => a < b ? a : b);
        expect(nearest, closeTo(500, 5));
        expect(path.upperLimitMetersAgl, closeTo(121.92, 0.001));
        expect(path.lowerLimitMetersAgl, isNull);
      });

      test('draws a circle, with flight levels above sea level', () {
        final circle = zone('notam_A1177_2026');
        expect(circle.radiusMeters, 3 * 1852);
        expect(circle.boundary, isNull);
        expect(circle.upperLimitMetersMsl, closeTo(3657.6, 0.001));
        expect(circle.details, contains('PJE SE REALIZARA'));
      });

      test('reads the validity as UTC', () {
        final path = zone('notam_A1009_2026');
        expect(path.activeFrom, DateTime.utc(2026, 3, 23, 10));
        expect(path.activeTo, DateTime.utc(2026, 6, 20, 23));
      });
    });

    test('draws an area with three corners or more', () {
      final result = NotamParser.parse(
        _row(
          'AREA COORD GEO 340000S/0580000W 340000S/0581000W '
          '341000S/0581000W GND/1500FT AGL',
        ),
      );
      expect(result.zones.single.boundary!.single.single, hasLength(3));
      expect(result.zones.single.upperLimitMetersAgl, closeTo(457.2, 0.001));
    });

    test('counts a height without a reference from sea level', () {
      final result = NotamParser.parse(
        _row('PJE COORD GEO 340000S/0580000W RDO 2KM F) SFC G) 5000FT'),
      );
      expect(result.zones.single.radiusMeters, 2000);
      expect(result.zones.single.upperLimitMetersMsl, closeTo(1524, 0.001));
    });
  });
}
