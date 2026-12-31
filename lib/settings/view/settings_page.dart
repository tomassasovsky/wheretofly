import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:messaging_repository/messaging_repository.dart';
import 'package:settings_repository/settings_repository.dart';
import 'package:where_to_fly/app/app_mode.dart';
import 'package:where_to_fly/app/router/app_routes.dart';
import 'package:where_to_fly/auth/auth_cubit.dart';
import 'package:where_to_fly/auth/auth_navigation.dart';
import 'package:where_to_fly/l10n/gen/app_localizations.dart';
import 'package:where_to_fly/messaging/cubit/notification_preferences_cubit.dart';
import 'package:where_to_fly/settings/settings_cubit.dart';
import 'package:where_to_fly/ui/ui.dart';
import 'package:where_to_fly/weather/weather_alerts_section.dart';
import 'package:where_to_fly/zone_sync/zone_freshness_text.dart';

/// Appearance, language, account, and where the data and rules come from.
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  static const sponsorUrl = 'https://cafecito.app/aquilesdev';
  static const websiteUrl = 'https://aquiles.dev';
  static const githubUrl = 'https://github.com/tomassasovsky';
  static const privacyPolicyUrl = 'https://dondevolar.aquiles.dev/privacy';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return PopScope(
      canPop: context.canPop(),
      onPopInvokedWithResult: (didPop, result) {
        if (didPop || !context.mounted) return;
        if (context.canPop()) {
          context.pop();
          return;
        }
        if (AppMode.isMapOnly) {
          const MapTabRoute().go(context);
        } else {
          const MeTabRoute().go(context);
        }
      },
      child: AppPage(
        title: l10n.settings,
        children: [
          const _AppSection(),
          if (!AppMode.isMapOnly) const _AccountSections(),
          AppGroup(
            title: l10n.settingsSectionData,
            footer: zoneFreshnessText(l10n, currentZones(context)),
            children: [
              AppRow(
                title: l10n.permissionsAndResources,
                subtitle: l10n.exploreResourcesSubtitle,
                showChevron: true,
                onPressed: () => unawaited(
                  const ResourcesRoute().push<void>(context),
                ),
              ),
              AppRow(
                title: l10n.flightDataSourcesTitle,
                subtitle: l10n.flightDataSourcesSettingsSubtitle,
                showChevron: true,
                onPressed: () => unawaited(
                  const FlightDataSourcesRoute().push<void>(context),
                ),
              ),
            ],
          ),
          AppGroup(
            title: l10n.settingsSectionAbout,
            footer: l10n.creditsDevelopedBy,
            children: [
              AppRow(
                title: l10n.sponsorMe,
                subtitle: l10n.sponsorMeDescription,
                isLink: true,
                onPressed: () => unawaited(openLink(context, sponsorUrl)),
              ),
              AppRow(
                title: l10n.privacyPolicy,
                subtitle: l10n.privacyPolicySubtitle,
                isLink: true,
                onPressed: () => unawaited(openLink(context, privacyPolicyUrl)),
              ),
              AppRow(
                title: l10n.attributions,
                subtitle: l10n.attributionsSubtitle,
                showChevron: true,
                onPressed: () => unawaited(
                  const AttributionsRoute().push<void>(context),
                ),
              ),
              AppRow(
                title: l10n.creditsGithub,
                isLink: true,
                onPressed: () => unawaited(openLink(context, githubUrl)),
              ),
              AppRow(
                title: l10n.creditsWebsite,
                isLink: true,
                onPressed: () => unawaited(openLink(context, websiteUrl)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AppSection extends StatelessWidget {
  const _AppSection();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<SettingsCubit, SettingsState>(
      builder: (context, state) {
        final cubit = context.read<SettingsCubit>();
        final themes = [
          (AppThemeMode.system, l10n.themeSystem),
          (AppThemeMode.light, l10n.themeLight),
          (AppThemeMode.dark, l10n.themeDark),
        ];
        final languages = [
          (null, l10n.languageSystem),
          ('es', l10n.languageSpanish),
          ('en', l10n.languageEnglish),
        ];
        final language = state.locale?.languageCode;
        return AppGroup(
          title: l10n.settingsSectionApp,
          children: [
            AppRow(
              title: l10n.language,
              value: languages.firstWhere((o) => o.$1 == language).$2,
              showChevron: true,
              onPressed: () => unawaited(
                showAppPicker<String?>(
                  context,
                  title: l10n.language,
                  selected: language,
                  options: languages,
                  onSelected: cubit.setLanguage,
                ),
              ),
            ),
            AppRow(
              title: l10n.theme,
              value: themes.firstWhere((o) => o.$1 == state.themeMode).$2,
              showChevron: true,
              onPressed: () => unawaited(
                showAppPicker<AppThemeMode>(
                  context,
                  title: l10n.theme,
                  selected: state.themeMode,
                  options: themes,
                  onSelected: cubit.setThemeMode,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _AccountSections extends StatelessWidget {
  const _AccountSections();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final auth = context.watch<AuthCubit>().state;
    if (!auth.isAuthenticated) {
      return AppGroup(
        title: l10n.authAccount,
        children: [
          AppRow(
            title: l10n.authLogIn,
            showChevron: true,
            onPressed: () => openLogin(context),
          ),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const WeatherAlertsSection(),
        const _NotificationsSection(),
        const SizedBox(height: AppSpacing.xl),
        AppGroup(
          title: l10n.authAccount,
          children: [
            AppRow(
              title: l10n.authLogOut,
              titleColor: context.palette.tone(AppTone.critical).foreground,
              onPressed: () => unawaited(context.read<AuthCubit>().logout()),
            ),
          ],
        ),
      ],
    );
  }
}

class _NotificationsSection extends StatelessWidget {
  const _NotificationsSection();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<NotificationPreferencesCubit,
        NotificationPreferencesState>(
      builder: (context, state) {
        if (state.status == NotificationPreferencesStatus.initial) {
          return const SizedBox.shrink();
        }
        final loading = state.status == NotificationPreferencesStatus.loading;
        final prefs = state.preferences;

        Widget row(
          String title,
          bool value,
          NotificationPreferences Function(bool value) change,
        ) {
          return AppSwitchRow(
            title: title,
            value: value,
            onChanged: loading
                ? null
                : (value) => context
                    .read<NotificationPreferencesCubit>()
                    .update(change(value)),
          );
        }

        return Padding(
          padding: const EdgeInsets.only(top: AppSpacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (state.status == NotificationPreferencesStatus.error) ...[
                AppNotice(
                  tone: AppTone.critical,
                  message: l10n.notificationPrefsLoadFailed,
                ),
                const SizedBox(height: AppSpacing.sm),
              ],
              AppGroup(
                title: l10n.notificationPrefsTitle,
                children: [
                  row(
                    l10n.notificationPrefsFollows,
                    prefs.follows,
                    (value) => prefs.copyWith(follows: value),
                  ),
                  row(
                    l10n.notificationPrefsMessages,
                    prefs.messages,
                    (value) => prefs.copyWith(messages: value),
                  ),
                  row(
                    l10n.notificationPrefsComments,
                    prefs.comments,
                    (value) => prefs.copyWith(comments: value),
                  ),
                  row(
                    l10n.notificationPrefsWeather,
                    prefs.weather,
                    (value) => prefs.copyWith(weather: value),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
