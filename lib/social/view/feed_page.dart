import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:social_repository/social_repository.dart';
import 'package:where_to_fly/app/view/app_shell.dart';
import 'package:where_to_fly/auth/auth_cubit.dart';
import 'package:where_to_fly/auth/auth_navigation.dart';
import 'package:where_to_fly/l10n/gen/app_localizations.dart';
import 'package:where_to_fly/social/cubit/feed_cubit.dart';
import 'package:where_to_fly/social/view/widgets/media_colors.dart';
import 'package:where_to_fly/social/view/widgets/reel_feed_item.dart';
import 'package:where_to_fly/social/view/widgets/reel_video_background.dart';
import 'package:where_to_fly/ui/ui.dart';

/// Vertical reels feed from followed pilots (photos + videos only).
class FeedPage extends StatelessWidget {
  const FeedPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          FeedCubit(socialRepository: context.read<SocialRepository>())..load(),
      child: BlocListener<AuthCubit, AuthState>(
        listenWhen: (previous, current) =>
            !previous.isAuthenticated && current.isAuthenticated,
        listener: (context, _) => context.read<FeedCubit>().load(),
        child: const _FeedView(),
      ),
    );
  }
}

class _FeedView extends StatefulWidget {
  const _FeedView();

  @override
  State<_FeedView> createState() => _FeedViewState();
}

class _FeedViewState extends State<_FeedView> {
  late final PageController _pageController;
  var _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FeedCubit, FeedState>(
      builder: (context, state) {
        final showsMedia =
            state.status == FeedStatus.loaded && state.posts.isNotEmpty;
        return AnnotatedRegion(
          value: showsMedia || context.palette.isDark
              ? SystemUiOverlayStyle.light
              : SystemUiOverlayStyle.dark,
          child: CupertinoPageScaffold(
            backgroundColor: showsMedia
                ? MediaColors.background
                : context.palette.background,
            child: Stack(
              fit: StackFit.expand,
              children: [
                _content(context, state),
                SafeArea(
                  bottom: false,
                  minimum: const EdgeInsets.all(AppSpacing.sm),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const _FeedActions(),
                      if (state.isStale) ...[
                        const SizedBox(height: AppSpacing.xs),
                        const _OfflineBanner(),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _content(BuildContext context, FeedState state) {
    final l10n = AppLocalizations.of(context);
    final signedIn = context.select<AuthCubit, bool>(
      (cubit) => cubit.state.isAuthenticated,
    );
    switch (state.status) {
      case FeedStatus.initial:
      case FeedStatus.loading:
        return const AppLoadingView();
      case FeedStatus.error:
        return AppStateView(
          icon: CupertinoIcons.wifi_slash,
          title: l10n.socialFeedLoadFailed,
          actionLabel: signedIn ? l10n.retry : l10n.authLogIn,
          onAction: signedIn
              ? () => unawaited(context.read<FeedCubit>().load())
              : () => openLogin(context),
        );
      case FeedStatus.loaded when state.posts.isEmpty:
        return AppStateView(
          icon: CupertinoIcons.play_rectangle,
          title: l10n.socialFeedEmptyTitle,
          message: l10n.socialFeedEmpty,
          actionLabel: signedIn ? l10n.findPilots : l10n.authLogIn,
          onAction: signedIn
              ? () => AppShellTab.goTo(context, AppShellTab.explore)
              : () => openLogin(context),
        );
      case FeedStatus.loaded:
        final current = _currentIndex.clamp(0, state.posts.length - 1);
        final activeMedia = state.posts[current].primaryMedia;
        return Stack(
          fit: StackFit.expand,
          children: [
            ReelVideoBackground(
              videoUrl:
                  (activeMedia?.isVideo ?? false) ? activeMedia!.url : null,
              isActive: true,
            ),
            PageView.builder(
              controller: _pageController,
              scrollDirection: Axis.vertical,
              itemCount: state.posts.length,
              onPageChanged: (index) => setState(() => _currentIndex = index),
              itemBuilder: (context, index) => ReelFeedItem(
                post: state.posts[index],
                isActive: index == current,
              ),
            ),
          ],
        );
    }
  }
}

class _FeedActions extends StatelessWidget {
  const _FeedActions();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (icon, label, tab) in [
          (CupertinoIcons.plus, l10n.socialCreatePostTitle, AppShellTab.map),
          (CupertinoIcons.search, l10n.findPilots, AppShellTab.explore),
        ]) ...[
          const SizedBox(width: AppSpacing.xs),
          AppPanel(
            radius: AppSize.mapControl / 2,
            child: AppIconButton(
              icon: icon,
              label: label,
              size: AppSize.mapControl,
              onPressed: () => AppShellTab.goTo(context, tab),
            ),
          ),
        ],
      ],
    );
  }
}

/// Shown while the feed has saved posts because the refresh failed.
class _OfflineBanner extends StatelessWidget {
  const _OfflineBanner();

  @override
  Widget build(BuildContext context) {
    return AppPanel(
      radius: AppRadius.md,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(CupertinoIcons.wifi_slash, size: 16),
            const SizedBox(width: AppSpacing.xs),
            Flexible(
              child: Text(
                AppLocalizations.of(context).socialFeedOffline,
                style: context.text.footnote,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
