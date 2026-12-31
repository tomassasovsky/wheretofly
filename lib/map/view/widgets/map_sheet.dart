import 'package:where_to_fly/l10n/gen/app_localizations.dart';
import 'package:where_to_fly/ui/ui.dart';

/// Panel over the map with a [header] that stays in place and a [body] that
/// scrolls when it does not fit. It is attached to the bottom of a phone
/// screen, and floats beside the map on a wide one.
class MapSheet extends StatelessWidget {
  const MapSheet({
    required this.header,
    required this.body,
    required this.maxHeight,
    required this.floating,
    this.contentKey,
    this.subject,
    this.headerColor,
    this.onHeaderColor,
    this.expanded = false,
    this.onExpandedChanged,
    super.key,
  });

  final Widget header;
  final List<Widget> body;
  final double maxHeight;

  /// Floats with all its corners rounded, instead of touching the bottom.
  final bool floating;

  /// Key of the content, whose size is the final size of the sheet while the
  /// sheet itself is still growing.
  final Key? contentKey;

  /// What the sheet is about. A new subject starts at the top of the sheet.
  final Object? subject;
  final Color? headerColor;
  final Color? onHeaderColor;
  final bool expanded;

  /// Null when the sheet has a single size.
  final ValueChanged<bool>? onExpandedChanged;

  static const _dragVelocity = 200.0;

  /// From this text size on, or below this height, the header can take most
  /// of the sheet, so it scrolls with the body.
  static const _largeText = 1.6;
  static const _lowSheet = 320.0;

  void _onDragEnd(DragEndDetails details) {
    final velocity = details.primaryVelocity ?? 0;
    if (velocity < -_dragVelocity && !expanded) onExpandedChanged?.call(true);
    if (velocity > _dragVelocity && expanded) onExpandedChanged?.call(false);
  }

  bool _onScroll(ScrollUpdateNotification notification) {
    final pulledDown =
        notification.dragDetails != null && notification.metrics.pixels < -48;
    if (pulledDown && expanded) onExpandedChanged?.call(false);
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final safeBottom = floating ? 0.0 : MediaQuery.paddingOf(context).bottom;
    final resizable = onExpandedChanged != null;
    final headerScrolls = maxHeight < _lowSheet ||
        MediaQuery.textScalerOf(context).scale(10) / 10 > _largeText;
    const radius = Radius.circular(AppRadius.xl);
    final corners = floating
        ? const BorderRadius.all(radius)
        : const BorderRadius.vertical(top: radius);

    final headerContent = AnimatedContainer(
      duration: AppMotion.of(context, AppMotion.standard),
      color: headerColor ?? palette.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!floating)
            _Grabber(
              color: (onHeaderColor ?? palette.ink).withValues(
                alpha: onHeaderColor == null ? 0.18 : 0.4,
              ),
              expanded: resizable ? expanded : null,
              onPressed: resizable ? () => onExpandedChanged!(!expanded) : null,
            )
          else
            const SizedBox(height: AppSpacing.md),
          header,
        ],
      ),
    );

    return DecoratedBox(
      decoration: ShapeDecoration(
        shape: RoundedSuperellipseBorder(borderRadius: corners),
        shadows: [
          BoxShadow(
            color: palette.shadow,
            blurRadius: 28,
            offset: Offset(0, floating ? 6 : -2),
          ),
        ],
      ),
      child: ClipRSuperellipse(
        borderRadius: corners,
        child: ColoredBox(
          color: palette.surface,
          child: AppAnimatedSize(
            // Keeps its size when another kind of sheet takes its place, so it
            // grows from the old size to the new one.
            sizeKey: switch (contentKey) {
              final key? => GlobalObjectKey(key),
              null => null,
            },
            child: ConstrainedBox(
              key: contentKey,
              constraints: BoxConstraints(maxHeight: maxHeight),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (headerScrolls)
                    const SizedBox.shrink()
                  else if (resizable)
                    GestureDetector(
                      excludeFromSemantics: true,
                      onVerticalDragEnd: _onDragEnd,
                      child: headerContent,
                    )
                  else
                    headerContent,
                  Flexible(
                    child: NotificationListener<ScrollUpdateNotification>(
                      onNotification: _onScroll,
                      child: SingleChildScrollView(
                        key: ValueKey(subject),
                        padding: EdgeInsets.only(
                          bottom: safeBottom + AppSpacing.sm,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (headerScrolls) headerContent,
                            ...body,
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Grabber extends StatelessWidget {
  const _Grabber({
    required this.color,
    required this.expanded,
    required this.onPressed,
  });

  final Color color;
  final bool? expanded;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final bar = Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xs, bottom: AppSpacing.xs),
      child: Center(
        child: Container(
          width: 36,
          height: 5,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
      ),
    );
    if (onPressed == null) return ExcludeSemantics(child: bar);
    final l10n = AppLocalizations.of(context);
    return Semantics(
      button: true,
      expanded: expanded,
      label: expanded! ? l10n.hideDetails : l10n.seeDetails,
      onTap: onPressed,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTap: onPressed,
        child: bar,
      ),
    );
  }
}
