import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:social_repository/social_repository.dart';
import 'package:where_to_fly/l10n/gen/app_localizations.dart';
import 'package:where_to_fly/social/cubit/post_detail_cubit.dart';
import 'package:where_to_fly/social/view/widgets/post_card.dart';
import 'package:where_to_fly/social/view/widgets/post_media_view.dart';
import 'package:where_to_fly/ui/ui.dart';

/// Single post with comments.
class PostDetailPage extends StatefulWidget {
  const PostDetailPage({required this.postId, super.key});

  final String postId;

  @override
  State<PostDetailPage> createState() => _PostDetailPageState();
}

class _PostDetailPageState extends State<PostDetailPage> {
  final _commentController = TextEditingController();

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocProvider(
      create: (context) => PostDetailCubit(
        socialRepository: context.read<SocialRepository>(),
        postId: widget.postId,
      )..load(),
      child: CupertinoPageScaffold(
        backgroundColor: context.palette.background,
        navigationBar: AppNavigationBar(title: l10n.socialPostTitle),
        child: BlocConsumer<PostDetailCubit, PostDetailState>(
          listenWhen: (previous, current) =>
              previous.status == PostDetailStatus.submittingComment &&
              current.status == PostDetailStatus.loaded,
          listener: (context, state) {
            if (state.errorMessage == null) _commentController.clear();
          },
          builder: (context, state) {
            final post = state.post;
            if (state.status == PostDetailStatus.loading ||
                state.status == PostDetailStatus.initial) {
              return const AppLoadingView();
            }
            if (state.status == PostDetailStatus.error || post == null) {
              return AppStateView(
                icon: CupertinoIcons.exclamationmark_circle,
                title: l10n.socialPostLoadFailed,
                actionLabel: l10n.retry,
                onAction: () =>
                    unawaited(context.read<PostDetailCubit>().load()),
              );
            }
            return Column(
              children: [
                Expanded(
                  child: _PostContent(
                    post: post,
                    comments: state.comments,
                    commentFailed: state.errorMessage != null,
                  ),
                ),
                AppComposer(
                  controller: _commentController,
                  placeholder: l10n.socialCommentHint,
                  sendLabel: l10n.send,
                  sending: state.status == PostDetailStatus.submittingComment,
                  onSend: () => unawaited(
                    context
                        .read<PostDetailCubit>()
                        .addComment(_commentController.text),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _PostContent extends StatelessWidget {
  const _PostContent({
    required this.post,
    required this.comments,
    required this.commentFailed,
  });

  final SocialPost post;
  final List<SocialComment> comments;
  final bool commentFailed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = context.text;
    final media = post.primaryMedia;
    return LayoutBuilder(
      builder: (context, constraints) {
        final side = ((constraints.maxWidth - AppSize.readableWidth) / 2)
            .clamp(AppSpacing.md, double.infinity);
        return ListView(
          padding: EdgeInsets.fromLTRB(
            side,
            MediaQuery.paddingOf(context).top + AppSpacing.md,
            side,
            AppSpacing.xl,
          ),
          children: [
            if (media != null) ...[
              ClipRSuperellipse(
                borderRadius: AppRadius.all(AppRadius.lg),
                child: AspectRatio(
                  aspectRatio: 4 / 5,
                  child: PostMediaView(media: media, isActive: true),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
            ],
            PostCard(post: post),
            const SizedBox(height: AppSpacing.xl),
            AppGroup(
              title: l10n.commentsCount(comments.length),
              children: [
                if (comments.isEmpty)
                  AppRow(
                    title: l10n.socialCommentsEmpty,
                    titleColor: context.palette.secondary,
                  ),
                for (final comment in comments)
                  MergeSemantics(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.sm),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AppAvatar(name: comment.author.displayName, size: 32),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  comment.author.displayName,
                                  style: text.footnoteStrong,
                                ),
                                Text(comment.body, style: text.callout),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
            if (commentFailed) ...[
              const SizedBox(height: AppSpacing.sm),
              AppNotice(
                tone: AppTone.critical,
                message: l10n.socialCommentFailed,
              ),
            ],
          ],
        );
      },
    );
  }
}
