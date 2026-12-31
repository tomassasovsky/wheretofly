import 'dart:async';

import 'package:where_to_fly/l10n/gen/app_localizations.dart';
import 'package:where_to_fly/ui/ui.dart';
import 'package:where_to_fly/zone_sync/zone_freshness_text.dart';

/// Official and project URLs referenced on [FlightDataSourcesPage].
abstract final class FlightDataSourceUrls {
  static const aip = 'https://ais.anac.gob.ar/aip';
  static const madhel = 'https://datos.anac.gob.ar/madhel/';
  static const ign = 'https://www.ign.gob.ar/';
  static const openAip = 'https://www.openaip.net/';
  static const anacDrones =
      'https://www.argentina.gob.ar/anac/nuevo-marco-normativo-para-la-operacion-de-drones';
  static const openMeteo = 'https://open-meteo.com/';
  static const smn = 'https://www.smn.gob.ar/';
  static const osm = 'https://www.openstreetmap.org/copyright';
}

/// Where the zones, the rules and the weather come from, and how old they are.
class FlightDataSourcesPage extends StatelessWidget {
  const FlightDataSourcesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final zones = currentZones(context);
    final uncertain = zones.zonesAreOutdated || zones.zonesDate == null;
    return AppPage(
      title: l10n.flightDataSourcesTitle,
      children: [
        AppNotice(
          tone: uncertain ? AppTone.uncertain : AppTone.neutral,
          message: zoneFreshnessText(l10n, zones),
        ),
        _Section(
          title: l10n.flightDataSourcesHowWeDecideTitle,
          body: l10n.flightDataSourcesHowWeDecideBody,
        ),
        AppGroup(
          title: l10n.flightDataSourcesPermissionsTitle,
          children: [
            _SourceRow(
              title: 'ANAC',
              body: l10n.flightDataSourcesPermissionsBody,
              url: FlightDataSourceUrls.anacDrones,
            ),
          ],
        ),
        AppGroup(
          title: l10n.flightDataSourcesZonesTitle,
          footer: l10n.flightDataSourcesZoneFeedBody,
          children: [
            _SourceRow(
              title: l10n.flightDataSourcesZoneAipTitle,
              body: l10n.flightDataSourcesZoneAipBody,
              url: FlightDataSourceUrls.aip,
            ),
            _SourceRow(
              title: l10n.flightDataSourcesZoneMadhelTitle,
              body: l10n.flightDataSourcesZoneMadhelBody,
              url: FlightDataSourceUrls.madhel,
            ),
            _SourceRow(
              title: l10n.flightDataSourcesZoneOpenAipTitle,
              body: l10n.flightDataSourcesZoneOpenAipBody,
              url: FlightDataSourceUrls.openAip,
            ),
            _SourceRow(
              title: l10n.flightDataSourcesZoneParksTitle,
              body: l10n.flightDataSourcesZoneParksBody,
              url: FlightDataSourceUrls.ign,
            ),
            _SourceRow(
              title: l10n.flightDataSourcesZoneCuratedTitle,
              body: l10n.flightDataSourcesZoneCuratedBody,
            ),
          ],
        ),
        AppGroup(
          title: l10n.flightDataSourcesOtherTitle,
          children: [
            _SourceRow(
              title: l10n.flightDataSourcesWeatherOpenMeteoTitle,
              body: l10n.flightDataSourcesWeatherOpenMeteoBody,
              url: FlightDataSourceUrls.openMeteo,
            ),
            _SourceRow(
              title: l10n.flightDataSourcesWeatherSmnTitle,
              body: l10n.flightDataSourcesWeatherSmnBody,
              url: FlightDataSourceUrls.smn,
            ),
            _SourceRow(
              title: l10n.flightDataSourcesOsmTitle,
              body: l10n.flightDataSourcesOsmBody,
              url: FlightDataSourceUrls.osm,
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: Text(
            l10n.flightDataSourcesDisclaimer,
            style: context.text.footnote,
          ),
        ),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSectionTitle(title),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: Text(body, style: context.text.callout),
        ),
      ],
    );
  }
}

class _SourceRow extends StatelessWidget {
  const _SourceRow({required this.title, required this.body, this.url});

  final String title;
  final String body;
  final String? url;

  @override
  Widget build(BuildContext context) {
    final url = this.url;
    return AppRow(
      title: title,
      subtitle: body,
      isLink: url != null,
      onPressed: url == null ? null : () => unawaited(openLink(context, url)),
    );
  }
}
