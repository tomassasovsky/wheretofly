import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:where_to_fly/l10n/gen/app_localizations.dart';
import 'package:where_to_fly/map/view/widgets/zone_stale_banner.dart';

import 'helpers/pump_app.dart';

void main() {
  group(ZoneStaleBanner, () {
    Future<AppLocalizations> pumpBanner(
      WidgetTester tester,
      DateTime? date,
    ) async {
      await tester.pumpApp(Center(child: ZoneStaleBanner(zonesDate: date)));
      return AppLocalizations.of(tester.element(find.byType(ZoneStaleBanner)));
    }

    testWidgets('shows when the zones were last checked', (tester) async {
      final date = DateTime(2026, 6, 2);
      final l10n = await pumpBanner(tester, date);
      expect(find.text(l10n.staleTitle(date)), findsOneWidget);
      expect(find.text(l10n.zoneFeedStale(date)), findsNothing);

      await tester.tap(find.text(l10n.staleTitle(date)));
      await tester.pumpAndSettle();
      expect(find.text(l10n.zoneFeedStale(date)), findsOneWidget);
    });

    testWidgets('says so when the date is unknown', (tester) async {
      final l10n = await pumpBanner(tester, null);
      expect(find.text(l10n.staleTitleUnknown), findsOneWidget);
    });
  });
}
