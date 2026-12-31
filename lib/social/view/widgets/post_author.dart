import 'dart:async';

import 'package:social_repository/social_repository.dart';
import 'package:where_to_fly/app/router/app_routes.dart';
import 'package:where_to_fly/ui/ui.dart';

/// Author of a post. Opens their profile.
class PostAuthor extends StatelessWidget {
  const PostAuthor({required this.author, super.key});

  final SocialAuthor author;

  @override
  Widget build(BuildContext context) {
    final text = context.text;
    return AppPressable(
      effect: AppPressEffect.dim,
      radius: AppRadius.sm,
      onPressed: () => unawaited(
        ProfileRoute(handle: author.handle).push<void>(context),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSize.minTapTarget),
        child: Row(
          children: [
            AppAvatar(name: author.displayName, size: 36),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (author.displayName.isNotEmpty)
                    Text(author.displayName, style: text.calloutStrong),
                  Text('@${author.handle}', style: text.footnote),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
