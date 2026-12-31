import 'package:where_to_fly/ui/ui.dart';

/// Row of the sheet over the map: icon, a strong line and a supporting one.
class SheetRow extends StatelessWidget {
  const SheetRow({
    required this.icon,
    required this.title,
    this.subtitle,
    this.iconColor,
    this.trailing,
    this.onPressed,
    super.key,
  });

  final IconData icon;
  final Color? iconColor;
  final String title;
  final String? subtitle;
  final Widget? trailing;

  /// Opens another view. Shows a chevron when set.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = context.text;
    final content = Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: 10,
      ),
      child: Row(
        children: [
          Icon(icon, size: 20, color: iconColor ?? palette.ink),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: text.calloutStrong.tabular),
                if (subtitle case final subtitle?)
                  Text(subtitle, style: text.footnote),
              ],
            ),
          ),
          if (trailing case final trailing?) ...[
            const SizedBox(width: AppSpacing.sm),
            trailing,
          ],
          if (onPressed != null) ...[
            const SizedBox(width: AppSpacing.sm),
            Icon(
              CupertinoIcons.chevron_forward,
              size: 15,
              color: palette.secondary,
            ),
          ],
        ],
      ),
    );
    if (onPressed == null) return MergeSemantics(child: content);
    return AppPressable(
      onPressed: onPressed,
      effect: AppPressEffect.highlight,
      radius: AppRadius.sm,
      child: content,
    );
  }
}

/// Hairline between rows of the sheet, inset on both sides.
class SheetDivider extends StatelessWidget {
  const SheetDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: AppDivider(),
    );
  }
}
