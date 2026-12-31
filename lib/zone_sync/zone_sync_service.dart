import 'package:backend_zones_api_client/backend_zones_api_client.dart';
import 'package:flight_rules_repository/flight_rules_repository.dart';
import 'package:zones_api_client/zones_api_client.dart';

/// Reloads zone data from the backend feed.
class ZoneSyncService {
  ZoneSyncService({required this.backendZonesClient});

  final BackendZonesApiClient backendZonesClient;

  ZoneFeedMetadata get lastMetadata => backendZonesClient.lastMetadata;

  /// Zones from the last call to [syncZones]. Null when it was never called.
  FlightRulesRepository? get lastSynced => _lastSynced;
  FlightRulesRepository? _lastSynced;

  Future<FlightRulesRepository> syncZones() async =>
      _lastSynced = await FlightRulesRepository.load(feed: backendZonesClient);
}
