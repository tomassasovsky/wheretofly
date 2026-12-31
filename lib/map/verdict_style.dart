import 'package:flight_rules_repository/flight_rules_repository.dart';
import 'package:where_to_fly/l10n/gen/app_localizations.dart';
import 'package:where_to_fly/ui/ui.dart';

/// Colour, icon and words of each answer. The switches have no default, so a
/// new [VerdictStatus] does not compile until it is given a look.
extension VerdictStatusStyle on VerdictStatus {
  AppTone get tone {
    return switch (this) {
      VerdictStatus.allowed => AppTone.positive,
      VerdictStatus.conditional => AppTone.caution,
      VerdictStatus.blocked => AppTone.critical,
      VerdictStatus.uncertain => AppTone.uncertain,
    };
  }

  IconData get icon {
    return switch (this) {
      VerdictStatus.allowed => CupertinoIcons.checkmark_alt,
      VerdictStatus.conditional => CupertinoIcons.checkmark_shield_fill,
      VerdictStatus.blocked => CupertinoIcons.nosign,
      VerdictStatus.uncertain => CupertinoIcons.question,
    };
  }

  String headline(AppLocalizations l10n) {
    return switch (this) {
      VerdictStatus.allowed => l10n.verdictAllowed,
      VerdictStatus.conditional => l10n.verdictAllowedWithPermission,
      VerdictStatus.blocked => l10n.verdictNotAllowed,
      VerdictStatus.uncertain => l10n.verdictUncertain,
    };
  }
}
