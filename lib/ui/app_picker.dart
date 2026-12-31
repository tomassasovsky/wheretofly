import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:where_to_fly/l10n/gen/app_localizations.dart';
import 'package:where_to_fly/theme/app_haptics.dart';
import 'package:where_to_fly/theme/app_palette.dart';
import 'package:where_to_fly/theme/app_text.dart';
import 'package:where_to_fly/theme/app_tokens.dart';

/// Lets the user choose one of a few [options]. Calls [onSelected] only when
/// the choice is different from [selected].
Future<void> showAppPicker<T>(
  BuildContext context, {
  required String title,
  required T selected,
  required List<(T, String)> options,
  required ValueChanged<T> onSelected,
}) {
  return showCupertinoModalPopup<void>(
    context: context,
    builder: (context) {
      final ink = context.palette.ink;
      final text = context.text;
      return CupertinoActionSheet(
        title: Text(title),
        actions: [
          for (final (value, label) in options)
            Semantics(
              selected: value == selected,
              inMutuallyExclusiveGroup: true,
              child: CupertinoActionSheetAction(
                onPressed: () {
                  Navigator.of(context).pop();
                  if (value == selected) return;
                  AppHaptics.selection();
                  onSelected(value);
                },
                child: Row(
                  children: [
                    const SizedBox(width: 24 + AppSpacing.xs),
                    Expanded(
                      child: Text(
                        label,
                        textAlign: TextAlign.center,
                        style: value == selected ? text.headline : text.body,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    SizedBox(
                      width: 24,
                      child: value == selected
                          ? Icon(
                              CupertinoIcons.checkmark_alt,
                              size: 20,
                              color: ink,
                            )
                          : null,
                    ),
                  ],
                ),
              ),
            ),
        ],
        cancelButton: CupertinoActionSheetAction(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(
            AppLocalizations.of(context).cancel,
            style: text.headline,
          ),
        ),
      );
    },
  );
}
