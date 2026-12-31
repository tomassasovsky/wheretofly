import 'package:where_to_fly/l10n/gen/app_localizations.dart';
import 'package:where_to_fly/ui/ui.dart';

/// Shown when the page to share a check is opened without a check, for
/// example from a link.
class MissingDraftPage extends StatelessWidget {
  const MissingDraftPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return CupertinoPageScaffold(
      navigationBar: AppNavigationBar(title: l10n.socialCreatePostTitle),
      child: AppStateView(
        icon: CupertinoIcons.exclamationmark_circle,
        title: l10n.socialFlyCheckMissing,
      ),
    );
  }
}
