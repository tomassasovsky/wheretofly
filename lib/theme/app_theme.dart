import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flight_rules_repository/flight_rules_repository.dart';
import 'package:settings_repository/settings_repository.dart';
import 'package:where_to_fly/theme/app_palette.dart';

/// Base theme for Cupertino widgets, built from [AppPalette].
abstract final class AppTheme {
  static CupertinoThemeData data(Brightness brightness) {
    final palette = AppPalette.resolve(brightness);
    return CupertinoThemeData(
      brightness: brightness,
      primaryColor: palette.ink,
      primaryContrastingColor: palette.onInk,
      scaffoldBackgroundColor: palette.background,
      barBackgroundColor: palette.background,
      selectionHandleColor: palette.ink,
      textTheme: CupertinoTextThemeData(
        primaryColor: palette.ink,
        textStyle: TextStyle(
          inherit: false,
          fontFamily: 'CupertinoSystemText',
          fontSize: 17,
          letterSpacing: -0.4,
          color: palette.ink,
          decoration: TextDecoration.none,
        ),
      ),
    );
  }

  /// Resolves the in-app appearance setting against the device setting.
  static Brightness brightnessFor(AppThemeMode mode, Brightness platform) {
    return switch (mode) {
      AppThemeMode.system => platform,
      AppThemeMode.light => Brightness.light,
      AppThemeMode.dark => Brightness.dark,
    };
  }

  /// Colour of a zone on the map and in lists. Green is not used, because green
  /// means "you can fly" in this app.
  static Color zoneColor(
    ZoneCategory category, {
    Brightness brightness = Brightness.light,
  }) {
    final dark = brightness == Brightness.dark;
    return switch (category) {
      ZoneCategory.controlledAirspace =>
        dark ? const Color(0xFF6FA8FF) : const Color(0xFF1F5FD0),
      ZoneCategory.prohibited =>
        dark ? const Color(0xFFFF6B66) : const Color(0xFFC81E1E),
      ZoneCategory.restricted =>
        dark ? const Color(0xFFF27DBB) : const Color(0xFFB0246F),
      ZoneCategory.nationalPark =>
        dark ? const Color(0xFFD9B871) : const Color(0xFF80600F),
      ZoneCategory.sensitiveInfrastructure =>
        dark ? const Color(0xFFB79BFF) : const Color(0xFF6D3BBF),
      ZoneCategory.open =>
        dark ? const Color(0xFFA9B4C2) : const Color(0xFF5B6675),
    };
  }

  /// Icon of a zone, so that categories differ by more than colour.
  static IconData zoneIcon(ZoneCategory category) {
    return switch (category) {
      ZoneCategory.controlledAirspace => CupertinoIcons.airplane,
      ZoneCategory.prohibited => CupertinoIcons.nosign,
      ZoneCategory.restricted => CupertinoIcons.exclamationmark,
      ZoneCategory.nationalPark => CupertinoIcons.tree,
      ZoneCategory.sensitiveInfrastructure => CupertinoIcons.bolt_fill,
      ZoneCategory.open => CupertinoIcons.circle,
    };
  }
}
