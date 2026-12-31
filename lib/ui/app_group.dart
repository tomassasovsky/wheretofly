import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:where_to_fly/theme/app_haptics.dart';
import 'package:where_to_fly/theme/app_palette.dart';
import 'package:where_to_fly/theme/app_text.dart';
import 'package:where_to_fly/theme/app_tokens.dart';
import 'package:where_to_fly/ui/app_pressable.dart';

/// Rows on a shared surface, with an optional title above and note below.
class AppGroup extends StatelessWidget {
  const AppGroup({
    required this.children,
    this.title,
    this.footer,
    this.dividerIndent = AppSpacing.md,
    this.color,
    super.key,
  });

  final String? title;
  final String? footer;
  final List<Widget> children;
  final double dividerIndent;

  /// Overrides the surface colour, for groups that already sit on a surface.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (title case final title?) AppSectionTitle(title),
        ClipRSuperellipse(
          borderRadius: AppRadius.all(AppRadius.lg),
          child: ColoredBox(
            color: color ?? palette.surface,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (index, child) in children.indexed) ...[
                  if (index > 0) AppDivider(indent: dividerIndent),
                  child,
                ],
              ],
            ),
          ),
        ),
        if (footer case final footer?)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.xs,
              AppSpacing.md,
              0,
            ),
            child: Text(footer, style: context.text.footnote),
          ),
      ],
    );
  }
}

/// Title above a group or a section of a page.
class AppSectionTitle extends StatelessWidget {
  const AppSectionTitle(this.text, {this.trailing, super.key});

  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        0,
        AppSpacing.md,
        AppSpacing.xs,
      ),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(text, style: context.text.footnoteStrong),
            ),
          ),
          if (trailing case final trailing?) trailing,
        ],
      ),
    );
  }
}

/// Hairline between rows.
class AppDivider extends StatelessWidget {
  const AppDivider({this.indent = 0, super.key});

  final double indent;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsetsDirectional.only(start: indent),
      child: SizedBox(
        height: 1 / MediaQuery.devicePixelRatioOf(context),
        child: ColoredBox(color: context.palette.separator),
      ),
    );
  }
}

/// One row of an [AppGroup].
class AppRow extends StatelessWidget {
  const AppRow({
    required this.title,
    this.subtitle,
    this.value,
    this.leading,
    this.trailing,
    this.onPressed,
    this.showChevron = false,
    this.isLink = false,
    this.titleColor,
    super.key,
  });

  final String title;
  final String? subtitle;

  /// Current value, shown below the title when the text is large.
  final String? value;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onPressed;

  /// Shows that the row opens another screen of the app.
  final bool showChevron;

  /// Shows that the row opens a page outside the app.
  final bool isLink;
  final Color? titleColor;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = context.text;
    final stackValue = MediaQuery.textScalerOf(context).scale(17) > 24;

    final content = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 52),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        child: Row(
          children: [
            if (leading case final leading?) ...[
              leading,
              const SizedBox(width: AppSpacing.sm),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: text.body.copyWith(color: titleColor)),
                  if (subtitle case final subtitle?)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(subtitle, style: text.footnote),
                    ),
                  if (value case final value? when stackValue)
                    Text(
                      value,
                      style: text.callout.copyWith(color: palette.secondary),
                    ),
                ],
              ),
            ),
            if (value case final value? when !stackValue) ...[
              const SizedBox(width: AppSpacing.sm),
              Text(
                value,
                style: text.body.copyWith(color: palette.secondary),
              ),
            ],
            if (trailing case final trailing?) ...[
              const SizedBox(width: AppSpacing.sm),
              trailing,
            ],
            if (showChevron || isLink) ...[
              const SizedBox(width: AppSpacing.xs),
              Icon(
                isLink
                    ? CupertinoIcons.arrow_up_right
                    : CupertinoIcons.chevron_forward,
                size: 15,
                color: palette.tertiary,
              ),
            ],
          ],
        ),
      ),
    );

    if (onPressed == null) {
      // Trailing controls such as switches carry their own semantics, and
      // merging lets a screen reader read the title together with them.
      return MergeSemantics(child: content);
    }
    return AppPressable(
      onPressed: onPressed,
      effect: AppPressEffect.highlight,
      radius: AppRadius.sm,
      isLink: isLink,
      child: content,
    );
  }
}

/// Row with one of several exclusive options.
class AppOptionRow extends StatelessWidget {
  const AppOptionRow({
    required this.title,
    required this.selected,
    required this.onSelected,
    this.subtitle,
    this.lockedReason,
    super.key,
  });

  final String title;
  final String? subtitle;
  final bool selected;

  /// Why the option cannot be chosen. Null when it can.
  final String? lockedReason;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = context.text;
    final locked = lockedReason != null;

    return AppPressable(
      onPressed: locked
          ? null
          : () {
              if (selected) return;
              AppHaptics.selection();
              onSelected();
            },
      effect: AppPressEffect.highlight,
      radius: AppRadius.sm,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: (selected ? text.headline : text.body).copyWith(
                      color: locked ? palette.secondary : null,
                    ),
                  ),
                  if (subtitle case final subtitle?)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(subtitle, style: text.footnote),
                    ),
                  if (lockedReason case final reason?)
                    Padding(
                      padding: const EdgeInsets.only(top: AppSpacing.xxs),
                      child: Text(reason, style: text.footnoteStrong),
                    ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            _OptionMark(selected: selected, locked: locked),
          ],
        ),
      ),
    );
  }
}

class _OptionMark extends StatelessWidget {
  const _OptionMark({required this.selected, required this.locked});

  final bool selected;
  final bool locked;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    if (locked) {
      return SizedBox.square(
        dimension: 24,
        child: Icon(
          CupertinoIcons.lock_fill,
          size: 16,
          color: palette.tertiary,
        ),
      );
    }
    return AnimatedContainer(
      duration: AppMotion.of(context, AppMotion.quick),
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        color: selected ? palette.ink : palette.ink.withValues(alpha: 0),
        shape: BoxShape.circle,
        border: Border.all(
          color: selected ? palette.ink : palette.controlBorder,
          width: 1.5,
        ),
      ),
      child: selected
          ? Icon(CupertinoIcons.checkmark_alt, size: 16, color: palette.onInk)
          : null,
    );
  }
}

/// Row with a switch. A screen reader reads both as one control.
class AppSwitchRow extends StatelessWidget {
  const AppSwitchRow({
    required this.title,
    required this.value,
    required this.onChanged,
    super.key,
  });

  final String title;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return AppRow(
      title: title,
      trailing: CupertinoSwitch(
        value: value,
        onChanged: onChanged,
        activeTrackColor: palette.ink,
        inactiveTrackColor: palette.controlBorder,
        thumbColor: value ? palette.onInk : const Color(0xFFFFFFFF),
      ),
    );
  }
}
