import 'package:cupertino_ui/cupertino_ui.dart';

/// Spacing steps, in logical pixels.
abstract final class AppSpacing {
  static const xxs = 4.0;
  static const xs = 8.0;
  static const sm = 12.0;
  static const md = 16.0;
  static const lg = 20.0;
  static const xl = 24.0;
  static const xxl = 32.0;
}

/// Corner radii. Corners are drawn as superellipses.
abstract final class AppRadius {
  static const sm = 12.0;
  static const md = 16.0;
  static const lg = 22.0;
  static const xl = 28.0;

  static BorderRadius all(double radius) => BorderRadius.circular(radius);
}

/// Sizes shared by several components.
abstract final class AppSize {
  /// Smallest side of anything that can be tapped.
  static const minTapTarget = 44.0;

  /// Round controls that float over the map.
  static const mapControl = 48.0;

  static const buttonHeight = 52.0;

  /// Widest a column of text or a form gets on a large screen.
  static const readableWidth = 640.0;

  /// From this width on, the answer panel sits beside the map.
  static const wideLayout = 700.0;
}

/// Durations and curves. Every duration is zero with reduced motion.
abstract final class AppMotion {
  static const quick = Duration(milliseconds: 160);
  static const standard = Duration(milliseconds: 280);
  static const camera = Duration(milliseconds: 450);

  static const Curve curve = Curves.easeOutCubic;

  static bool isReduced(BuildContext context) =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  static Duration of(BuildContext context, Duration duration) =>
      isReduced(context) ? Duration.zero : duration;
}
