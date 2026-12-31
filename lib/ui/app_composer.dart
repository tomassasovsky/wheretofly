import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:where_to_fly/theme/app_palette.dart';
import 'package:where_to_fly/theme/app_text.dart';
import 'package:where_to_fly/theme/app_tokens.dart';
import 'package:where_to_fly/ui/app_icon_button.dart';

/// Field and send button at the bottom of a conversation.
class AppComposer extends StatelessWidget {
  const AppComposer({
    required this.controller,
    required this.placeholder,
    required this.sendLabel,
    required this.sending,
    required this.onSend,
    super.key,
  });

  final TextEditingController controller;
  final String placeholder;
  final String sendLabel;
  final bool sending;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = context.text;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.surface,
        border: Border(top: BorderSide(color: palette.separator, width: 0.5)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.md, 8, 6, 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: CupertinoTextField(
                  controller: controller,
                  placeholder: placeholder,
                  placeholderStyle:
                      text.body.copyWith(color: palette.secondary),
                  style: text.body,
                  cursorColor: palette.ink,
                  minLines: 1,
                  maxLines: 4,
                  textInputAction: TextInputAction.send,
                  textCapitalization: TextCapitalization.sentences,
                  onSubmitted: sending ? null : (_) => onSend(),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: palette.background,
                    borderRadius: AppRadius.all(AppRadius.lg),
                    border: Border.all(color: palette.controlBorder),
                  ),
                ),
              ),
              if (sending)
                SizedBox.square(
                  dimension: AppSize.minTapTarget,
                  child: CupertinoActivityIndicator(color: palette.ink),
                )
              else
                ListenableBuilder(
                  listenable: controller,
                  builder: (context, _) => AppIconButton(
                    icon: CupertinoIcons.arrow_up_circle_fill,
                    label: sendLabel,
                    iconSize: 32,
                    onPressed: controller.text.trim().isEmpty ? null : onSend,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
