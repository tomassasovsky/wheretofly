import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flight_rules_repository/flight_rules_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:where_to_fly/map/cubit/map_cubit.dart';
import 'package:where_to_fly/map/map_zone_sync.dart';
import 'package:where_to_fly/zone_sync/zone_sync_service.dart';

import 'helpers/auth_router_test_helper.dart';

void main() {
  group('syncMapZonesFromBackend', () {
    late MapCubit cubit;
    late MockZoneSyncService service;
    late Completer<FlightRulesRepository> answer;

    setUp(() {
      cubit = MapCubit(FlightRulesRepository.fromZoneData(const []));
      addTearDown(cubit.close);
      service = MockZoneSyncService();
    });

    Future<void> start(WidgetTester tester) async {
      // Created here so that it completes in the zone of the test.
      answer = Completer();
      when(service.syncZones).thenAnswer((_) => answer.future);
      await tester.pumpWidget(
        RepositoryProvider<ZoneSyncService>.value(
          value: service,
          child: BlocProvider.value(value: cubit, child: const SizedBox()),
        ),
      );
      unawaited(
        syncMapZonesFromBackend(tester.element(find.byType(SizedBox))),
      );
    }

    testWidgets('shows that it is reading until the zones arrive', (
      tester,
    ) async {
      await start(tester);
      expect(cubit.state.syncing, isTrue);

      final date = DateTime.utc(2027);
      answer.complete(
        FlightRulesRepository.fromZoneData(const [], zonesDate: date),
      );
      await tester.pump();

      expect(cubit.state.syncing, isFalse);
      expect(cubit.state.zonesDate, date);
    });

    testWidgets('stops and keeps the zones when it fails', (tester) async {
      final before = cubit.state.zonesDate;
      await start(tester);
      answer.completeError(Exception('no connection'));
      await tester.pump();

      expect(cubit.state.syncing, isFalse);
      expect(cubit.state.zonesDate, before);
    });
  });
}
