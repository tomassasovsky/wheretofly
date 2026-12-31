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

  Future<FlightRulesRepository>? _inProgress;

  /// Reads the feed. A call during another one gets the same result.
  Future<FlightRulesRepository> syncZones() =>
      _inProgress ??= _sync().whenComplete(() {
        _inProgress = null;
      });

  Future<FlightRulesRepository> _sync() async =>
      _lastSynced = await FlightRulesRepository.load(feed: backendZonesClient);
}
