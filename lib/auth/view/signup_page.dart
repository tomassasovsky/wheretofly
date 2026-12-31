import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:where_to_fly/auth/auth_cubit.dart';
import 'package:where_to_fly/auth/auth_navigation.dart';
import 'package:where_to_fly/auth/view/auth_form.dart';
import 'package:where_to_fly/l10n/gen/app_localizations.dart';
import 'package:where_to_fly/ui/ui.dart';

/// Account registration screen.
class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _handleController = TextEditingController();
  final _displayNameController = TextEditingController();
  var _navigatedAfterAuth = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _handleController.dispose();
    _displayNameController.dispose();
    super.dispose();
  }

  void _navigateAway() {
    if (_navigatedAfterAuth) return;
    _navigatedAfterAuth = true;
    navigateAfterAuthentication(context);
  }

  void _submit() => unawaited(
        context.read<AuthCubit>().signUp(
              email: _emailController.text.trim(),
              password: _passwordController.text,
              handle: _handleController.text.trim(),
              displayName: _displayNameController.text.trim(),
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
          title: l10n.authSignUpTitle,
          error: switch (state.errorMessage) {
            null => null,
            'auth_signup_failed' => l10n.authSignUpFailed,
            final message => message,
          },
          submitLabel: l10n.authSignUpTitle,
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
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.newPassword],
            ),
            AppTextField(
              controller: _handleController,
              label: l10n.authHandle,
              autocorrect: false,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.newUsername],
              prefix: Text('@', style: context.text.body),
            ),
            AppTextField(
              controller: _displayNameController,
              label: l10n.authDisplayName,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.name],
              onSubmitted: canSubmit ? (_) => _submit() : null,
            ),
          ],
        );
      },
    );
  }
}
