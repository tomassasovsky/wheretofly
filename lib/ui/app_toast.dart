import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:where_to_fly/theme/app_palette.dart';
import 'package:where_to_fly/theme/app_text.dart';
import 'package:where_to_fly/theme/app_tokens.dart';
import 'package:where_to_fly/ui/app_notice.dart';
import 'package:where_to_fly/ui/app_panel.dart';

/// Short message about something that just happened. It appears below the
/// navigation bar, leaves by itself, and can be swiped or tapped away.
abstract final class AppToast {
  static OverlayEntry? _current;

  static void show(
    BuildContext context,
    String message, {
    AppTone tone = AppTone.neutral,
  }) {
    final overlay = Navigator.of(context, rootNavigator: true).overlay;
    if (overlay == null) return;
    hide();
    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (context) => _Toast(
        message: message,
        tone: tone,
        onDismissed: () {
          if (_current == entry) hide();
        },
      ),
    );
    _current = entry;
    overlay.insert(entry);
  }

  static void hide() {
    final entry = _current;
    _current = null;
    if (entry == null) return;
    if (entry.mounted) entry.remove();
    entry.dispose();
  }
}

extension AppToastContext on BuildContext {
  void showToast(String message, {AppTone tone = AppTone.neutral}) =>
      AppToast.show(this, message, tone: tone);
}

class _Toast extends StatefulWidget {
  const _Toast({
    required this.message,
    required this.tone,
    required this.onDismissed,
  });

  final String message;
  final AppTone tone;
  final VoidCallback onDismissed;

  @override
  State<_Toast> createState() => _ToastState();
}

class _ToastState extends State<_Toast> with SingleTickerProviderStateMixin {
  late final _animation = AnimationController(
    vsync: this,
    duration: AppMotion.standard,
    reverseDuration: AppMotion.quick,
  );
  Timer? _timer;
  var _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (AppMotion.isReduced(context)) {
      _animation.value = 1;
    } else {
      unawaited(_animation.forward());
    }
    // Long messages stay longer. With a screen reader the message waits until
    // it is dismissed.
    if (MediaQuery.accessibleNavigationOf(context)) return;
    final reading = Duration(milliseconds: 2500 + widget.message.length * 45);
    _timer = Timer(reading, _dismiss);
  }

  Future<void> _dismiss() async {
    _timer?.cancel();
    if (!mounted) return;
    if (!AppMotion.isReduced(context)) await _animation.reverse();
    if (mounted) widget.onDismissed();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _animation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.palette.tone(widget.tone);
    final curved = CurvedAnimation(parent: _animation, curve: AppMotion.curve);
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            60,
            AppSpacing.md,
            0,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: FadeTransition(
                opacity: curved,
                child: SlideTransition(
                  position: Tween(
                    begin: const Offset(0, -0.3),
                    end: Offset.zero,
                  ).animate(curved),
                  child: GestureDetector(
                    onTap: _dismiss,
                    onVerticalDragEnd: (_) => _dismiss(),
                    child: Semantics(
                      liveRegion: true,
                      container: true,
                      child: AppPanel(
                        radius: AppRadius.md,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.md,
                            vertical: AppSpacing.sm,
                          ),
                          child: Row(
                            children: [
                              Icon(
                                appToneIcon(widget.tone),
                                size: 20,
                                color: colors.foreground,
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Expanded(
                                child: Text(
                                  widget.message,
                                  style: context.text.callout,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
