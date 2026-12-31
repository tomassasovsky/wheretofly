import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:where_to_fly/theme/app_palette.dart';
import 'package:where_to_fly/theme/app_text.dart';
import 'package:where_to_fly/theme/app_tokens.dart';
import 'package:where_to_fly/ui/app_button.dart';

/// Empty, error or signed-out state of a screen.
class AppStateView extends StatelessWidget {
  const AppStateView({
    required this.icon,
    required this.title,
    this.message,
    this.actionLabel,
    this.onAction,
    super.key,
  });

  final IconData icon;
  final String title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = context.text;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 36, color: palette.tertiary),
              const SizedBox(height: AppSpacing.md),
              Text(title, textAlign: TextAlign.center, style: text.headline),
              if (message case final message?) ...[
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: text.callout.copyWith(color: palette.secondary),
                ),
              ],
              if (actionLabel case final label?) ...[
                const SizedBox(height: AppSpacing.lg),
                AppButton(
                  label: label,
                  onPressed: onAction,
                  style: AppButtonStyle.secondary,
                  expand: false,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Loading state of a screen.
class AppLoadingView extends StatelessWidget {
  const AppLoadingView({this.label, super.key});

  final String? label;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CupertinoActivityIndicator(
            radius: 13,
            color: context.palette.secondary,
          ),
          if (label case final label?) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(label, style: context.text.footnote),
          ],
        ],
      ),
    );
  }
}
