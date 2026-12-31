import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:where_to_fly/theme/app_tokens.dart';

/// Follows the size of its [child] with the standard motion of the app.
class AppAnimatedSize extends StatelessWidget {
  const AppAnimatedSize({required this.child, this.sizeKey, super.key});

  final Widget child;

  /// Global key that keeps the size when this moves in the tree.
  final GlobalKey? sizeKey;

  @override
  Widget build(BuildContext context) {
    // [AnimatedSize] throws with a duration of zero.
    if (AppMotion.isReduced(context)) return child;
    return AnimatedSize(
      key: sizeKey,
      duration: AppMotion.standard,
      curve: AppMotion.curve,
      alignment: Alignment.topCenter,
      child: child,
    );
  }
}
