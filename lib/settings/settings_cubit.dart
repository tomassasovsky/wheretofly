import 'dart:ui' show Locale;

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:settings_repository/settings_repository.dart';

/// Business logic: app-wide settings that affect the whole widget tree: the
/// selected [locale] (null = follow device) and the [themeMode].
class SettingsState extends Equatable {
  const SettingsState({this.locale, this.themeMode = AppThemeMode.system});

  final Locale? locale;
  final AppThemeMode themeMode;

  SettingsState copyWith({
    Locale? locale,
    AppThemeMode? themeMode,
    bool clearLocale = false,
  }) {
    return SettingsState(
      locale: clearLocale ? null : (locale ?? this.locale),
      themeMode: themeMode ?? this.themeMode,
    );
  }

  @override
  List<Object?> get props => [locale, themeMode];
}

class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit(this._repository)
      : super(
          SettingsState(
            locale: _repository.localeCode == null
                ? null
                : Locale(_repository.localeCode!),
            themeMode: _repository.themeMode,
          ),
        );

  final SettingsRepository _repository;

  /// Sets the app language. Pass null to follow the device locale.
  Future<void> setLanguage(String? code) async {
    await _repository.setLocaleCode(code);
    emit(
      code == null
          ? state.copyWith(clearLocale: true)
          : state.copyWith(locale: Locale(code)),
    );
  }

  /// Sets the app theme mode (system / light / dark).
  Future<void> setThemeMode(AppThemeMode mode) async {
    await _repository.setThemeMode(mode);
    emit(state.copyWith(themeMode: mode));
  }
}
