import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:where_to_fly/app/app_mode.dart';
import 'package:where_to_fly/app/router/app_routes.dart';
import 'package:where_to_fly/auth/auth_cubit.dart';
import 'package:where_to_fly/l10n/gen/app_localizations.dart';
import 'package:where_to_fly/theme/app_text.dart';
import 'package:where_to_fly/theme/app_tokens.dart';

/// Bootstrap screen shown while the initial session check runs.
class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  /// Background of the app icon.
  static const _background = Color(0xFF091020);
  static const _white = Color(0xFFFFFFFF);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocListener<AuthCubit, AuthState>(
      listenWhen: (previous, current) =>
          previous.status == AuthStatus.unknown &&
          current.status != AuthStatus.unknown,
      listener: (context, state) {
        if (state.isAuthenticated) {
          const MapTabRoute().replace(context);
        } else if (state.status == AuthStatus.unauthenticated) {
          if (AppMode.isMapOnly ||
              const bool.fromEnvironment('AUTH_LAND_ON_MAP')) {
            const MapTabRoute().replace(context);
          } else {
            const LoginRoute().replace(context);
          }
        }
      },
      child: AnnotatedRegion(
        value: SystemUiOverlayStyle.light,
        child: ColoredBox(
          color: _background,
          child: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Image.asset(
                      'assets/icon/app_icon_foreground.png',
                      width: 240,
                      height: 240,
                      excludeFromSemantics: true,
                    ),
                    Text(
                      l10n.appName,
                      style: context.text.largeTitle.copyWith(color: _white),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    const CupertinoActivityIndicator(color: _white),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      l10n.splashLoading,
                      style: context.text.callout.copyWith(
                        color: _white.withValues(alpha: 0.75),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
