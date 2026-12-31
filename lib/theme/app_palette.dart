import 'package:cupertino_ui/cupertino_ui.dart';

/// Meaning of a coloured element. Colour is reserved for these meanings; every
/// other element in the app is drawn in neutral ink.
enum AppTone { neutral, positive, caution, critical, uncertain }

/// Colours for one [AppTone].
@immutable
class AppToneColors {
  const AppToneColors({
    required this.solid,
    required this.onSolid,
    required this.foreground,
    required this.tint,
  });

  /// Filled background for the strongest emphasis.
  final Color solid;

  /// Text and icons on [solid].
  final Color onSolid;

  /// Text and icons on [tint] or on a surface.
  final Color foreground;

  /// Quiet background behind [foreground].
  final Color tint;
}

/// App colours for one brightness. Read with `AppPalette.of(context)`.
@immutable
// The tones are a map, which an enum with a const constructor cannot hold
// without naming every colour twice.
// ignore: use_enums
class AppPalette {
  const AppPalette._({
    required this.brightness,
    required this.background,
    required this.surface,
    required this.muted,
    required this.pressed,
    required this.ink,
    required this.onInk,
    required this.secondary,
    required this.tertiary,
    required this.separator,
    required this.controlBorder,
    required this.shadow,
    required this.glassOpacity,
    required Map<AppTone, AppToneColors> tones,
  }) : _tones = tones;

  final Brightness brightness;

  /// Behind grouped content.
  final Color background;

  /// Groups, sheets and floating panels.
  final Color surface;

  /// Fields, quiet buttons and unselected chips.
  final Color muted;

  /// Background of a row while it is pressed.
  final Color pressed;

  /// Primary text, icons and filled buttons.
  final Color ink;

  /// Text and icons on [ink].
  final Color onInk;

  /// Supporting text.
  final Color secondary;

  /// Least important text that still has to be read.
  final Color tertiary;

  /// Hairlines between rows. Decorative.
  final Color separator;

  /// Outline that is needed to see a control (3:1 against surfaces).
  final Color controlBorder;

  final Color shadow;

  /// Opacity of floating panels over the map. 1 with high contrast.
  final double glassOpacity;

  final Map<AppTone, AppToneColors> _tones;

  AppToneColors tone(AppTone tone) => _tones[tone]!;

  bool get isDark => brightness == Brightness.dark;

  static AppPalette of(BuildContext context) => resolve(
        CupertinoTheme.brightnessOf(context),
        highContrast: MediaQuery.maybeHighContrastOf(context) ?? false,
      );

  static AppPalette resolve(
    Brightness brightness, {
    bool highContrast = false,
  }) {
    return switch ((brightness, highContrast)) {
      (Brightness.light, false) => light,
      (Brightness.light, true) => lightHighContrast,
      (Brightness.dark, false) => dark,
      (Brightness.dark, true) => darkHighContrast,
    };
  }

  static const _positiveSolid = Color(0xFF0F7A43);
  static const _cautionSolid = Color(0xFFF5B83D);
  static const _criticalSolid = Color(0xFFB91C22);
  static const _uncertainSolid = Color(0xFF3B4A63);
  static const _white = Color(0xFFFFFFFF);
  static const _cautionInk = Color(0xFF1A1200);

  static const _lightTones = {
    AppTone.neutral: AppToneColors(
      solid: Color(0xFF0E1116),
      onSolid: _white,
      foreground: Color(0xFF4A515B),
      tint: Color(0xFFECEEF0),
    ),
    AppTone.positive: AppToneColors(
      solid: _positiveSolid,
      onSolid: _white,
      foreground: Color(0xFF0B6B3A),
      tint: Color(0xFFE3F3E9),
    ),
    AppTone.caution: AppToneColors(
      solid: _cautionSolid,
      onSolid: _cautionInk,
      foreground: Color(0xFF8A4B00),
      tint: Color(0xFFFCEFD8),
    ),
    AppTone.critical: AppToneColors(
      solid: _criticalSolid,
      onSolid: _white,
      foreground: Color(0xFFB3191F),
      tint: Color(0xFFFBE6E5),
    ),
    AppTone.uncertain: AppToneColors(
      solid: _uncertainSolid,
      onSolid: _white,
      foreground: Color(0xFF35507A),
      tint: Color(0xFFE6ECF6),
    ),
  };

