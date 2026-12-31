import 'package:where_to_fly/ui/ui.dart';

/// Layout shared by sign-in and sign-up: fields, error, main action, others.
class AuthForm extends StatelessWidget {
  const AuthForm({
    required this.title,
    required this.fields,
    required this.submitLabel,
    required this.onSubmit,
    required this.loading,
    this.error,
    this.secondary = const [],
    super.key,
  });

  final String title;
  final List<Widget> fields;
  final String? error;
  final String submitLabel;

  /// Null while the form cannot be sent.
  final VoidCallback? onSubmit;
  final bool loading;
  final List<Widget> secondary;

  @override
  Widget build(BuildContext context) {
    return AppPage(
      title: title,
      maxWidth: 440,
      children: [
        AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (error case final error?) ...[
                Semantics(
                  liveRegion: true,
                  container: true,
                  child: AppNotice(tone: AppTone.critical, message: error),
                ),
                const SizedBox(height: AppSpacing.md),
              ],
              for (final field in fields) ...[
                field,
                const SizedBox(height: AppSpacing.md),
              ],
              const SizedBox(height: AppSpacing.xs),
              AppButton(
                label: submitLabel,
                loading: loading,
                onPressed: onSubmit,
              ),
              for (final action in secondary) ...[
                const SizedBox(height: AppSpacing.xs),
                action,
              ],
            ],
          ),
        ),
      ],
    );
  }
}
