import 'dart:async';

import 'package:flight_rules_repository/flight_rules_repository.dart';
import 'package:where_to_fly/app/router/app_routes.dart';
import 'package:where_to_fly/l10n/gen/app_localizations.dart';
import 'package:where_to_fly/l10n/localized_labels.dart';
import 'package:where_to_fly/resources/view/permit_resources.dart';
import 'package:where_to_fly/ui/ui.dart';

/// How to get each permit, with links to the official pages.
class ResourcesPage extends StatelessWidget {
  const ResourcesPage({this.highlightPermission, super.key});

  /// Permit to show first, when the page opens from an answer.
  final PermissionLevel? highlightPermission;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final guides = buildPermitGuides(l10n);
    final recommended =
        guides.where((guide) => guide.level == highlightPermission);
    final others = guides.where((guide) => guide.level != highlightPermission);
    return AppPage(
      title: l10n.resourcesTitle,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxs),
          child: Text(l10n.resourcesIntro, style: context.text.callout),
        ),
        for (final guide in recommended)
          _Section(
            title: l10n.recommendedPermitGuide,
            guides: [guide],
          ),
        _Section(
          title: recommended.isEmpty ? l10n.allPermits : l10n.otherPermits,
          guides: others.toList(),
        ),
        AppGroup(
          children: [
            AppRow(
              title: l10n.flightDataSourcesTitle,
              showChevron: true,
              onPressed: () => unawaited(
                const FlightDataSourcesRoute().push<void>(context),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.guides});

  final String title;
  final List<PermitGuide> guides;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSectionTitle(title),
        for (final (index, guide) in guides.indexed) ...[
          if (index > 0) const SizedBox(height: AppSpacing.sm),
          _GuideCard(guide: guide),
        ],
      ],
    );
  }
}

class _GuideCard extends StatelessWidget {
  const _GuideCard({required this.guide});

  final PermitGuide guide;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = context.text;
    return AppGroup(
      children: [
        Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                header: true,
                child: Text(guide.level.l10nLabel(l10n), style: text.title),
              ),
              Text(guide.level.l10nCategory(l10n), style: text.footnote),
              const SizedBox(height: AppSpacing.xs),
              Text(guide.summary, style: text.callout),
            ],
          ),
        ),
        for (final resource in guide.resources)
          AppRow(
            title: resource.title,
            subtitle: resource.description,
            isLink: resource.url != null,
            onPressed: switch (resource.url) {
              final url? => () => unawaited(openLink(context, url)),
              null => null,
            },
          ),
      ],
    );
  }
}
