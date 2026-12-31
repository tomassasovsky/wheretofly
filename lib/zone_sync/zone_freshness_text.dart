import 'package:flight_rules_repository/flight_rules_repository.dart';
import 'package:flutter/widgets.dart';
import 'package:where_to_fly/app/app_provider_scope.dart';
import 'package:where_to_fly/l10n/gen/app_localizations.dart';
import 'package:where_to_fly/zone_sync/zone_sync_service.dart';

/// Zones in use: the last ones downloaded, or the ones loaded at start.
FlightRulesRepository currentZones(BuildContext context) =>
    readAppProvider<ZoneSyncService>(context).lastSynced ??
    readAppProvider<FlightRulesRepository>(context);

/// Says how old [zones] are and what that does to the answers.
String zoneFreshnessText(AppLocalizations l10n, FlightRulesRepository zones) {
  final days = FlightRulesRepository.maxZonesAge.inDays;
  final date = zones.zonesDate?.toLocal();
  if (date == null) return l10n.dataFreshnessUnknown;
  return zones.zonesAreOutdated
      ? l10n.dataFreshnessOld(date, days)
      : l10n.dataFreshness(date, days);
}
