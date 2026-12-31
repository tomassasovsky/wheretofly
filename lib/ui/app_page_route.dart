import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:where_to_fly/theme/app_tokens.dart';

/// Page of a route: slides in like an iOS page, or appears at once when
/// reduced motion is on.
Page<void> appPage(
  BuildContext context,
  GoRouterState state,
  Widget child, {
  bool fullscreenDialog = false,
}) {
  if (AppMotion.isReduced(context)) {
    return NoTransitionPage<void>(
      key: state.pageKey,
      name: state.name ?? state.path,
      child: child,
    );
  }
  return CupertinoPage<void>(
    key: state.pageKey,
    name: state.name ?? state.path,
    fullscreenDialog: fullscreenDialog,
    child: child,
  );
}
