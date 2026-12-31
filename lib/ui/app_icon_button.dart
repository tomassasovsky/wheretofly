import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:where_to_fly/theme/app_palette.dart';
import 'package:where_to_fly/theme/app_tokens.dart';
import 'package:where_to_fly/ui/app_pressable.dart';

/// Icon without a label. [label] is read by screen readers and shown as a
/// tooltip would be on a pointer device.
class AppIconButton extends StatelessWidget {
  const AppIconButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.filled = false,
    this.size = AppSize.minTapTarget,
    this.iconSize = 21,
    this.color,
    this.selected,
    super.key,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  /// Draws a quiet round background.
  final bool filled;
  final double size;
  final double iconSize;
  final Color? color;
  final bool? selected;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final enabled = onPressed != null;
    return AppPressable(
      onPressed: onPressed,
      semanticLabel: label,
      selected: selected,
      radius: size / 2,
      child: SizedBox.square(
        dimension: size,
        child: Center(
          child: Container(
            width: filled ? 32 : null,
            height: filled ? 32 : null,
            alignment: filled ? Alignment.center : null,
            decoration: filled
                ? BoxDecoration(color: palette.muted, shape: BoxShape.circle)
                : null,
            child: Icon(
              icon,
              size: filled ? 16 : iconSize,
              color: enabled ? color ?? palette.ink : palette.tertiary,
            ),
          ),
        ),
      ),
    );
  }
}
