import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:where_to_fly/map/cubit/map_cubit.dart';
import 'package:where_to_fly/zone_sync/zone_sync_service.dart';

/// Pulls the latest zones from the backend and updates [MapCubit].
Future<void> syncMapZonesFromBackend(BuildContext context) async {
  final cubit = context.read<MapCubit>()..setSyncing(syncing: true);
  try {
    final repository = await context.read<ZoneSyncService>().syncZones();
    if (!cubit.isClosed) cubit.updateZones(repository);
  } catch (_) {
    // The zones on the map stay.
  } finally {
    if (!cubit.isClosed) cubit.setSyncing(syncing: false);
  }
}
