import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:where_to_fly/app/app_mode.dart';
import 'package:where_to_fly/app/view/shell_provider_scope.dart';
import 'package:where_to_fly/auth/auth_cubit.dart';
import 'package:where_to_fly/l10n/gen/app_localizations.dart';
import 'package:where_to_fly/ui/ui.dart';

/// Tab bar for the main screens. Hidden in map-only mode and when signed out.
class AppShell extends StatefulWidget {
  const AppShell({
    required this.navigationShell,
    super.key,
  });

  final StatefulNavigationShell navigationShell;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _ensureMapBranch();
  }

  void _ensureMapBranch() {
    if (!AppMode.isMapOnly && context.read<AuthCubit>().state.isAuthenticated) {
      return;
    }
    if (widget.navigationShell.currentIndex == AppShellTab.map) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      widget.navigationShell.goBranch(
        AppShellTab.map,
        initialLocation: true,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthCubit, AuthState>(
      listenWhen: (previous, current) =>
          previous.isAuthenticated != current.isAuthenticated,
      listener: (context, state) => _ensureMapBranch(),
      builder: (context, authState) {
        final showTabBar = !AppMode.isMapOnly && authState.isAuthenticated;
        final shell = widget.navigationShell;
        return ColoredBox(
          color: context.palette.background,
          child: Column(
            children: [
              Expanded(
                child: MediaQuery.removePadding(
                  context: context,
                  removeBottom: showTabBar,
                  child: ShellProviderScope(child: shell),
                ),
              ),
              if (showTabBar)
                _TabBar(
                  current: shell.currentIndex,
                  onSelected: (index) => shell.goBranch(
                    index,
                    initialLocation: index == shell.currentIndex,
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _TabBar extends StatelessWidget {
  const _TabBar({required this.current, required this.onSelected});

  final int current;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = context.palette;
    // Finding pilots opens from the feed and has no tab of its own.
    final selected =
        current == AppShellTab.explore ? AppShellTab.feed : current;
    final tabs = [
      (
        AppShellTab.map,
        CupertinoIcons.map,
        CupertinoIcons.map_fill,
        l10n.navMap,
      ),
      (
        AppShellTab.feed,
        CupertinoIcons.play_rectangle,
        CupertinoIcons.play_rectangle_fill,
        l10n.navFeed,
      ),
      (
        AppShellTab.messages,
        CupertinoIcons.chat_bubble,
        CupertinoIcons.chat_bubble_fill,
        l10n.navMessages,
      ),
      (
        AppShellTab.profile,
        CupertinoIcons.person,
        CupertinoIcons.person_fill,
        l10n.navProfile,
      ),
    ];
    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.surface,
        border: Border(top: BorderSide(color: palette.separator, width: 0.5)),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            for (final (index, icon, selectedIcon, label) in tabs)
              Expanded(
                child: _Tab(
                  icon: index == selected ? selectedIcon : icon,
                  label: label,
                  selected: index == selected,
                  onPressed: () => onSelected(index),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final color = selected ? palette.ink : palette.secondary;
    return AppPressable(
      onPressed: onPressed,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 7),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 24, color: color),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              // Four labels have to fit side by side.
              textScaler:
                  MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.35),
              style: context.text.caption.copyWith(
                fontSize: 11,
                height: 14 / 11,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Branch index helpers for programmatic tab switches.
abstract final class AppShellTab {
  static const feed = 0;
  static const explore = 1;
  static const map = 2;
  static const messages = 3;
  static const profile = 4;

  static void goTo(BuildContext context, int index) {
    final shell = StatefulNavigationShell.maybeOf(context);
    shell?.goBranch(index);
  }
}
