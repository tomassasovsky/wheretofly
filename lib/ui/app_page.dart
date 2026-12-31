import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:where_to_fly/app/router/app_routes.dart';
import 'package:where_to_fly/l10n/gen/app_localizations.dart';
import 'package:where_to_fly/theme/app_palette.dart';
import 'package:where_to_fly/theme/app_text.dart';
import 'package:where_to_fly/theme/app_tokens.dart';
import 'package:where_to_fly/ui/app_icon_button.dart';

/// Leaves the page. A page that was opened from a link has nothing to go back
/// to, so there the button leads to the map.
class AppBackButton extends StatelessWidget {
  const AppBackButton({this.close = false, this.onPressed, super.key});

  /// Shows a cross instead of a chevron, for pages that slide up.
  final bool close;

  /// Replaces leaving the page.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (onPressed != null) {
      return AppIconButton(
        icon: CupertinoIcons.chevron_back,
        label: l10n.back,
        onPressed: onPressed,
      );
    }
    final canPop = ModalRoute.of(context)?.canPop ?? false;
    if (!canPop) {
      if (GoRouter.maybeOf(context) == null) return const SizedBox.shrink();
      return AppIconButton(
        icon: CupertinoIcons.map,
        label: l10n.goToMap,
        onPressed: () => const MapTabRoute().go(context),
      );
    }
    return AppIconButton(
      icon: close ? CupertinoIcons.xmark : CupertinoIcons.chevron_back,
      label: close ? l10n.close : l10n.back,
      onPressed: () => Navigator.of(context).maybePop(),
    );
  }
}

/// Navigation bar used by every page. The title fades in when [showTitle]
/// becomes true.
class AppNavigationBar extends StatelessWidget
    implements ObstructingPreferredSizeWidget {
  const AppNavigationBar({
    required this.title,
    this.showTitle = true,
    this.showBack = true,
    this.close = false,
    this.onBack,
    this.trailing,
    super.key,
  });

  final String title;
  final bool showTitle;
  final bool showBack;
  final bool close;
  final VoidCallback? onBack;
  final Widget? trailing;

  @override
  Size get preferredSize =>
      const Size.fromHeight(kMinInteractiveDimensionCupertino);

  @override
  bool shouldFullyObstruct(BuildContext context) => false;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return CupertinoNavigationBar(
      transitionBetweenRoutes: false,
      automaticallyImplyLeading: false,
      automaticallyImplyMiddle: false,
      padding: const EdgeInsetsDirectional.symmetric(horizontal: 6),
      backgroundColor:
          palette.background.withValues(alpha: palette.glassOpacity),
      border: Border(
        bottom: BorderSide(color: palette.separator, width: 0.5),
      ),
      leading: showBack ? AppBackButton(close: close, onPressed: onBack) : null,
      middle: AnimatedOpacity(
        opacity: showTitle ? 1 : 0,
        duration: AppMotion.of(context, AppMotion.quick),
        child: ExcludeSemantics(
          excluding: !showTitle,
          child: Semantics(
            header: true,
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.text.headline,
            ),
          ),
        ),
      ),
      trailing: trailing,
    );
  }
}

/// Page with a large title and scrolling content.
class AppPage extends StatefulWidget {
  const AppPage({
    required this.title,
    required this.children,
    this.trailing,
    this.showBack = true,
    this.spacing = AppSpacing.xl,
    this.maxWidth = AppSize.readableWidth,
    this.controller,
    this.onBack,
    this.onRefresh,
    super.key,
  });

  final String title;
  final List<Widget> children;
  final Widget? trailing;
  final bool showBack;

  /// Space between [children].
  final double spacing;
  final double maxWidth;
  final ScrollController? controller;

  /// Replaces leaving the page with the back button.
  final VoidCallback? onBack;

  /// Called when the page is pulled down.
  final Future<void> Function()? onRefresh;

  @override
  State<AppPage> createState() => _AppPageState();
}

class _AppPageState extends State<AppPage> {
  var _showTitle = false;

  bool _onScroll(ScrollUpdateNotification notification) {
    if (notification.depth != 0) return false;
    final show = notification.metrics.pixels > 40;
    if (show != _showTitle) setState(() => _showTitle = show);
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return CupertinoPageScaffold(
      backgroundColor: palette.background,
      navigationBar: AppNavigationBar(
        title: widget.title,
        showTitle: _showTitle,
        showBack: widget.showBack,
        onBack: widget.onBack,
        trailing: widget.trailing,
      ),
      child: NotificationListener<ScrollUpdateNotification>(
        onNotification: _onScroll,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final insets = MediaQuery.paddingOf(context);
            final side = ((constraints.maxWidth - widget.maxWidth) / 2)
                .clamp(AppSpacing.md, double.infinity);
            return CupertinoScrollbar(
              controller: widget.controller,
              child: CustomScrollView(
                controller: widget.controller,
                primary: widget.controller == null ? null : false,
                physics: widget.onRefresh == null
                    ? null
                    : const BouncingScrollPhysics(
                        parent: AlwaysScrollableScrollPhysics(),
                      ),
                slivers: [
                  if (widget.onRefresh case final onRefresh?)
                    CupertinoSliverRefreshControl(
                      onRefresh: onRefresh,
                      builder: (context, mode, pulled, trigger, extent) =>
                          // The bar covers the top of the content.
                          Transform.translate(
                        offset: Offset(0, insets.top),
                        child:
                            CupertinoSliverRefreshControl.buildRefreshIndicator(
                          context,
                          mode,
                          pulled,
                          trigger,
                          extent,
                        ),
                      ),
                    ),
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(
                      side + insets.left,
                      insets.top + AppSpacing.xs,
                      side + insets.right,
                      insets.bottom + AppSpacing.xxl,
                    ),
                    sliver: SliverList.list(
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.xxs,
                          ),
                          child: Semantics(
                            header: true,
                            child: Text(
                              widget.title,
                              style: context.text.largeTitle,
                            ),
                          ),
                        ),
                        for (final (index, child)
                            in widget.children.indexed) ...[
                          SizedBox(
                            height: index == 0 ? AppSpacing.md : widget.spacing,
                          ),
                          child,
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
