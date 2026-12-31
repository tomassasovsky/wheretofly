import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:where_to_fly/l10n/gen/app_localizations.dart';
import 'package:where_to_fly/map/view/widgets/zone_stale_banner.dart';

void main() {
  group(ZoneStaleBanner, () {
    Future<AppLocalizations> pumpBanner(
      WidgetTester tester,
      DateTime? zonesDate,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: ZoneStaleBanner(zonesDate: zonesDate)),
        ),
      );
      return AppLocalizations.of(tester.element(find.byType(ZoneStaleBanner)));
    }

    testWidgets('shows when the zones were last checked', (tester) async {
      final date = DateTime(2026, 6, 2);
      final l10n = await pumpBanner(tester, date);
      expect(find.text(l10n.zoneFeedStale(date)), findsOneWidget);
    });

    testWidgets('says so when the date is unknown', (tester) async {
      final l10n = await pumpBanner(tester, null);
      expect(find.text(l10n.zoneFeedStaleUnknownDate), findsOneWidget);
    });
  });
}
