import 'dart:async';

import 'package:flutter/services.dart';
import 'package:where_to_fly/theme/app_palette.dart';

/// Vibration feedback, used only where it confirms something.
abstract final class AppHaptics {
  /// A value or option changed.
  static void selection() => unawaited(HapticFeedback.selectionClick());

  /// A control was pressed.
  static void tap() => unawaited(HapticFeedback.lightImpact());

  /// An answer arrived. Each tone feels different, so the answer can be told
  /// apart without looking.
  static void answer(AppTone tone) {
    unawaited(
      switch (tone) {
        AppTone.positive || AppTone.neutral => HapticFeedback.lightImpact(),
        AppTone.caution || AppTone.uncertain => HapticFeedback.mediumImpact(),
        AppTone.critical => HapticFeedback.heavyImpact(),
      },
    );
  }
}
