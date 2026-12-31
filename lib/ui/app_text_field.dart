import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:where_to_fly/theme/app_palette.dart';
import 'package:where_to_fly/theme/app_text.dart';
import 'package:where_to_fly/theme/app_tokens.dart';

/// Text field with its label above, so the label stays visible while typing.
class AppTextField extends StatelessWidget {
  const AppTextField({
    required this.controller,
    this.label,
    this.placeholder,
    this.focusNode,
    this.keyboardType,
    this.textInputAction,
    this.obscureText = false,
    this.autocorrect = true,
    this.autofocus = false,
    this.enabled = true,
    this.minLines,
    this.maxLines = 1,
    this.autofillHints = const [],
    this.textCapitalization = TextCapitalization.none,
    this.prefix,
    this.onChanged,
    this.onSubmitted,
    super.key,
  });

  final TextEditingController controller;
  final String? label;
  final String? placeholder;
  final FocusNode? focusNode;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final bool obscureText;
  final bool autocorrect;
  final bool autofocus;
  final bool enabled;
  final int? minLines;
  final int? maxLines;
  final List<String> autofillHints;
  final TextCapitalization textCapitalization;
  final Widget? prefix;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = context.text;
    final field = CupertinoTextField(
      controller: controller,
      focusNode: focusNode,
      placeholder: placeholder,
      placeholderStyle: text.body.copyWith(color: palette.tertiary),
      style: text.body,
      cursorColor: palette.ink,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      obscureText: obscureText,
      autocorrect: autocorrect,
      autofocus: autofocus,
      enabled: enabled,
      minLines: minLines,
      maxLines: maxLines,
      autofillHints: autofillHints,
      textCapitalization: textCapitalization,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      prefix: prefix == null
          ? null
          : Padding(
              padding: const EdgeInsetsDirectional.only(start: AppSpacing.sm),
              child: prefix,
            ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: 13,
      ),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: AppRadius.all(AppRadius.sm),
        border: Border.all(color: palette.controlBorder),
      ),
    );
    final label = this.label;
    if (label == null) return field;
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.only(
              left: AppSpacing.xxs,
              bottom: AppSpacing.xxs,
            ),
            child: Text(label, style: text.footnoteStrong),
          ),
          field,
        ],
      ),
    );
  }
}
