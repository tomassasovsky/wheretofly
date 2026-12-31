import 'dart:async';

import 'package:social_repository/social_repository.dart';
import 'package:where_to_fly/app/router/app_routes.dart';
import 'package:where_to_fly/l10n/gen/app_localizations.dart';
import 'package:where_to_fly/social/view/widgets/post_card.dart';
import 'package:where_to_fly/social/view/widgets/post_media_view.dart';
import 'package:where_to_fly/ui/ui.dart';

/// One post of the feed: full-screen media with a panel over it. The video is
/// drawn below, by the feed.
class ReelFeedItem extends StatelessWidget {
  const ReelFeedItem({
    required this.post,
    required this.isActive,
    super.key,
  });

  final SocialPost post;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final media = post.primaryMedia;
    if (media == null) return const SizedBox.shrink();

    return Stack(
      fit: StackFit.expand,
      children: [
        if (!media.isVideo) PostMediaView(media: media, isActive: isActive),
        SafeArea(
          top: false,
          minimum: const EdgeInsets.all(AppSpacing.sm),
          child: Align(
            alignment: Alignment.bottomCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: AppPanel(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    AppSpacing.sm,
                    AppSpacing.md,
                    AppSpacing.xxs,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      PostCard(post: post, captionLines: 3),
                      AppPressable(
                        effect: AppPressEffect.dim,
                        onPressed: () => unawaited(
                          PostRoute(postId: post.id).push<void>(context),
                        ),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            minHeight: AppSize.minTapTarget,
                          ),
                          child: Row(
                            children: [
                              const Icon(CupertinoIcons.chat_bubble, size: 18),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  l10n.socialComments,
                                  style: context.text.calloutStrong,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
