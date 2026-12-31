import 'package:flutter/widgets.dart';

/// Colour behind the map while its tiles load, close to the tiles themselves.
abstract final class MapTheme {
  static const lightPlaceholder = Color(0xFFE9ECEF);
  static const darkPlaceholder = Color(0xFF15181D);

  static Color placeholderFor(Brightness brightness) =>
      brightness == Brightness.dark ? darkPlaceholder : lightPlaceholder;
}
