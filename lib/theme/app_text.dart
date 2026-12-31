import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:where_to_fly/theme/app_palette.dart';

/// Text styles, in the system font. Sizes follow the device text setting.
@immutable
class AppText {
  const AppText._(this._palette);

  factory AppText.of(BuildContext context) => AppText._(AppPalette.of(context));

  final AppPalette _palette;

  static const _display = 'CupertinoSystemDisplay';
  static const _text = 'CupertinoSystemText';

  TextStyle _style(
    double size, {
    required double height,
    FontWeight weight = FontWeight.w400,
    double tracking = 0,
    Color? color,
  }) {
    return TextStyle(
      inherit: false,
      fontFamily: size >= 20 ? _display : _text,
      fontSize: size,
      height: height / size,
      fontWeight: weight,
      letterSpacing: tracking,
      color: color ?? _palette.ink,
      decoration: TextDecoration.none,
      textBaseline: TextBaseline.alphabetic,
    );
  }

  /// Title at the top of a page.
  TextStyle get largeTitle =>
      _style(32, height: 38, weight: FontWeight.w700, tracking: -0.6);

  /// The answer to "can I fly here".
  TextStyle get verdict =>
      _style(26, height: 30, weight: FontWeight.w700, tracking: -0.5);

  TextStyle get title =>
      _style(20, height: 25, weight: FontWeight.w600, tracking: -0.3);

  TextStyle get headline =>
      _style(17, height: 22, weight: FontWeight.w600, tracking: -0.4);

  TextStyle get body => _style(17, height: 23, tracking: -0.4);

  TextStyle get callout => _style(15, height: 20, tracking: -0.2);

  TextStyle get calloutStrong =>
      _style(15, height: 20, weight: FontWeight.w600, tracking: -0.2);

  TextStyle get footnote =>
      _style(13, height: 18, tracking: -0.05, color: _palette.secondary);

  TextStyle get footnoteStrong => _style(
        13,
        height: 18,
        weight: FontWeight.w600,
        tracking: -0.05,
        color: _palette.secondary,
      );

  /// Smallest text in the app.
  TextStyle get caption => _style(12, height: 16, color: _palette.secondary);
}

/// Digits of equal width, so changing numbers do not shift the text.
extension TabularFigures on TextStyle {
  TextStyle get tabular =>
      copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
}

extension AppTextContext on BuildContext {
  AppText get text => AppText.of(this);
}
