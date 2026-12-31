import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:social_repository/social_repository.dart';
import 'package:where_to_fly/l10n/gen/app_localizations.dart';
import 'package:where_to_fly/l10n/localized_labels.dart';
import 'package:where_to_fly/map/map_format.dart';
import 'package:where_to_fly/social/create_post_draft.dart';
import 'package:where_to_fly/social/cubit/create_post_cubit.dart';
import 'package:where_to_fly/social/view/widgets/verdict_pill.dart';
import 'package:where_to_fly/ui/ui.dart';

/// Shares an answer from the map, with an optional comment.
class CreatePostPage extends StatefulWidget {
  const CreatePostPage({required this.draft, super.key});

  final CreatePostDraft draft;

  @override
  State<CreatePostPage> createState() => _CreatePostPageState();
}

class _CreatePostPageState extends State<CreatePostPage> {
  final _captionController = TextEditingController();

  @override
  void dispose() {
    _captionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocProvider(
      create: (context) => CreatePostCubit(
        socialRepository: context.read<SocialRepository>(),
        draft: widget.draft,
      ),
      child: BlocConsumer<CreatePostCubit, CreatePostState>(
        listenWhen: (previous, current) =>
            previous.status != CreatePostStatus.success &&
            current.status == CreatePostStatus.success,
        listener: (context, state) {
          if (context.mounted) context.pop();
        },
        builder: (context, state) {
          return AppPage(
            title: l10n.socialCreatePostTitle,
            children: [
              _DraftPreview(draft: widget.draft),
              AppTextField(
                controller: _captionController,
                label: l10n.socialCaptionLabel,
                minLines: 3,
                maxLines: 6,
                textCapitalization: TextCapitalization.sentences,
              ),
              if (state.errorMessage != null)
                AppNotice(
                  tone: AppTone.critical,
                  message: l10n.socialCreatePostFailed,
                ),
              AppButton(
                label: l10n.socialPublish,
                loading: state.status == CreatePostStatus.submitting,
                onPressed: () => unawaited(
                  context
                      .read<CreatePostCubit>()
                      .submit(_captionController.text),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// What the post will say about the flight.
class _DraftPreview extends StatelessWidget {
  const _DraftPreview({required this.draft});

  final CreatePostDraft draft;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = context.text;
    final assessment = draft.assessment;
    return AppGroup(
      footer: l10n.socialCreatePostMediaHint,
      children: [
        Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              VerdictPill(token: assessment.status.name),
              const SizedBox(height: AppSpacing.xs),
              Text(
                l10n.coordinatesOf(draft.point),
                style: text.headline.tabular,
              ),
              Text(
                [
                  assessment.permission.l10nShort(l10n),
                  assessment.modality.l10nShort(l10n),
                  l10n.altitudeOf(assessment.altitudeRange),
                ].join(' · '),
                style: text.footnote.tabular,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
