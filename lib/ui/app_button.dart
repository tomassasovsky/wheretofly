import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:where_to_fly/theme/app_palette.dart';
import 'package:where_to_fly/theme/app_text.dart';
import 'package:where_to_fly/theme/app_tokens.dart';
import 'package:where_to_fly/ui/app_pressable.dart';

enum AppButtonStyle {
  /// The main action of a screen. At most one per screen.
  primary,

  /// Any other action.
  secondary,

  /// An action that removes something or ends the session.
  destructive,

  /// Text only.
  plain,
}

/// Labelled button. The label wraps instead of being cut with large text.
class AppButton extends StatelessWidget {
  const AppButton({
    required this.label,
    required this.onPressed,
    this.icon,
    this.style = AppButtonStyle.primary,
    this.loading = false,
    this.expand = true,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final AppButtonStyle style;

  /// Replaces the icon with a spinner and disables the button.
  final bool loading;

  /// Fills the available width.
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final enabled = onPressed != null && !loading;
    final (background, foreground) = switch (style) {
      AppButtonStyle.primary => (palette.ink, palette.onInk),
      AppButtonStyle.secondary => (palette.muted, palette.ink),
      AppButtonStyle.destructive => (
          palette.muted,
          palette.tone(AppTone.critical).foreground,
        ),
      AppButtonStyle.plain => (null, palette.ink),
    };
    final color = enabled || loading ? foreground : palette.tertiary;

    return AppPressable(
      onPressed: enabled ? onPressed : null,
      child: Container(
        constraints: BoxConstraints(
          minHeight: style == AppButtonStyle.plain
              ? AppSize.minTapTarget
              : AppSize.buttonHeight,
        ),
        width: expand ? double.infinity : null,
        padding: EdgeInsets.symmetric(
          horizontal:
              style == AppButtonStyle.plain ? AppSpacing.xs : AppSpacing.lg,
          vertical: AppSpacing.xs,
        ),
        decoration: background == null
            ? null
            : ShapeDecoration(
                color: enabled || loading ? background : palette.muted,
                shape: RoundedSuperellipseBorder(
                  borderRadius: AppRadius.all(AppRadius.md),
                ),
              ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (loading) ...[
              CupertinoActivityIndicator(color: color, radius: 9),
              const SizedBox(width: AppSpacing.xs),
            ] else if (icon != null) ...[
              Icon(icon, size: 19, color: color),
              const SizedBox(width: AppSpacing.xs),
            ],
            Flexible(
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: context.text.headline.copyWith(color: color),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
