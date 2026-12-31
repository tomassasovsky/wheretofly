import 'package:where_to_fly/l10n/gen/app_localizations.dart';
import 'package:where_to_fly/ui/ui.dart';

/// Tells the pilot that the zones are too old for a clear answer. One line at
/// first; opens to say what that means.
class ZoneStaleBanner extends StatefulWidget {
  const ZoneStaleBanner({
    required this.zonesDate,
    this.initiallyExpanded = false,
    super.key,
  });

  /// When the zones were last checked, if known.
  final DateTime? zonesDate;
  final bool initiallyExpanded;

  @override
  State<ZoneStaleBanner> createState() => _ZoneStaleBannerState();
}

class _ZoneStaleBannerState extends State<ZoneStaleBanner> {
  late var _expanded = widget.initiallyExpanded;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = context.palette;
    final text = context.text;
    final date = widget.zonesDate?.toLocal();
    final duration = AppMotion.of(context, AppMotion.standard);
    return AppPanel(
      child: AppPressable(
        effect: AppPressEffect.highlight,
        radius: AppRadius.lg,
        expanded: _expanded,
        onPressed: () => setState(() => _expanded = !_expanded),
        child: AnimatedSize(
          duration: duration,
          curve: AppMotion.curve,
          alignment: Alignment.topCenter,
          child: Container(
            constraints: const BoxConstraints(
              minHeight: AppSize.minTapTarget,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      appToneIcon(AppTone.uncertain),
                      size: 18,
                      color: palette.tone(AppTone.uncertain).foreground,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Flexible(
                      child: Text(
                        date == null
                            ? l10n.staleTitleUnknown
                            : l10n.staleTitle(date),
                        style: text.footnoteStrong.copyWith(
                          color: palette.ink,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    AnimatedRotation(
                      turns: _expanded ? 0.5 : 0,
                      duration: duration,
                      child: Icon(
                        CupertinoIcons.chevron_down,
                        size: 13,
                        color: palette.secondary,
                      ),
                    ),
                  ],
                ),
                if (_expanded) ...[
                  const SizedBox(height: 6),
                  Text(
                    date == null
                        ? l10n.zoneFeedStaleUnknownDate
                        : l10n.zoneFeedStale(date),
                    style: text.callout,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