  static const _darkTones = {
    AppTone.neutral: AppToneColors(
      solid: Color(0xFFF5F6F7),
      onSolid: Color(0xFF0B0D10),
      foreground: Color(0xFFB4BAC3),
      tint: Color(0xFF20242A),
    ),
    AppTone.positive: AppToneColors(
      solid: _positiveSolid,
      onSolid: _white,
      foreground: Color(0xFF5FD38D),
      tint: Color(0xFF12301F),
    ),
    AppTone.caution: AppToneColors(
      solid: _cautionSolid,
      onSolid: _cautionInk,
      foreground: Color(0xFFFFC35A),
      tint: Color(0xFF35270D),
    ),
    AppTone.critical: AppToneColors(
      solid: _criticalSolid,
      onSolid: _white,
      foreground: Color(0xFFFF8A85),
      tint: Color(0xFF3B1617),
    ),
    AppTone.uncertain: AppToneColors(
      solid: _uncertainSolid,
      onSolid: _white,
      foreground: Color(0xFFA9C0EA),
      tint: Color(0xFF1B2536),
    ),
  };

  static const light = AppPalette._(
    brightness: Brightness.light,
    background: Color(0xFFF3F4F5),
    surface: _white,
    muted: Color(0xFFECEEF0),
    pressed: Color(0xFFE4E7EA),
    ink: Color(0xFF0E1116),
    onInk: _white,
    secondary: Color(0xFF4A515B),
    tertiary: Color(0xFF636A75),
    separator: Color(0xFFD9DCE0),
    controlBorder: Color(0xFF858C96),
    shadow: Color(0x1F0E1116),
    glassOpacity: 0.92,
    tones: _lightTones,
  );

  static const lightHighContrast = AppPalette._(
    brightness: Brightness.light,
    background: Color(0xFFF3F4F5),
    surface: _white,
    muted: Color(0xFFE4E7EA),
    pressed: Color(0xFFD9DCE0),
    ink: Color(0xFF000000),
    onInk: _white,
    secondary: Color(0xFF2B3038),
    tertiary: Color(0xFF3F4650),
    separator: Color(0xFF858C96),
    controlBorder: Color(0xFF3F4650),
    shadow: Color(0x1F0E1116),
    glassOpacity: 1,
    tones: _lightTones,
  );

  static const dark = AppPalette._(
    brightness: Brightness.dark,
    background: Color(0xFF0B0D10),
    surface: Color(0xFF15181C),
    muted: Color(0xFF20242A),
    pressed: Color(0xFF2A2F36),
    ink: Color(0xFFF5F6F7),
    onInk: Color(0xFF0B0D10),
    secondary: Color(0xFFB4BAC3),
    tertiary: Color(0xFF8E96A1),
    separator: Color(0xFF2C3138),
    controlBorder: Color(0xFF6B737E),
    shadow: Color(0x66000000),
    glassOpacity: 0.92,
    tones: _darkTones,
  );

  static const darkHighContrast = AppPalette._(
    brightness: Brightness.dark,
    background: Color(0xFF000000),
    surface: Color(0xFF101215),
    muted: Color(0xFF20242A),
    pressed: Color(0xFF2A2F36),
    ink: _white,
    onInk: Color(0xFF000000),
    secondary: Color(0xFFDDE1E6),
    tertiary: Color(0xFFC3C9D1),
    separator: Color(0xFF6B737E),
    controlBorder: Color(0xFFB4BAC3),
    shadow: Color(0x66000000),
    glassOpacity: 1,
    tones: _darkTones,
  );
}

extension AppPaletteContext on BuildContext {
  AppPalette get palette => AppPalette.of(this);
}
