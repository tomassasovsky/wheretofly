import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:latlong2/latlong.dart';
import 'package:weather_repository/weather_repository.dart';
import 'package:where_to_fly/l10n/gen/app_localizations.dart';
import 'package:where_to_fly/map/cubit/map_weather_cubit.dart';
import 'package:where_to_fly/map/map_format.dart';
import 'package:where_to_fly/map/view/widgets/sheet_row.dart';
import 'package:where_to_fly/ui/ui.dart';
import 'package:where_to_fly/weather/weather_alerts_cubit.dart';

/// Wind at the selected point. It never changes the answer about the zones.
class WeatherRow extends StatelessWidget {
  const WeatherRow({required this.point, super.key});

  final LatLng point;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<MapWeatherCubit, MapWeatherState>(
      builder: (context, state) {
        final snapshot = state.snapshot;
        switch (state.status) {
          case MapWeatherStatus.idle:
          case MapWeatherStatus.loading:
            return SheetRow(
              icon: CupertinoIcons.wind,
              title: l10n.weatherLoading,
              subtitle: l10n.weatherLoadingBody,
              trailing: CupertinoActivityIndicator(
                color: context.palette.secondary,
                radius: 8,
              ),
            );
          case MapWeatherStatus.loaded when snapshot != null:
            return _LoadedRow(snapshot: snapshot);
          case MapWeatherStatus.loaded:
          case MapWeatherStatus.error:
            return SheetRow(
              icon: CupertinoIcons.wind,
              iconColor: context.palette.secondary,
              title: l10n.weatherUnavailable,
              subtitle: _errorText(l10n, state.errorMessage),
              trailing: AppIconButton(
                icon: CupertinoIcons.arrow_clockwise,
                label: l10n.retry,
                iconSize: 18,
                onPressed: () => unawaited(
                  context.read<MapWeatherCubit>().fetchFor(point),
                ),
              ),
            );
        }
      },
    );
  }

  static String _errorText(AppLocalizations l10n, String? code) {
    return switch (code) {
      'weather_network_timeout' => l10n.weatherNetworkTimeout,
      'weather_rate_limited' => l10n.weatherRateLimited,
      'weather_upstream_unavailable' => l10n.weatherUpstreamUnavailable,
      _ => l10n.weatherFetchFailed,
    };
  }
}

class _LoadedRow extends StatelessWidget {
  const _LoadedRow({required this.snapshot});

  final WeatherSnapshot snapshot;

  static AppTone _toneOf(WeatherAdvisoryLevel level) {
    return switch (level) {
      WeatherAdvisoryLevel.good => AppTone.neutral,
      WeatherAdvisoryLevel.caution ||
      WeatherAdvisoryLevel.highCaution =>
        AppTone.caution,
      WeatherAdvisoryLevel.notRecommended => AppTone.critical,
    };
  }

  static String? _reasonOf(AppLocalizations l10n, WeatherSnapshot snapshot) {
    return switch (snapshot.advisoryReasons.firstOrNull) {
      'smnAlert' => l10n.weatherReasonSmnAlert,
      'windHigh' => l10n.weatherReasonWindHigh,
      'windElevated' => l10n.weatherReasonWindElevated,
      'windModerate' => l10n.weatherReasonWindModerate,
      'windUnknown' => l10n.weatherReasonWindUnknown,
      'favorable' when !snapshot.alertsChecked =>
        l10n.weatherReasonAlertsNotChecked,
      'favorable' => l10n.weatherReasonFavorable,
      _ => null,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tone = _toneOf(snapshot.advisoryLevel);
    final reason = _reasonOf(l10n, snapshot);
    final wind = snapshot.windSpeedMs;
    final gust = snapshot.windGustMs;
    final windText = switch ((wind, gust)) {
      (final wind?, final gust?) =>
        l10n.weatherWind(l10n.decimal(wind), l10n.decimal(gust)),
      (final wind?, null) => l10n.weatherWindOnly(l10n.decimal(wind)),
      _ => null,
    };
    final calm = tone == AppTone.neutral;
    return SheetRow(
      icon: calm ? CupertinoIcons.wind : appToneIcon(tone),
      iconColor: calm ? null : context.palette.tone(tone).foreground,
      title: windText ?? reason ?? l10n.weatherUnavailable,
      subtitle: windText == null ? l10n.weatherDisclaimer : reason,
    );
  }
}

/// Asks for a name and saves an alert for strong wind at [point].
Future<void> saveWeatherAlert(
  BuildContext context, {
  required LatLng point,
  required String suggestedName,
}) async {
  final l10n = AppLocalizations.of(context);
  final cubit = context.read<WeatherAlertsCubit>();
  final name = await showCupertinoDialog<String>(
    context: context,
    builder: (_) => _AlertNameDialog(initialName: suggestedName),
  );
  if (name == null || name.trim().isEmpty) return;
  final saved = await cubit.save(label: name.trim(), point: point);
  if (!context.mounted) return;
  context.showToast(
    saved ? l10n.weatherAlertSaved : l10n.weatherAlertSaveFailed,
    tone: saved ? AppTone.positive : AppTone.critical,
  );
}

class _AlertNameDialog extends StatefulWidget {
  const _AlertNameDialog({required this.initialName});

  final String initialName;

  @override
  State<_AlertNameDialog> createState() => _AlertNameDialogState();
}

class _AlertNameDialogState extends State<_AlertNameDialog> {
  late final _controller = TextEditingController(text: widget.initialName);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return CupertinoAlertDialog(
      title: Text(l10n.weatherAlertSave),
      content: Padding(
        padding: const EdgeInsets.only(top: AppSpacing.sm),
        child: AppTextField(
          controller: _controller,
          label: l10n.weatherAlertLabel,
          autofocus: true,
          onSubmitted: (value) => Navigator.pop(context, value),
        ),
      ),
      actions: [
        CupertinoDialogAction(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        CupertinoDialogAction(
          isDefaultAction: true,
          onPressed: () => Navigator.pop(context, _controller.text),
          child: Text(l10n.done),
        ),
      ],
    );
  }
}
