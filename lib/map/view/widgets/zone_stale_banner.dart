import 'package:flutter/material.dart';
import 'package:where_to_fly/l10n/gen/app_localizations.dart';

/// Tells the pilot that the zones are too old for a clear answer.
class ZoneStaleBanner extends StatelessWidget {
  const ZoneStaleBanner({required this.zonesDate, super.key});

  /// When the zones were last checked, if known.
  final DateTime? zonesDate;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Material(
      elevation: 2,
      borderRadius: BorderRadius.circular(12),
      color: theme.colorScheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Text(
          switch (zonesDate) {
            final date? => l10n.zoneFeedStale(date.toLocal()),
            null => l10n.zoneFeedStaleUnknownDate,
          },
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSecondaryContainer,
          ),
        ),
      ),
    );
  }
}
