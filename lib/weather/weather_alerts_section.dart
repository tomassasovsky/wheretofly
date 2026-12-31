import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:where_to_fly/l10n/gen/app_localizations.dart';
import 'package:where_to_fly/ui/ui.dart';
import 'package:where_to_fly/weather/weather_alerts_cubit.dart';

/// Saved places with a wind alert.
class WeatherAlertsSection extends StatelessWidget {
  const WeatherAlertsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<WeatherAlertsCubit, WeatherAlertsState>(
      builder: (context, state) {
        final failed = state.status == WeatherAlertsStatus.error;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (failed) ...[
              AppNotice(
                tone: AppTone.critical,
                message: l10n.weatherAlertsFailed,
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
            if (!failed || state.subscriptions.isNotEmpty)
              AppGroup(
                title: l10n.weatherAlertsTitle,
                children: [
                  if (state.subscriptions.isEmpty)
                    AppRow(
                      title: l10n.weatherAlertEmpty,
                      titleColor: context.palette.secondary,
                    ),
                  for (final alert in state.subscriptions)
                    AppRow(
                      title: alert.label,
                      subtitle: l10n.weatherAlertWindThreshold(
                        alert.windThresholdMs.toStringAsFixed(0),
                      ),
                      trailing: AppIconButton(
                        icon: CupertinoIcons.trash,
                        label: '${l10n.remove}: ${alert.label}',
                        iconSize: 18,
                        onPressed: () => unawaited(
                          context.read<WeatherAlertsCubit>().remove(alert.id),
                        ),
                      ),
                    ),
                ],
              ),
          ],
        );
      },
    );
  }
}
