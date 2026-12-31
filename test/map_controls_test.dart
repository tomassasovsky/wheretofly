import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:where_to_fly/l10n/gen/app_localizations_en.dart';
import 'package:where_to_fly/map/map_layout.dart';
import 'package:where_to_fly/map/view/widgets/map_controls.dart';

import 'helpers/pump_app.dart';

void main() {
  final l10n = AppLocalizationsEn();

  Future<void> pumpControls(WidgetTester tester, double room) {
    return tester.pumpApp(
      Center(
        child: MapControls(
          room: room,
          legendOpen: false,
          locating: false,
          onToggleLegend: () {},
          onZoomIn: () {},
          onZoomOut: () {},
          onLocate: () {},
        ),
      ),
    );
  }

  group('MapControls', () {
    testWidgets('shows every button when there is room', (tester) async {
      await pumpControls(tester, 400);
      for (final label in [
        l10n.mapLegend,
        l10n.zoomIn,
        l10n.zoomOut,
        l10n.locateMe,
      ]) {
        expect(find.bySemanticsLabel(label), findsOneWidget);
      }
    });

    testWidgets('leaves out the zoom buttons first', (tester) async {
      await pumpControls(tester, 150);
      expect(find.bySemanticsLabel(l10n.zoomIn), findsNothing);
      expect(find.bySemanticsLabel(l10n.locateMe), findsOneWidget);
      expect(find.bySemanticsLabel(l10n.mapLegend), findsOneWidget);
    });

    testWidgets('keeps the legend when only one button fits', (tester) async {
      await pumpControls(tester, 60);
      expect(find.bySemanticsLabel(l10n.locateMe), findsNothing);
      expect(find.bySemanticsLabel(l10n.mapLegend), findsOneWidget);
    });
  });

  testWidgets('the space for the search bar grows with the text', (
    tester,
  ) async {
    late double inset;
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(textScaler: TextScaler.linear(3)),
        child: Builder(
          builder: (context) {
            inset = MapLayout.topInset(context);
            return const SizedBox();
          },
        ),
      ),
    );
    expect(inset, greaterThan(MapLayout.topOverlayInset));
  });
}
