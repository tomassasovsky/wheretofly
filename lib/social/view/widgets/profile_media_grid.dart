import 'dart:async';

import 'package:social_repository/social_repository.dart';
import 'package:where_to_fly/app/router/app_routes.dart';
import 'package:where_to_fly/l10n/gen/app_localizations.dart';
import 'package:where_to_fly/social/view/widgets/media_colors.dart';
import 'package:where_to_fly/ui/ui.dart';

/// Photos and videos of a pilot, three per row.
class ProfileMediaGrid extends StatelessWidget {
  const ProfileMediaGrid({required this.posts, super.key});

  final List<SocialPost> posts;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final mediaPosts = posts.where((post) => post.hasMedia).toList();
    if (mediaPosts.isEmpty) return const SizedBox.shrink();

    return ClipRSuperellipse(
      borderRadius: AppRadius.all(AppRadius.lg),
      child: GridView.count(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.zero,
        crossAxisCount: 3,
        mainAxisSpacing: 2,
        crossAxisSpacing: 2,
        children: [
          for (final post in mediaPosts)
            AppPressable(
              effect: AppPressEffect.dim,
              radius: 0,
              semanticLabel:
                  post.caption.isEmpty ? l10n.socialPostTitle : post.caption,
              onPressed: () => unawaited(
                PostRoute(postId: post.id).push<void>(context),
              ),
              child: _Thumbnail(media: post.primaryMedia!),
            ),
        ],
      ),
    );
  }
}

class _Thumbnail extends StatelessWidget {
  const _Thumbnail({required this.media});

  final PostMedia media;

  @override
  Widget build(BuildContext context) {
    const placeholder = Center(
      child: Icon(
        CupertinoIcons.photo,
        size: 22,
        color: MediaColors.secondary,
      ),
    );
    return ColoredBox(
      color: MediaColors.background,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // A video has no still picture to show.
          if (!media.isVideo)
            Image.network(
              media.url,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => placeholder,
            )
          else
            const Center(
              child: Icon(
                CupertinoIcons.play_fill,
                size: 24,
                color: MediaColors.foreground,
              ),
            ),
        ],
      ),
    );
  }
}
