import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:where_to_fly/map/map_layout.dart';

void main() {
  group('MapLayout', () {
    test('overlay insets match layout constants', () {
      expect(MapLayout.topOverlayInset, 76.0);
    });

    Future<EdgeInsets> restingPadding(WidgetTester tester, Size size) async {
      late EdgeInsets padding;
      await tester.pumpWidget(
        MediaQuery(
          data: MediaQueryData(
            size: size,
            padding: const EdgeInsets.only(top: 50, bottom: 34),
          ),
          child: Builder(
            builder: (context) {
              padding = MapLayout.restingPadding(context);
              return const SizedBox();
            },
          ),
        ),
      );
      return padding;
    }

    testWidgets('leaves room for the sheet at the bottom of a phone', (
      tester,
    ) async {
      final padding = await restingPadding(tester, const Size(390, 844));
      expect(padding.bottom, 34 + MapLayout.restingSheetHeight);
      expect(padding.top, 50 + MapLayout.topOverlayInset);
    });

    testWidgets('leaves room for the panel beside a wide map', (tester) async {
      final padding = await restingPadding(tester, const Size(1100, 800));
      expect(padding.left, MapLayout.sidePanelWidth + MapLayout.margin * 2);
      expect(padding.bottom, 34 + MapLayout.margin);
    });
  });
}
