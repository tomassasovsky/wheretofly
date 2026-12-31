import 'package:where_to_fly/l10n/gen/app_localizations.dart';
import 'package:where_to_fly/ui/ui.dart';

/// Short message over the map that can be closed.
class MapMessage extends StatelessWidget {
  const MapMessage({
    required this.message,
    this.title,
    this.tone = AppTone.caution,
    this.icon,
    this.actionLabel,
    this.onAction,
    this.onClose,
    super.key,
  });

  final String? title;
  final String message;
  final AppTone tone;
  final IconData? icon;
  final String? actionLabel;
  final VoidCallback? onAction;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final text = context.text;
    final palette = context.palette;
    return AppPanel(
      child: Padding(
        padding: const EdgeInsetsDirectional.only(start: 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 13),
              child: Icon(
                icon ?? appToneIcon(tone),
                size: 18,
                color: palette.tone(tone).foreground,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Semantics(
                liveRegion: true,
                container: true,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (title case final title?)
                        Text(title, style: text.calloutStrong),
                      Text(message, style: text.callout),
                    ],
                  ),
                ),
              ),
            ),
            if (actionLabel case final label?)
              AppButton(
                label: label,
                style: AppButtonStyle.plain,
                expand: false,
                onPressed: onAction,
              ),
            if (onClose != null)
              AppIconButton(
                icon: CupertinoIcons.xmark,
                label: AppLocalizations.of(context).close,
                iconSize: 14,
                onPressed: onClose,
              )
            else
              const SizedBox(width: AppSpacing.xs),
          ],
        ),
      ),
    );
  }
}
