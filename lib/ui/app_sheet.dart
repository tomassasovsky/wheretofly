import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:where_to_fly/l10n/gen/app_localizations.dart';
import 'package:where_to_fly/theme/app_palette.dart';
import 'package:where_to_fly/theme/app_text.dart';
import 'package:where_to_fly/theme/app_tokens.dart';
import 'package:where_to_fly/ui/app_button.dart';

/// Opens a sheet over the current screen. On a wide screen, and with reduced
/// motion, it is a centred panel that fades in.
Future<T?> showAppSheet<T>(
  BuildContext context, {
  required ScrollableWidgetBuilder builder,
}) {
  final wide = MediaQuery.sizeOf(context).width >= AppSize.wideLayout;
  if (!wide && !AppMotion.isReduced(context)) {
    return showCupertinoSheet<T>(
      context: context,
      scrollableBuilder: builder,
    );
  }
  return Navigator.of(context, rootNavigator: true).push<T>(
    RawDialogRoute<T>(
      barrierLabel: AppLocalizations.of(context).close,
      barrierColor: const Color(0x66000000),
      transitionDuration: AppMotion.of(context, AppMotion.quick),
      transitionBuilder: (context, animation, _, child) =>
          FadeTransition(opacity: animation, child: child),
      pageBuilder: (context, _, __) => _CentredSheet(builder: builder),
    ),
  );
}

class _CentredSheet extends StatefulWidget {
  const _CentredSheet({required this.builder});

  final ScrollableWidgetBuilder builder;

  @override
  State<_CentredSheet> createState() => _CentredSheetState();
}

class _CentredSheetState extends State<_CentredSheet> {
  final _controller = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      minimum: const EdgeInsets.all(AppSpacing.md),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520, maxHeight: 760),
          child: ClipRSuperellipse(
            borderRadius: AppRadius.all(AppRadius.xl),
            child: MediaQuery.removePadding(
              context: context,
              removeTop: true,
              removeBottom: true,
              child: Builder(
                builder: (context) => widget.builder(context, _controller),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Content of a sheet: title, done button and scrolling children, with an
/// optional [footer] that stays in view.
class AppSheetScaffold extends StatelessWidget {
  const AppSheetScaffold({
    required this.title,
    required this.controller,
    required this.children,
    this.footer,
    this.footerColor,
    this.scrollKey,
    super.key,
  });

  final String title;
  final ScrollController controller;
  final List<Widget> children;
  final Widget? footer;

  /// Background of [footer]. The surface colour when null.
  final Color? footerColor;
  final Key? scrollKey;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final insets = MediaQuery.paddingOf(context);
    return ColoredBox(
      color: palette.background,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.sm,
              AppSpacing.xs,
              AppSpacing.xs,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(title, style: context.text.title),
                  ),
                ),
                AppButton(
                  label: AppLocalizations.of(context).done,
                  style: AppButtonStyle.plain,
                  expand: false,
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              key: scrollKey,
              controller: controller,
              padding: EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.xs,
                AppSpacing.md,
                AppSpacing.xl + (footer == null ? insets.bottom : 0),
              ),
              children: [
                for (final (index, child) in children.indexed) ...[
                  if (index > 0) const SizedBox(height: AppSpacing.xl),
                  child,
                ],
              ],
            ),
          ),
          if (footer case final footer?)
            DecoratedBox(
              decoration: BoxDecoration(
                color: footerColor ?? palette.surface,
                border: footerColor == null
                    ? Border(
                        top: BorderSide(color: palette.separator, width: 0.5),
                      )
                    : null,
              ),
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.sm,
                  AppSpacing.md,
                  AppSpacing.sm + insets.bottom,
                ),
                child: footer,
              ),
            ),
        ],
      ),
    );
  }
}
