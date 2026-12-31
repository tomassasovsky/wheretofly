import 'dart:async';

import 'package:flight_rules_repository/flight_rules_repository.dart';
import 'package:where_to_fly/app/router/app_routes.dart';
import 'package:where_to_fly/l10n/gen/app_localizations.dart';
import 'package:where_to_fly/l10n/localized_labels.dart';
import 'package:where_to_fly/map/view/widgets/wind_speed_legend.dart';
import 'package:where_to_fly/map/view/widgets/zone_row.dart';
import 'package:where_to_fly/ui/ui.dart';

/// Meaning of the zone colours and icons, and the wind switch.
class MapLegend extends StatelessWidget {
  const MapLegend({
    this.onClose,
    this.windOn = false,
    this.onWindChanged,
    super.key,
  });

  final VoidCallback? onClose;
  final bool windOn;

  /// Null when the wind layer is not available.
  final ValueChanged<bool>? onWindChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = context.text;
    return AppPanel(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.xxs,
          AppSpacing.md,
          AppSpacing.xxs,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(child: Text(l10n.mapLegend, style: text.headline)),
                if (onClose != null)
                  AppIconButton(
                    icon: CupertinoIcons.xmark,
                    label: l10n.close,
                    iconSize: 16,
                    onPressed: onClose,
                  )
                else
                  const SizedBox(height: AppSize.minTapTarget),
              ],
            ),
            for (final category in ZoneCategory.values)
              if (category != ZoneCategory.open)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    children: [
                      ZoneBadge(category: category, size: 24),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          category == ZoneCategory.restricted
                              ? l10n.legendRestricted
                              : category.l10nLabel(l10n),
                          style: text.callout,
                        ),
                      ),
                    ],
                  ),
                ),
            if (onWindChanged case final onWindChanged?) ...[
              const AppDivider(),
              AppSwitchRow(
                key: const ValueKey('map_wind_overlay_toggle'),
                title: l10n.mapWindOverlayToggle,
                value: windOn,
                onChanged: onWindChanged,
              ),
              if (windOn) ...[
                const WindSpeedLegend(),
                const SizedBox(height: AppSpacing.sm),
              ],
            ],
            const AppDivider(),
            AppPressable(
              isLink: true,
              effect: AppPressEffect.dim,
              onPressed: () => unawaited(
                const FlightDataSourcesRoute().push<void>(context),
              ),
              child: Container(
                constraints: const BoxConstraints(
                  minHeight: AppSize.minTapTarget,
                ),
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  l10n.flightDataSourcesMapLink,
                  style: text.calloutStrong,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
