import 'dart:async';

import 'package:flight_rules_repository/flight_rules_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:where_to_fly/app/router/app_routes.dart';
import 'package:where_to_fly/l10n/gen/app_localizations.dart';
import 'package:where_to_fly/l10n/localized_labels.dart';
import 'package:where_to_fly/map/cubit/map_cubit.dart';
import 'package:where_to_fly/map/cubit/map_search_cubit.dart';
import 'package:where_to_fly/map/height_advice.dart';
import 'package:where_to_fly/map/verdict_style.dart';
import 'package:where_to_fly/map/verdict_summary.dart';
import 'package:where_to_fly/map/zone_name_display.dart';
import 'package:where_to_fly/ui/ui.dart';

/// Opens the sheet to set the permit, type of flight and altitude. Changes
/// apply at once and are saved.
Future<void> showConfigSheet(BuildContext context) {
  final mapCubit = context.read<MapCubit>();
  final searchCubit = context.read<MapSearchCubit>();
  return showAppSheet<void>(
    context,
    builder: (_, controller) => MultiBlocProvider(
      providers: [
        BlocProvider.value(value: mapCubit),
        BlocProvider.value(value: searchCubit),
      ],
      child: _ConfigSheet(controller: controller),
    ),
  );
}

class _ConfigSheet extends StatelessWidget {
  const _ConfigSheet({required this.controller});

  final ScrollController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<MapCubit, MapState>(
      builder: (context, state) {
        final cubit = context.read<MapCubit>();
        return AppSheetScaffold(
          title: l10n.flightSetup,
          controller: controller,
          scrollKey: const ValueKey('config_sheet_scroll'),
          footerColor: switch (state.assessment?.status) {
            final status? => context.palette.tone(status.tone).solid,
            null => null,
          },
          footer: state.assessment == null ? null : _LiveAnswer(state: state),
          children: [
            _AltitudeGroup(state: state),
            AppGroup(
              title: l10n.yourPermission,
              children: [
                for (final level in PermissionLevel.values)
                  AppOptionRow(
                    title: level.l10nLabel(l10n),
                    subtitle: level.l10nConfigHint(l10n),
                    selected: state.permission == level,
                    onSelected: () => cubit.selectPermission(level),
                  ),
              ],
            ),
            AppGroup(
              title: l10n.flightModality,
              children: [
                for (final modality in FlightModality.values)
                  AppOptionRow(
                    title: modality.l10nLabel(l10n),
                    subtitle: modality.l10nDescription(l10n),
                    selected: state.modality == modality,
                    lockedReason:
                        state.permission.rank < modality.minimumPermission.rank
                            ? l10n.lockedRequires(
                                modality.minimumPermission.l10nLabel(l10n),
                              )
                            : null,
                    onSelected: () => cubit.selectModality(modality),
                  ),
              ],
            ),
            AppGroup(
              footer: l10n.guidanceOnly,
              children: [
                AppRow(
                  key: const ValueKey('map_resources_link'),
                  title: l10n.permissionsAndResources,
                  showChevron: true,
                  onPressed: () => _openResources(context, state.permission),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  /// The page belongs to the app's navigator, below the sheet, so the sheet
  /// closes first.
  void _openResources(BuildContext context, PermissionLevel permission) {
    final navigator = Navigator.of(context, rootNavigator: true)..pop();
    unawaited(
      ResourcesRoute(highlight: permission.id).push<void>(navigator.context),
    );
  }
}

class _AltitudeGroup extends StatelessWidget {
  const _AltitudeGroup({required this.state});

  final MapState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final range = state.altitudeRange;
    final min = range.minMetersAgl.round();
    final max = range.maxMetersAgl.round();
    final assessment = state.assessment;
    final changesAt = state.heightAdvice?.zone ??
        (assessment == null ? null : VerdictSummary.of(assessment).zoneAbove);

    return AppGroup(
      title: l10n.plannedAltitude,
      footer: state.permission.isOpenCategoryOnly
          ? l10n.plannedAltitudeHintOpen
          : l10n.plannedAltitudeHintExtended,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xs,
            AppSpacing.sm,
            AppSpacing.xs,
            AppSpacing.xxs,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                child: Text(
                  l10n.altitudeAboveGround(min, max),
                  style: context.text.headline.tabular,
                ),
              ),
              AppRangeSlider(
                start: range.minMetersAgl,
                end: range.maxMetersAgl,
                max: state.permission.maxPlannedAltitudeMetersAgl,
                startLabel: l10n.lowestAltitude,
                endLabel: l10n.highestAltitude,
                formatValue: (value) =>
                    l10n.altitudeMeters(value.round().toString()),
                onChanged: context.read<MapCubit>().selectAltitudeRange,
              ),
              if (changesAt case final zone?)
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.xs,
                    0,
                    AppSpacing.xs,
                    AppSpacing.sm,
                  ),
                  child: Text(
                    l10n.answerChangesAt(
                      HeightAdvice.startOf(zone),
                      ZoneNameDisplay.label(l10n, zone),
                    ),
                    style: context.text.callout,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// The answer for the selected point, updated while the flight changes.
class _LiveAnswer extends StatelessWidget {
  const _LiveAnswer({required this.state});

  final MapState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final status = state.assessment!.status;
    final colors = context.palette.tone(status.tone);
    final text = context.text;
    final place = context.select<MapSearchCubit, String?>(
      (cubit) => cubit.state.placeLabel,
    );
    return Semantics(
      liveRegion: true,
      container: true,
      child: Row(
        children: [
          Icon(status.icon, size: 24, color: colors.onSolid),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  status.headline(l10n),
                  style: text.headline.copyWith(color: colors.onSolid),
                ),
                Text(
                  l10n.withThisFlight(place ?? l10n.selectedPoint),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: text.footnote.copyWith(color: colors.onSolid),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
