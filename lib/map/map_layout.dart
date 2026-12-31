import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:where_to_fly/theme/app_tokens.dart';

/// Positions of the controls that float over the map.
abstract final class MapLayout {
  /// Space between the edge of the screen and the controls.
  static const margin = 12.0;

  /// Clears the search bar, at the default text size.
  static const topOverlayInset = 76.0;

  /// Most of the height that the sheet can take before it is opened, so part
  /// of the map stays in view.
  static const closedSheetShare = 0.66;

  /// Largest text over the map. Beyond this the search bar, the messages and
  /// the map key would cover the map. The sheet, the search results and every
  /// other screen follow the text size of the phone without this limit.
  static const maxOverlayTextScale = 1.6;

  /// Height of the sheet while no point is selected, roughly. Used only to
  /// choose how far the map can zoom out.
  static const restingSheetHeight = 230.0;

  /// Width of the panel beside the map on a wide screen.
  static const sidePanelWidth = 380.0;

  static bool isWide(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= AppSize.wideLayout;

  /// Clears the search bar, which grows with the text size.
  static double topInset(BuildContext context) {
    final barHeight = MediaQuery.textScalerOf(context)
            .clamp(maxScaleFactor: maxOverlayTextScale)
            .scale(22) +
        26;
    return topOverlayInset + math.max(0, barHeight - AppSize.mapControl);
  }

  /// Space on the right of the messages. With large text they are tall enough
  /// to reach the map buttons, so they stay beside them.
  static double messagesInset(BuildContext context) =>
      MediaQuery.textScalerOf(context).scale(10) > 12
          ? AppSize.mapControl + AppSpacing.xs
          : 0;

  /// Part of the map that is covered while no point is selected.
  static EdgeInsets restingPadding(BuildContext context) {
    final safe = MediaQuery.paddingOf(context);
    if (isWide(context)) {
      return EdgeInsets.fromLTRB(
        safe.left + sidePanelWidth + margin * 2,
        safe.top + margin,
        safe.right + margin,
        safe.bottom + margin,
      );
    }
    return EdgeInsets.fromLTRB(
      margin,
      safe.top + topInset(context),
      margin,
      safe.bottom + restingSheetHeight,
    );
  }
}
