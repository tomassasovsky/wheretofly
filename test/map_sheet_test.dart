import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:where_to_fly/map/view/widgets/map_sheet.dart';

import 'helpers/pump_app.dart';

void main() {
  group(MapSheet, () {
    Future<void> pumpSheet(
      WidgetTester tester, {
      required GlobalKey contentKey,
      required double height,
      required bool answer,
      bool reduceMotion = false,
    }) {
      final sheet = MapSheet(
        contentKey: contentKey,
        maxHeight: 500,
        floating: false,
        header: SizedBox(height: height),
        body: const [],
      );
      return tester.pumpApp(
        MediaQuery(
          data: MediaQueryData(disableAnimations: reduceMotion),
          child: Align(
            alignment: Alignment.bottomCenter,
            // Different widgets, like the prompt and the answer of the map.
            child: answer
                ? KeyedSubtree(child: sheet)
                : Builder(builder: (context) => sheet),
          ),
        ),
      );
    }

    double heightOf(WidgetTester tester) =>
        tester.getSize(find.byType(MapSheet)).height;

    testWidgets('grows when another kind of sheet takes its place', (
      tester,
    ) async {
      final key = GlobalKey();
      await pumpSheet(tester, contentKey: key, height: 100, answer: false);
      final before = heightOf(tester);

      await pumpSheet(tester, contentKey: key, height: 300, answer: true);
      expect(heightOf(tester), closeTo(before, 1));
      await tester.pump(const Duration(milliseconds: 80));
      expect(heightOf(tester), greaterThan(before + 1));
      expect(heightOf(tester), lessThan(before + 199));

      await tester.pump(const Duration(seconds: 1));
      expect(heightOf(tester), before + 200);
    });

    testWidgets('changes at once with reduced motion', (tester) async {
      final key = GlobalKey();
      await pumpSheet(
        tester,
        contentKey: key,
        height: 100,
        answer: false,
        reduceMotion: true,
      );
      final before = heightOf(tester);

      await pumpSheet(
        tester,
        contentKey: key,
        height: 300,
        answer: true,
        reduceMotion: true,
      );
      await tester.pump();

      expect(heightOf(tester), before + 200);
    });
  });
}
