import 'dart:ui' show ImageFilter;

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:where_to_fly/theme/app_palette.dart';
import 'package:where_to_fly/theme/app_tokens.dart';

/// Panel that floats over the map or media: blurred background, hairline and
/// one shadow. The background is opaque when high contrast is on.
class AppPanel extends StatelessWidget {
  const AppPanel({
    required this.child,
    this.radius = AppRadius.lg,
    this.borderRadius,
    this.color,
    super.key,
  });

  final Widget child;
  final double radius;

  /// Overrides [radius] when the corners differ.
  final BorderRadius? borderRadius;

  /// Overrides the surface colour.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final corners = borderRadius ?? AppRadius.all(radius);
    final shape = RoundedSuperellipseBorder(borderRadius: corners);
    final fill = color ?? palette.surface;
    final opaque = palette.glassOpacity == 1 || color != null;

    final Widget content = DecoratedBox(
      decoration: ShapeDecoration(
        color: opaque ? fill : fill.withValues(alpha: palette.glassOpacity),
        shape: shape.copyWith(
          side: BorderSide(
            color: palette.separator.withValues(alpha: opaque ? 1 : 0.7),
            width: opaque && color == null ? 1 : 0.5,
          ),
        ),
      ),
      child: child,
    );

    return DecoratedBox(
      decoration: ShapeDecoration(
        shape: shape,
        shadows: [
          BoxShadow(
            color: palette.shadow,
            blurRadius: 24,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRSuperellipse(
        borderRadius: corners,
        // Always in the tree: adding or removing it would rebuild the child,
        // and a text field in it would lose the keyboard.
        child: BackdropFilter.grouped(
          enabled: !opaque,
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: content,
        ),
      ),
    );
  }
}
