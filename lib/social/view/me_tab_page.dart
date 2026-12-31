import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:where_to_fly/app/router/app_routes.dart';
import 'package:where_to_fly/auth/auth_cubit.dart';
import 'package:where_to_fly/auth/auth_navigation.dart';
import 'package:where_to_fly/l10n/gen/app_localizations.dart';
import 'package:where_to_fly/social/view/profile_page.dart';
import 'package:where_to_fly/ui/ui.dart';

/// Profile tab — own profile when signed in, account hub otherwise.
class MeTabPage extends StatelessWidget {
  const MeTabPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, authState) {
        final handle = authState.session?.handle;
        if (authState.isAuthenticated && handle != null) {
          return ProfilePage(handle: handle, isOwnProfile: true);
        }
        return const _AccountHub();
      },
    );
  }
}

class _AccountHub extends StatelessWidget {
  const _AccountHub();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppPage(
      title: l10n.navProfile,
      showBack: false,
      trailing: AppIconButton(
        icon: CupertinoIcons.gear,
        label: l10n.settings,
        onPressed: () => unawaited(const SettingsRoute().push<void>(context)),
      ),
      children: [
        Text(l10n.profileSignInPrompt, style: context.text.callout),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppButton(
              label: l10n.authLogIn,
              onPressed: () => openLogin(context),
            ),
            const SizedBox(height: AppSpacing.xs),
            AppButton(
              label: l10n.authSignUpPrompt,
              style: AppButtonStyle.secondary,
              onPressed: () => openSignUp(context),
            ),
          ],
        ),
      ],
    );
  }
}
