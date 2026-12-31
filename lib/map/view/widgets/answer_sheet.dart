import 'package:flight_rules_repository/flight_rules_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:where_to_fly/l10n/gen/app_localizations.dart';
import 'package:where_to_fly/map/cubit/map_cubit.dart';
import 'package:where_to_fly/map/cubit/map_search_cubit.dart';
import 'package:where_to_fly/map/height_advice.dart';
import 'package:where_to_fly/map/map_format.dart';
import 'package:where_to_fly/map/verdict_style.dart';
import 'package:where_to_fly/map/verdict_summary.dart';
import 'package:where_to_fly/map/view/widgets/answer_details.dart';
import 'package:where_to_fly/map/view/widgets/answer_header.dart';
import 'package:where_to_fly/map/view/widgets/config_bar.dart';
import 'package:where_to_fly/map/view/widgets/map_sheet.dart';
import 'package:where_to_fly/map/view/widgets/sheet_row.dart';
import 'package:where_to_fly/map/view/widgets/weather_row.dart';
import 'package:where_to_fly/map/view/widgets/zone_row.dart';
import 'package:where_to_fly/map/zone_name_display.dart';
import 'package:where_to_fly/ui/ui.dart';

/// The answer for the selected point, with its details folded at first.
class AnswerSheet extends StatelessWidget {
  const AnswerSheet({
    required this.state,
    required this.maxHeight,
    required this.floating,
    required this.expanded,
    required this.onExpandedChanged,
    required this.onClose,
    required this.onShowZone,
    this.contentKey,
    this.zoneVersion,
    super.key,
  });

  /// State with a selected point and its assessment.
  final MapState state;
  final double maxHeight;

  /// Beside the map on a wide screen, where the details are always open.
  final bool floating;
  final bool expanded;
  final ValueChanged<bool> onExpandedChanged;
  final VoidCallback onClose;
  final ValueChanged<FlyZone> onShowZone;
  final Key? contentKey;
  final String? zoneVersion;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final assessment = state.assessment!;
    final point = state.selectedPoint!;
    final summary = VerdictSummary.of(assessment);
    final colors = context.palette.tone(assessment.status.tone);
    final place = context.select<MapSearchCubit, String?>(
          (cubit) => cubit.state.placeLabel,
        ) ??
        l10n.coordinatesOf(point);
    final open = expanded || floating;
    final hasZones =
        summary.notCovered.isNotEmpty || summary.covered.isNotEmpty;
    final notamsMissing =
        assessment.reasons.contains(VerdictReason.notamsNotChecked);
    final checkingNotams = notamsMissing && state.syncing;

    return MapSheet(
      contentKey: contentKey,
      subject: point,
      maxHeight: maxHeight,
      floating: floating,
      headerColor: colors.solid,
      onHeaderColor: colors.onSolid,
      expanded: open,
      onExpandedChanged: floating ? null : onExpandedChanged,
      header: AnswerHeader(
        status: assessment.status,
        place: place,
        reason: l10n.reasonOf(state, summary),
        onClose: onClose,
      ),
      body: [
        if (state.heightAdvice case final advice?) ...[
          _HeightAdviceBlock(advice: advice),
          const SheetDivider(),
        ],
        // A clear answer must not look more certain than it is.
        if (assessment.status == VerdictStatus.allowed ||
            assessment.status == VerdictStatus.conditional) ...[
          if (checkingNotams) ...[
            SheetRow(
              icon: CupertinoIcons.time,
              title: l10n.checkingNotams,
              subtitle: l10n.checkingNotamsBody,
              trailing: CupertinoActivityIndicator(
                color: context.palette.secondary,
                radius: 8,
              ),
            ),
            const SheetDivider(),
          ],
          for (final warning in [
            if (notamsMissing && !checkingNotams) l10n.reasonNotamsNotChecked,
            if (assessment.hasMslAltitudeUncertainty) l10n.reasonUnknownHeight,
          ]) ...[
            SheetRow(
              icon: VerdictStatus.uncertain.icon,
              iconColor: context.palette.tone(AppTone.uncertain).foreground,
              title: warning,
            ),
            const SheetDivider(),
          ],
        ],
        WeatherRow(point: point),
        const SheetDivider(),
        const ConfigBar(),
        if (open)
          AnswerDetails(
            state: state,
            summary: summary,
            point: point,
            place: place,
            zoneVersion: zoneVersion,
            onShowZone: onShowZone,
          ),
        if (!floating)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.xs,
              AppSpacing.lg,
              0,
            ),
            child: AppButton(
              style: AppButtonStyle.secondary,
              label: switch ((open, hasZones)) {
                (true, _) => l10n.hideDetails,
                (false, true) => l10n.seeZonesAndPermits,
                (false, false) => l10n.seeDetails,
              },
              onPressed: () => onExpandedChanged(!open),
            ),
          ),
      ],
    );
  }
}

