import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:where_to_fly/l10n/gen/app_localizations.dart';
import 'package:where_to_fly/l10n/localizations_delegates.dart';

/// App around [child], in English unless [locale] says otherwise.
Widget testApp(
  Widget child, {
  Locale? locale,
  Brightness brightness = Brightness.light,
}) {
  return CupertinoApp(
    theme: CupertinoThemeData(brightness: brightness),
    locale: locale,
    localizationsDelegates: appLocalizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: child,
  );
}

/// App with [router].
Widget testRouterApp(RouterConfig<Object> router) {
  return CupertinoApp.router(
    localizationsDelegates: appLocalizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    routerConfig: router,
  );
}

extension PumpApp on WidgetTester {
  Future<void> pumpApp(
    Widget child, {
    Locale? locale,
    Brightness brightness = Brightness.light,
  }) {
    return pumpWidget(testApp(child, locale: locale, brightness: brightness));
  }

  /// Makes the screen [size] logical pixels until the test ends.
  void useScreen(Size size) {
    view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(view.reset);
  }
}
