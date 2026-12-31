import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flight_rules_repository/flight_rules_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:settings_repository/settings_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:storage/storage.dart';
import 'package:where_to_fly/app/router/app_routes.dart';
import 'package:where_to_fly/app/router/root_navigator_key.dart';
import 'package:where_to_fly/l10n/gen/app_localizations.dart';
import 'package:where_to_fly/l10n/localizations_delegates.dart';
import 'package:where_to_fly/settings/settings_cubit.dart';
import 'package:where_to_fly/zone_sync/zone_sync_service.dart';

import 'helpers/pump_helpers.dart';

class _MockZoneSyncService extends Mock implements ZoneSyncService {}

void main() {
  late SettingsCubit settingsCubit;
  late _MockZoneSyncService zoneSyncService;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final repository = SettingsRepository(
      Storage(await SharedPreferences.getInstance()),
    );
    settingsCubit = SettingsCubit(repository);
    zoneSyncService = _MockZoneSyncService();
  });

  Future<void> pumpSettingsPage(WidgetTester tester) async {
    await tester.pumpWidget(
      MultiRepositoryProvider(
        providers: [
          RepositoryProvider<FlightRulesRepository>.value(
            value: FlightRulesRepository.fromZoneData(const []),
          ),
          RepositoryProvider<ZoneSyncService>.value(value: zoneSyncService),
        ],
        child: BlocProvider.value(
          value: settingsCubit,
          child: CupertinoApp.router(
            localizationsDelegates: appLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            routerConfig: GoRouter(
              navigatorKey: rootNavigatorKey,
              initialLocation: const SettingsRoute().location,
              routes: $appRoutes,
            ),
          ),
        ),
      ),
    );
    await pumpRouterFrames(tester);
  }

  testWidgets('shows theme and language controls', (tester) async {
    await pumpSettingsPage(tester);

    // The large title and the one in the bar, which shows after scrolling.
    expect(find.text('Settings'), findsNWidgets(2));
    expect(find.text('Appearance'), findsOneWidget);
    expect(find.text('Language'), findsOneWidget);
    expect(find.text('System'), findsNWidgets(2));
  });

  testWidgets('hides log in while map-only mode', (tester) async {
    await pumpSettingsPage(tester);

    expect(find.text('Log in'), findsNothing);
    expect(find.text('Account'), findsNothing);
  });

  testWidgets('shows permits and resources entry', (tester) async {
    await pumpSettingsPage(tester);

    expect(find.text('Permits and resources'), findsOneWidget);
    expect(
      find.text('Permits, guides, and official links'),
      findsOneWidget,
    );
  });

  testWidgets('shows sponsor me button', (tester) async {
    await pumpSettingsPage(tester);

    await tester.scrollUntilVisible(find.text('Sponsor me'), 200);
    expect(find.text('Sponsor me'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Support development on Cafecito.'),
      200,
    );
    expect(find.text('Support development on Cafecito.'), findsOneWidget);
  });

  testWidgets('changes the appearance', (tester) async {
    await pumpSettingsPage(tester);

    await tester.tap(find.text('Appearance'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();

    expect(settingsCubit.state.themeMode, AppThemeMode.dark);
    expect(find.text('Dark'), findsOneWidget);
  });

  testWidgets('changes the language', (tester) async {
    await pumpSettingsPage(tester);

    await tester.tap(find.text('Language'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Español'));
    await tester.pumpAndSettle();

    expect(settingsCubit.state.locale?.languageCode, 'es');
  });
}
