import 'dart:async';

import 'package:where_to_fly/app/router/app_routes.dart';
import 'package:where_to_fly/app/view/app_shell.dart';
import 'package:where_to_fly/l10n/gen/app_localizations.dart';
import 'package:where_to_fly/ui/ui.dart';

/// Finds a pilot by username.
class ExplorePage extends StatefulWidget {
  const ExplorePage({super.key});

  @override
  State<ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends State<ExplorePage> {
  final _handleController = TextEditingController();

  @override
  void dispose() {
    _handleController.dispose();
    super.dispose();
  }

  void _openProfile() {
    final handle = _handleController.text.trim().replaceAll('@', '');
    if (handle.isEmpty) return;
    unawaited(ProfileRoute(handle: handle).push<void>(context));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppPage(
      title: l10n.findPilots,
      onBack: () => AppShellTab.goTo(context, AppShellTab.feed),
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppTextField(
              controller: _handleController,
              label: l10n.authHandle,
              prefix: Text('@', style: context.text.body),
              autocorrect: false,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _openProfile(),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(l10n.exploreEmptyBody, style: context.text.footnote),
            const SizedBox(height: AppSpacing.md),
            ListenableBuilder(
              listenable: _handleController,
              builder: (context, _) => AppButton(
                label: l10n.openProfile,
                onPressed:
                    _handleController.text.trim().isEmpty ? null : _openProfile,
              ),
            ),
          ],
        ),
        AppGroup(
          children: [
            AppRow(
              title: l10n.permissionsAndResources,
              subtitle: l10n.exploreResourcesSubtitle,
              showChevron: true,
              onPressed: () => unawaited(
                const ResourcesRoute().push<void>(context),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
