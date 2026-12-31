import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:location_repository/location_repository.dart';
import 'package:where_to_fly/l10n/gen/app_localizations.dart';
import 'package:where_to_fly/map/cubit/map_search_cubit.dart';
import 'package:where_to_fly/map/phone_settings.dart';
import 'package:where_to_fly/map/view/widgets/config_bar.dart';
import 'package:where_to_fly/map/view/widgets/map_sheet.dart';
import 'package:where_to_fly/map/view/widgets/sheet_row.dart';
import 'package:where_to_fly/ui/ui.dart';

/// What to do first, while no point is selected.
class MapPrompt extends StatelessWidget {
  const MapPrompt({
    required this.maxHeight,
    required this.floating,
    this.contentKey,
    super.key,
  });

  final double maxHeight;
  final bool floating;
  final Key? contentKey;

  /// Whether the phone settings can fix [failure]. The prompt then explains
  /// it, and no message is needed over the map.
  static bool handles(LocationFailure? failure) =>
      failure != null && failure != LocationFailure.unavailable;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = context.text;
    return BlocBuilder<MapSearchCubit, MapSearchState>(
      buildWhen: (previous, current) =>
          previous.locating != current.locating ||
          previous.locationFailure != current.locationFailure,
      builder: (context, search) {
        final failure = search.locationFailure;
        final denied = handles(failure);
        return MapSheet(
          contentKey: contentKey,
          maxHeight: maxHeight,
          floating: floating,
          header: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.xxs,
              AppSpacing.lg,
              AppSpacing.sm,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(l10n.mapPromptTitle, style: text.verdict),
                ),
                const SizedBox(height: 2),
                Text(l10n.mapPromptBody, style: text.callout),
              ],
            ),
          ),
          body: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                0,
                AppSpacing.lg,
                AppSpacing.sm,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (denied) ...[
                    AppNotice(
                      tone: AppTone.caution,
                      icon: CupertinoIcons.location_slash_fill,
                      title: l10n.locationDeniedTitle,
                      message: failure == LocationFailure.serviceDisabled
                          ? l10n.locationServiceDisabled
                          : l10n.locationDeniedBody,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    AppButton(
                      label: l10n.openPhoneSettings,
                      onPressed: () =>
                          unawaited(openPhoneSettingsFor(failure!)),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                  ],
                  AppButton(
                    label:
                        search.locating ? l10n.locating : l10n.checkMyLocation,
                    icon: CupertinoIcons.location_fill,
                    style: denied
                        ? AppButtonStyle.secondary
                        : AppButtonStyle.primary,
                    loading: search.locating,
                    onPressed: () => unawaited(
                      context.read<MapSearchCubit>().locateMe(),
                    ),
                  ),
                ],
              ),
            ),
            const SheetDivider(),
            const ConfigBar(),
          ],
        );
      },
    );
  }
}
