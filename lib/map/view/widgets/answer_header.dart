import 'package:flight_rules_repository/flight_rules_repository.dart';
import 'package:where_to_fly/l10n/gen/app_localizations.dart';
import 'package:where_to_fly/map/verdict_style.dart';
import 'package:where_to_fly/ui/ui.dart';

/// The answer in the colour of its tone: place, headline and the main reason.
class AnswerHeader extends StatelessWidget {
  const AnswerHeader({
    required this.status,
    required this.place,
    required this.reason,
    required this.onClose,
    super.key,
  });

  final VerdictStatus status;
  final String place;
  final String reason;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.palette.tone(status.tone);
    final text = context.text;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        0,
        AppSpacing.xs,
        18,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  place,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: text.callout.copyWith(color: colors.onSolid),
                ),
              ),
              _CloseButton(color: colors.onSolid, onPressed: onClose),
            ],
          ),
          const SizedBox(height: AppSpacing.xxs),
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.sm),
            child: Semantics(
              liveRegion: true,
              container: true,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // As tall as the first line of the answer.
                  SizedBox(
                    height: MediaQuery.textScalerOf(context).scale(30),
                    child: Icon(status.icon, size: 30, color: colors.onSolid),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Semantics(
                          header: true,
                          child: Text(
                            status.headline(l10n),
                            style: text.verdict.copyWith(
                              color: colors.onSolid,
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xxs),
                        Text(
                          reason,
                          style: text.callout.copyWith(color: colors.onSolid),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CloseButton extends StatelessWidget {
  const _CloseButton({required this.color, required this.onPressed});

  final Color color;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return AppPressable(
      onPressed: onPressed,
      semanticLabel: AppLocalizations.of(context).close,
      radius: AppSize.minTapTarget / 2,
      child: SizedBox.square(
        dimension: AppSize.minTapTarget,
        child: Center(
          child: Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(CupertinoIcons.xmark, size: 14, color: color),
          ),
        ),
      ),
    );
  }
}
