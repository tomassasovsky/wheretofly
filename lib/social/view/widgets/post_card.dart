import 'package:social_repository/social_repository.dart';
import 'package:where_to_fly/social/verdict_snapshot.dart';
import 'package:where_to_fly/social/view/widgets/post_author.dart';
import 'package:where_to_fly/social/view/widgets/verdict_pill.dart';
import 'package:where_to_fly/ui/ui.dart';

/// Shared answer, author and caption of a post.
class PostCard extends StatelessWidget {
  const PostCard({required this.post, this.captionLines, super.key});

  final SocialPost post;

  /// Cuts the caption after this many lines. Shows all of it when null.
  final int? captionLines;

  @override
  Widget build(BuildContext context) {
    final verdict = VerdictSnapshot.token(post.verdictSnapshot);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (verdict != null) ...[
          VerdictPill(token: verdict),
          const SizedBox(height: AppSpacing.xxs),
        ],
        PostAuthor(author: post.author),
        if (post.caption.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.xxs),
          Text(
            post.caption,
            maxLines: captionLines,
            overflow: captionLines == null ? null : TextOverflow.ellipsis,
            style: context.text.callout,
          ),
        ],
      ],
    );
  }
}
