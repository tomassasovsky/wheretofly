import 'dart:async';

import 'package:flight_rules_repository/flight_rules_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:latlong2/latlong.dart';
import 'package:where_to_fly/app/app_mode.dart';
import 'package:where_to_fly/app/router/app_routes.dart';
import 'package:where_to_fly/auth/auth_cubit.dart';
import 'package:where_to_fly/auth/auth_navigation.dart';
import 'package:where_to_fly/l10n/gen/app_localizations.dart';
import 'package:where_to_fly/l10n/localized_labels.dart';
import 'package:where_to_fly/map/cubit/map_cubit.dart';
import 'package:where_to_fly/map/map_format.dart';
import 'package:where_to_fly/map/verdict_summary.dart';
import 'package:where_to_fly/map/view/widgets/weather_row.dart';
import 'package:where_to_fly/map/view/widgets/zone_row.dart';
import 'package:where_to_fly/social/create_post_draft.dart';
import 'package:where_to_fly/ui/ui.dart';

/// Everything behind an answer: who can authorise the flight, the zones at the
/// point, and where the data comes from.
class AnswerDetails extends StatelessWidget {
  const AnswerDetails({
    required this.state,
    required this.summary,
    required this.point,
    required this.place,
    required this.onShowZone,
    this.zoneVersion,
    super.key,
  });

  /// State with an assessment for [point].
  final MapState state;
  final VerdictSummary summary;
  final LatLng point;
  final String place;
  final ValueChanged<FlyZone> onShowZone;
  final String? zoneVersion;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final assessment = state.assessment!;
    final zones = [...summary.notCovered, ...summary.covered];
    final blocked = assessment.status == VerdictStatus.blocked;
    final uncertain = assessment.status == VerdictStatus.uncertain;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.xs,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: _spaced([
          if (uncertain)
            _Section(
              title: l10n.uncertainReasonsHeading,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxs),
                child: Text(
                  summary.cause == VerdictCause.dataUnavailable
                      ? l10n.reasonZoneDataUnavailable
                      : l10n.reasonZoneDataOutdated,
                  style: context.text.callout,
                ),
              ),
            ),
          if (blocked) _Authorisation(assessment: assessment, summary: summary),
          if (zones.isNotEmpty)
            _Section(
              title: l10n.zonesHere(zones.length),
              child: ZoneGroup(
                zones: zones,
                point: point,
                coverageOf: (zone) =>
                    zone.allowsFlightFor(assessment.permission),
                onShowOnMap: onShowZone,
              ),
            ),
          if (assessment.skippedByAltitude.isNotEmpty)
            _Section(
              title: l10n.zonesSkippedByAltitude,
              child: ZoneGroup(
                zones: assessment.skippedByAltitude,
                point: point,
                coverageOf: (_) => null,
                onShowOnMap: onShowZone,
              ),
            ),
          if (assessment.hasMslAltitudeUncertainty)
            AppNotice(
              tone: AppTone.uncertain,
              message: l10n.mslGroundElevationDisclaimer,
            ),
          if (assessment.hasControlledAirspaceZones && !blocked)
            _Section(
              title: l10n.beforeTakeOff,
              child: AppNotice(
                tone: AppTone.caution,
                message: l10n.controlledAirspaceCoordination,
              ),
            )
          else if (summary.cause == VerdictCause.clear)
            _Section(
              title: l10n.beforeTakeOff,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxs),
                child: Text(l10n.generalRules, style: context.text.callout),
              ),
            ),
          if (!AppMode.isMapOnly)
            _Actions(
              state: state,
              point: point,
              place: place,
              zoneVersion: zoneVersion,
            ),
          _About(state: state, point: point),
        ]),
      ),
    );
  }

  static List<Widget> _spaced(List<Widget> children) => [
        for (final (index, child) in children.indexed) ...[
          if (index > 0) const SizedBox(height: AppSpacing.xl),
          child,
        ],
      ];
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(
            left: AppSpacing.xxs,
            bottom: AppSpacing.xs,
          ),
          child: Semantics(
            header: true,
            child: Text(title, style: context.text.footnoteStrong),
          ),
        ),
        child,
      ],
    );
  }
}

class _Authorisation extends StatelessWidget {
  const _Authorisation({required this.assessment, required this.summary});

  final FlightAssessment assessment;
  final VerdictSummary summary;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = context.text;
    final palette = context.palette;
    final modality = assessment.modality;
    final permit = assessment.minimumRequiredPermission ??
        (assessment.modalityAllowed ? null : modality.minimumPermission);

    final requirement = [
      if (assessment.minimumRequiredPermission case final minimum?) ...[
        l10n.minimumPermit(minimum.l10nLabel(l10n)),
        if (minimum == PermissionLevel.specialPermit) l10n.commercialNotEnough,
      ] else if (summary.notCovered.isNotEmpty)
        l10n.flightNotPossibleHere,
      if (!assessment.modalityAllowed &&
          summary.cause != VerdictCause.modalityNotCovered)
        l10n.modalityRequires(
          modality.l10nLabel(l10n),
          modality.minimumPermission.l10nLabel(l10n),
        ),
    ].join(' ');

    return _Section(
      title: l10n.whoCanAuthorise,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxs),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.authoritiesOf(summary), style: text.body),
                if (requirement.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    requirement,
                    style: text.callout.copyWith(color: palette.secondary),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          AppButton(
            label: l10n.howToRequest,
            onPressed: () => unawaited(
              ResourcesRoute(highlight: permit?.id).push<void>(context),
            ),
          ),
        ],
      ),
    );
  }
}

/// Actions that need an account.
class _Actions extends StatelessWidget {
  const _Actions({
    required this.state,
    required this.point,
    required this.place,
    required this.zoneVersion,
  });

  final MapState state;
  final LatLng point;
  final String place;
  final String? zoneVersion;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final signedIn = context.select<AuthCubit, bool>(
      (cubit) => cubit.state.isAuthenticated,
    );
    return AppGroup(
      color: context.palette.background,
      children: [
        AppRow(
          leading: const Icon(CupertinoIcons.square_arrow_up, size: 20),
          title: l10n.socialShareFlyCheck,
          showChevron: true,
          onPressed: () {
            if (!signedIn) {
              openLogin(context);
              return;
            }
            unawaited(
              CreatePostRoute(
                $extra: CreatePostDraft(
                  point: point,
                  assessment: state.assessment!,
                  zoneVersion: zoneVersion,
                ),
              ).push<void>(context),
            );
          },
        ),
        if (signedIn)
          AppRow(
            leading: const Icon(CupertinoIcons.bell, size: 20),
            title: l10n.weatherAlertSave,
            onPressed: () => unawaited(
              saveWeatherAlert(context, point: point, suggestedName: place),
            ),
          ),
      ],
    );
  }
}

/// Point, age of the data and its sources.
class _About extends StatelessWidget {
  const _About({required this.state, required this.point});

  final MapState state;
  final LatLng point;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = context.text;
    final date = state.zonesDate?.toLocal();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${l10n.coordinates}: ${l10n.coordinatesOf(point)}',
            style: text.footnote.tabular,
          ),
          Text(
            date == null ? l10n.zoneDataDateUnknown : l10n.zoneDataDate(date),
            style: text.footnote,
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(l10n.guidanceOnly, style: text.footnote),
          AppPressable(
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
    );
  }
}