/// The flight that does work at this point, when only the height is in the
/// way.
class _HeightAdviceBlock extends StatelessWidget {
  const _HeightAdviceBlock({required this.advice});

  final HeightAdvice advice;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = context.text;
    final colors = context.palette.tone(advice.status.tone);
    final min = advice.minMetersAgl;
    final max = advice.maxMetersAgl;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.lg,
        AppSpacing.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Icon(
                  advice.status.icon,
                  size: 20,
                  color: colors.foreground,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      advice.status == VerdictStatus.allowed
                          ? l10n.heightAdviceAllowed(max)
                          : l10n.heightAdviceCovered(max),
                      style: text.headline.copyWith(color: colors.foreground),
                    ),
                    Text(
                      l10n.heightAdviceBody(
                        ZoneNameDisplay.label(l10n, advice.zone),
                        HeightAdvice.startOf(advice.zone),
                      ),
                      style: text.callout,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          AppButton(
            label: l10n.heightAdviceAction(min, max),
            onPressed: () => context
                .read<MapCubit>()
                .selectAltitudeRange(min.toDouble(), max.toDouble()),
          ),
        ],
      ),
    );
  }
}

/// One zone of the answer, while it is highlighted on the map.
class ZoneSheet extends StatelessWidget {
  const ZoneSheet({
    required this.zone,
    required this.state,
    required this.maxHeight,
    required this.floating,
    required this.onBack,
    required this.onClose,
    this.contentKey,
    super.key,
  });

  final FlyZone zone;
  final MapState state;
  final double maxHeight;
  final bool floating;
  final VoidCallback onBack;
  final VoidCallback onClose;
  final Key? contentKey;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = context.text;
    final assessment = state.assessment;
    final counted = assessment != null &&
        assessment.zones.any((other) => other.id == zone.id);
    return MapSheet(
      contentKey: contentKey,
      subject: zone.id,
      maxHeight: maxHeight,
      floating: floating,
      header: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          0,
          AppSpacing.xs,
          AppSpacing.sm,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: ZoneBadge(category: zone.category, size: 40),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Semantics(
                container: true,
                liveRegion: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ZoneNameDisplay.label(l10n, zone),
                      style: text.title,
                    ),
                    Text(l10n.extentOf(zone), style: text.footnote),
                    if (counted) ...[
                      const SizedBox(height: AppSpacing.xxs),
                      ZoneCoverage(
                        covered: zone.allowsFlightFor(assessment.permission),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            AppIconButton(
              icon: CupertinoIcons.xmark,
              label: l10n.close,
              filled: true,
              onPressed: onClose,
            ),
          ],
        ),
      ),
      body: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: ZoneFacts(zone: zone),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.lg,
            AppSpacing.xxs,
          ),
          child: AppButton(
            label: l10n.backToAnswer,
            icon: CupertinoIcons.chevron_back,
            style: AppButtonStyle.secondary,
            onPressed: onBack,
          ),
        ),
      ],
    );
  }
}
