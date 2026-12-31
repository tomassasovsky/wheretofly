import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:where_to_fly/app/router/app_routes.dart';
import 'package:where_to_fly/auth/auth_cubit.dart';
import 'package:where_to_fly/auth/auth_navigation.dart';
import 'package:where_to_fly/auth/view/auth_form.dart';
import 'package:where_to_fly/l10n/gen/app_localizations.dart';
import 'package:where_to_fly/ui/ui.dart';

/// Email/password login screen.
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  var _navigatedAfterAuth = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _navigateAway() {
    if (_navigatedAfterAuth) return;
    _navigatedAfterAuth = true;
    navigateAfterAuthentication(context);
  }

  void _submit() => unawaited(
        context.read<AuthCubit>().login(
              email: _emailController.text.trim(),
              password: _passwordController.text,
            ),
      );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocConsumer<AuthCubit, AuthState>(
      listenWhen: (previous, current) =>
          current.isAuthenticated && !previous.isAuthenticated,
      listener: (context, state) => _navigateAway(),
      builder: (context, state) {
        final canSubmit = !state.isLoading && !state.isAuthenticated;
        return AuthForm(
          title: l10n.authLoginTitle,
          error: switch (state.errorMessage) {
            null => null,
            'auth_login_failed' => l10n.authLoginFailed,
            final message => message,
          },
          submitLabel: l10n.authLogIn,
          loading: state.isLoading,
          onSubmit: canSubmit ? _submit : null,
          fields: [
            AppTextField(
              controller: _emailController,
              label: l10n.authEmail,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autocorrect: false,
              autofillHints: const [AutofillHints.email],
            ),
            AppTextField(
              controller: _passwordController,
              label: l10n.authPassword,
              obscureText: true,
              autocorrect: false,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.password],
              onSubmitted: canSubmit ? (_) => _submit() : null,
            ),
          ],
          secondary: [
            AppButton(
              label: l10n.authSignUpPrompt,
              style: AppButtonStyle.secondary,
              onPressed: () => openSignUp(context),
            ),
            AppButton(
              key: const ValueKey('auth_continue_without_account'),
              label: l10n.authContinueWithoutAccount,
              style: AppButtonStyle.plain,
              onPressed: () => const MapTabRoute().replace(context),
            ),
          ],
        );
      },
    );
  }
}
