import 'package:flight_rules_repository/flight_rules_repository.dart';
import 'package:where_to_fly/l10n/gen/app_localizations.dart';
import 'package:where_to_fly/map/verdict_style.dart';
import 'package:where_to_fly/social/verdict_snapshot.dart';
import 'package:where_to_fly/ui/ui.dart';

/// The answer that was shared with a post.
class VerdictPill extends StatelessWidget {
  const VerdictPill({required this.token, super.key});

  final String token;

  @override
  Widget build(BuildContext context) {
    final status = switch (token) {
      'allowed' => VerdictStatus.allowed,
      'conditional' || 'allowedWithPermission' => VerdictStatus.conditional,
      'blocked' || 'notAllowed' => VerdictStatus.blocked,
      'uncertain' => VerdictStatus.uncertain,
      _ => null,
    };
    final colors = context.palette.tone(status?.tone ?? AppTone.neutral);
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 4, 10, 4),
      decoration: BoxDecoration(
        color: colors.solid,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            status?.icon ?? CupertinoIcons.minus,
            size: 14,
            color: colors.onSolid,
          ),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              VerdictSnapshot.label(AppLocalizations.of(context), token),
              style: context.text.footnoteStrong.copyWith(
                color: colors.onSolid,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
