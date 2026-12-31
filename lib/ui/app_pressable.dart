import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:where_to_fly/theme/app_palette.dart';
import 'package:where_to_fly/theme/app_tokens.dart';

/// How an [AppPressable] shows that it is being pressed.
enum AppPressEffect {
  /// Shrinks and dims slightly. For buttons and floating controls.
  shrink,

  /// Changes the background. For rows in a group.
  highlight,

  /// Dims only. For text links and media.
  dim,
}

/// Base of everything that can be tapped: press feedback, keyboard focus and
/// screen reader semantics in one place.
class AppPressable extends StatefulWidget {
  const AppPressable({
    required this.onPressed,
    required this.child,
    this.effect = AppPressEffect.shrink,
    this.radius = AppRadius.md,
    this.semanticLabel,
    this.semanticHint,
    this.selected,
    this.expanded,
    this.isLink = false,
    this.inMutuallyExclusiveGroup = false,
    super.key,
  });

  /// Null when the control is disabled.
  final VoidCallback? onPressed;
  final Widget child;
  final AppPressEffect effect;

  /// Corner radius of the focus ring and the pressed background.
  final double radius;

  /// Replaces the text of [child] for screen readers.
  final String? semanticLabel;
  final String? semanticHint;
  final bool? selected;
  final bool? expanded;
  final bool isLink;
  final bool inMutuallyExclusiveGroup;

  @override
  State<AppPressable> createState() => _AppPressableState();
}

class _AppPressableState extends State<AppPressable> {
  var _pressed = false;
  var _focused = false;

  bool get _enabled => widget.onPressed != null;

  void _setPressed(bool value) {
    if (_pressed == value || !mounted) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final duration = AppMotion.of(
      context,
      _pressed ? const Duration(milliseconds: 60) : AppMotion.quick,
    );
    final pressed = _pressed && _enabled;

    var child = widget.child;
    switch (widget.effect) {
      case AppPressEffect.shrink:
        child = AnimatedScale(
          scale: pressed && !AppMotion.isReduced(context) ? 0.97 : 1,
          duration: duration,
          curve: AppMotion.curve,
          child: AnimatedOpacity(
            opacity: pressed ? 0.8 : 1,
            duration: duration,
            child: child,
          ),
        );
      case AppPressEffect.highlight:
        child = AnimatedContainer(
          duration: duration,
          color:
              pressed ? palette.pressed : palette.pressed.withValues(alpha: 0),
          child: child,
        );
      case AppPressEffect.dim:
        child = AnimatedOpacity(
          opacity: pressed ? 0.55 : 1,
          duration: duration,
          child: child,
        );
    }

    return Semantics(
      container: true,
      button: !widget.isLink,
      link: widget.isLink,
      enabled: _enabled,
      label: widget.semanticLabel,
      hint: widget.semanticHint,
      selected: widget.selected,
      expanded: widget.expanded,
      inMutuallyExclusiveGroup: widget.inMutuallyExclusiveGroup,
      onTap: widget.onPressed,
      child: FocusableActionDetector(
        enabled: _enabled,
        mouseCursor:
            _enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
        onShowFocusHighlight: (value) => setState(() => _focused = value),
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) => widget.onPressed?.call(),
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          onTapDown: _enabled ? (_) => _setPressed(true) : null,
          onTapUp: _enabled ? (_) => _setPressed(false) : null,
          onTapCancel: _enabled ? () => _setPressed(false) : null,
          onTap: widget.onPressed,
          child: DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: ShapeDecoration(
              shape: RoundedSuperellipseBorder(
                borderRadius: AppRadius.all(widget.radius),
                side: _focused
                    ? BorderSide(color: palette.ink, width: 2)
                    : BorderSide.none,
              ),
            ),
            child: widget.semanticLabel == null
                ? child
                : ExcludeSemantics(child: child),
          ),
        ),
      ),
    );
  }
}
