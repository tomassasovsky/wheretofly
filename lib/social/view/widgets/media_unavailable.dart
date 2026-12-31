import 'package:where_to_fly/l10n/gen/app_localizations.dart';
import 'package:where_to_fly/social/view/widgets/media_colors.dart';
import 'package:where_to_fly/ui/ui.dart';

/// Shown in place of a photo or video that did not load.
class MediaUnavailable extends StatelessWidget {
  const MediaUnavailable({required this.isVideo, this.onRetry, super.key});

  final bool isVideo;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ColoredBox(
      color: MediaColors.background,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isVideo ? CupertinoIcons.videocam : CupertinoIcons.photo,
              color: MediaColors.secondary,
              size: 36,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              isVideo ? l10n.videoUnavailable : l10n.photoUnavailable,
              style: context.text.callout.copyWith(
                color: MediaColors.secondary,
              ),
            ),
            if (onRetry != null)
              AppIconButton(
                icon: CupertinoIcons.arrow_clockwise,
                label: isVideo ? l10n.socialReelRetryVideo : l10n.retry,
                color: MediaColors.foreground,
                onPressed: onRetry,
              ),
          ],
        ),
      ),
    );
  }
}
