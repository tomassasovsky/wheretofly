import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:where_to_fly/l10n/gen/app_localizations.dart';
import 'package:where_to_fly/legal/register_app_licenses.dart';
import 'package:where_to_fly/ui/ui.dart';

/// Credits of the map, weather and zone data, then the licences of every
/// package in the app.
class AttributionsPage extends StatefulWidget {
  const AttributionsPage({super.key});

  @override
  State<AttributionsPage> createState() => _AttributionsPageState();
}

class _AttributionsPageState extends State<AttributionsPage> {
  late final Future<Map<String, List<LicenseEntry>>> _licenses = _load();

  static Future<Map<String, List<LicenseEntry>>> _load() async {
    final byPackage = <String, List<LicenseEntry>>{};
    await for (final entry in LicenseRegistry.licenses) {
      for (final package in entry.packages) {
        byPackage.putIfAbsent(package, () => []).add(entry);
      }
    }
    return byPackage;
  }

  /// Package names stay as they are.
  static String _title(AppLocalizations l10n, String name) => switch (name) {
        'Map data' => l10n.licenseMapData,
        'Flight restriction zones' => l10n.licenseZones,
        'Place search' => l10n.licensePlaceSearch,
        'Weather overlay' => l10n.licenseWeatherOverlay,
        'Weather alerts' => l10n.licenseWeatherAlerts,
        _ => name,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return FutureBuilder(
      future: _licenses,
      builder: (context, snapshot) {
        final licenses = snapshot.data;
        if (licenses == null) {
          return AppPage(
            title: l10n.attributions,
            children: const [
              SizedBox(height: AppSpacing.xxl),
              AppLoadingView(),
            ],
          );
        }
        final data = appLicenseNames.where(licenses.containsKey).toList();
        final packages = licenses.keys
            .where((name) => !appLicenseNames.contains(name))
            .toList()
          ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
        return AppPage(
          title: l10n.attributions,
          children: [
            for (final names in [data, packages])
              if (names.isNotEmpty)
                AppGroup(
                  children: [
                    for (final name in names)
                      AppRow(
                        title: _title(l10n, name),
                        showChevron: true,
                        onPressed: () => unawaited(
                          Navigator.of(context).push(
                            CupertinoPageRoute<void>(
                              builder: (_) => _LicensePage(
                                title: _title(l10n, name),
                                entries: licenses[name]!,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
          ],
        );
      },
    );
  }
}

class _LicensePage extends StatelessWidget {
  const _LicensePage({required this.title, required this.entries});

  final String title;
  final List<LicenseEntry> entries;

  @override
  Widget build(BuildContext context) {
    final text = context.text;
    return AppPage(
      title: title,
      children: [
        for (final entry in entries)
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final paragraph in entry.paragraphs)
                Padding(
                  padding: EdgeInsetsDirectional.only(
                    start: paragraph.indent > 0
                        ? AppSpacing.md * paragraph.indent
                        : AppSpacing.xxs,
                    bottom: AppSpacing.xs,
                  ),
                  child: Text(
                    paragraph.text,
                    textAlign:
                        paragraph.indent == LicenseParagraph.centeredIndent
                            ? TextAlign.center
                            : null,
                    style: text.footnote.copyWith(color: context.palette.ink),
                  ),
                ),
            ],
          ),
      ],
    );
  }
}
