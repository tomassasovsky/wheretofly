import 'package:flutter/widgets.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:where_to_fly/l10n/gen/app_localizations.dart';
import 'package:where_to_fly/theme/app_palette.dart';
import 'package:where_to_fly/ui/app_toast.dart';

/// Opens [url] in the browser, and says so when that is not possible.
Future<void> openLink(BuildContext context, String url) async {
  final opened = await launchUrl(
    Uri.parse(url),
    mode: LaunchMode.externalApplication,
  );
  if (opened || !context.mounted) return;
  context.showToast(
    AppLocalizations.of(context).couldNotOpen(url),
    tone: AppTone.critical,
  );
}
