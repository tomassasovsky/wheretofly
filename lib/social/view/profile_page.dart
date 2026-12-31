import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:messaging_repository/messaging_repository.dart';
import 'package:social_repository/social_repository.dart';
import 'package:where_to_fly/app/router/app_routes.dart';
import 'package:where_to_fly/l10n/gen/app_localizations.dart';
import 'package:where_to_fly/social/cubit/profile_cubit.dart';
import 'package:where_to_fly/social/view/widgets/profile_media_grid.dart';
import 'package:where_to_fly/ui/ui.dart';
import 'package:where_to_fly/weather/weather_alerts_section.dart';

/// Public pilot profile and posts.
class ProfilePage extends StatelessWidget {
  const ProfilePage({
    required this.handle,
    this.isOwnProfile = false,
    super.key,
  });

  final String handle;
  final bool isOwnProfile;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ProfileCubit(
        socialRepository: context.read<SocialRepository>(),
        handle: handle,
      )..load(),
      child: _ProfileView(handle: handle, isOwnProfile: isOwnProfile),
    );
  }
}

class _ProfileView extends StatelessWidget {
  const _ProfileView({
    required this.handle,
    required this.isOwnProfile,
  });

  final String handle;
  final bool isOwnProfile;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<ProfileCubit, ProfileState>(
      builder: (context, state) {
        final profile = state.profile;
        final loaded = state.status == ProfileStatus.loaded && profile != null;
        return AppPage(
          title: loaded ? profile.displayName : '@$handle',
          showBack: !isOwnProfile,
          onRefresh: () => context.read<ProfileCubit>().load(),
          trailing: isOwnProfile
              ? AppIconButton(
                  icon: CupertinoIcons.gear,
                  label: l10n.settings,
                  onPressed: () => unawaited(
                    const SettingsRoute().push<void>(context),
                  ),
                )
              : null,
          children: [
            if (loaded)
              ..._loaded(context, state, profile)
            else if (state.status == ProfileStatus.error)
              AppStateView(
                icon: CupertinoIcons.person_crop_circle_badge_exclam,
                title: l10n.socialProfileLoadFailed,
                actionLabel: l10n.retry,
                onAction: () => unawaited(context.read<ProfileCubit>().load()),
              )
            else
              const Padding(
                padding: EdgeInsets.only(top: 80),
                child: AppLoadingView(),
              ),
          ],
        );
      },
    );
  }

  List<Widget> _loaded(
    BuildContext context,
    ProfileState state,
    SocialProfile profile,
  ) {
    final l10n = AppLocalizations.of(context);
    final text = context.text;
    return [
      Row(
        children: [
          AppAvatar(name: profile.displayName, size: 64),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('@${profile.handle}', style: text.headline),
                Text(
                  '${l10n.socialPosts}: ${state.posts.length}',
                  style: text.footnote,
                ),
              ],
            ),
          ),
        ],
      ),
      if (profile.bio.isNotEmpty) Text(profile.bio, style: text.body),
      if (state.errorMessage != null)
        AppNotice(tone: AppTone.critical, message: l10n.socialFollowFailed),
      if (!isOwnProfile)
        _ProfileActions(
          profile: profile,
          followPending: state.followPending,
          onFollow: () => unawaited(context.read<ProfileCubit>().follow()),
          followLabel: profile.requiresApprovalToFollow
              ? l10n.socialFollowRequest
              : l10n.socialFollow,
        ),
      if (state.posts.isEmpty)
        AppStateView(
          icon: CupertinoIcons.photo_on_rectangle,
          title: l10n.socialProfilePostsEmpty,
        )
      else
        ProfileMediaGrid(posts: state.posts),
      if (isOwnProfile) const WeatherAlertsSection(),
    ];
  }
}

class _ProfileActions extends StatefulWidget {
  const _ProfileActions({
    required this.profile,
    required this.followPending,
    required this.onFollow,
    required this.followLabel,
  });

  final SocialProfile profile;
  final bool followPending;
  final VoidCallback onFollow;
  final String followLabel;

  @override
  State<_ProfileActions> createState() => _ProfileActionsState();
}

class _ProfileActionsState extends State<_ProfileActions> {
  bool _messagePending = false;

  Future<void> _openChat() async {
    setState(() => _messagePending = true);
    try {
      final thread =
          await context.read<MessagingRepository>().createDirectThread(
                userId: widget.profile.id,
              );
      if (!mounted) return;
      await ThreadRoute(
        threadId: thread.id,
        $extra: widget.profile.displayName,
      ).push<void>(context);
    } catch (_) {
      if (!mounted) return;
      context.showToast(
        AppLocalizations.of(context).socialMessageOpenFailed,
        tone: AppTone.critical,
      );
    } finally {
      if (mounted) setState(() => _messagePending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: AppButton(
            label: widget.followLabel,
            loading: widget.followPending,
            onPressed: widget.onFollow,
          ),
        ),
        const SizedBox(width: AppSpacing.xs),
        Expanded(
          child: AppButton(
            label: AppLocalizations.of(context).socialMessage,
            style: AppButtonStyle.secondary,
            loading: _messagePending,
            onPressed: () => unawaited(_openChat()),
          ),
        ),
      ],
    );
  }
}
