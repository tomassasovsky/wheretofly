import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:where_to_fly/theme/app_palette.dart';
import 'package:where_to_fly/theme/app_text.dart';
import 'package:where_to_fly/theme/app_tokens.dart';

/// Icon for each [AppTone], so a tone is never shown by colour alone.
IconData appToneIcon(AppTone tone) {
  return switch (tone) {
    AppTone.neutral => CupertinoIcons.info_circle_fill,
    AppTone.positive => CupertinoIcons.checkmark_circle_fill,
    AppTone.caution => CupertinoIcons.exclamationmark_triangle_fill,
    AppTone.critical => CupertinoIcons.exclamationmark_octagon_fill,
    AppTone.uncertain => CupertinoIcons.question_circle_fill,
  };
}

/// Message inside the content of a page.
class AppNotice extends StatelessWidget {
  const AppNotice({
    required this.message,
    this.title,
    this.tone = AppTone.neutral,
    this.icon,
    this.action,
    super.key,
  });

  final String? title;
  final String message;
  final AppTone tone;
  final IconData? icon;

  /// Shown below the message.
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final colors = context.palette.tone(tone);
    final text = context.text;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: ShapeDecoration(
        color: colors.tint,
        shape: RoundedSuperellipseBorder(
          borderRadius: AppRadius.all(AppRadius.md),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: Icon(
              icon ?? appToneIcon(tone),
              size: 18,
              color: colors.foreground,
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (title case final title?)
                  Text(
                    title,
                    style:
                        text.calloutStrong.copyWith(color: colors.foreground),
                  ),
                Text(
                  message,
                  style: text.callout.copyWith(
                    color: title == null ? colors.foreground : null,
                  ),
                ),
                if (action case final action?) action,
              ],
            ),
          ),
        ],
      ),
    );
  }
}
