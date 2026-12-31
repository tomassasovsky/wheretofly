import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:where_to_fly/auth/auth_cubit.dart';
import 'package:where_to_fly/map/map_layout.dart';
import 'package:where_to_fly/map/view/widgets/config_bar.dart';
import 'package:where_to_fly/map/view/widgets/map_search_bar.dart';

import 'helpers/auth_router_test_helper.dart';
import 'helpers/map_test_helper.dart';
import 'helpers/pump_helpers.dart';

void main() {
  late MockAuthRepository authRepository;

  setUpAll(initMapTestDependencies);

  setUp(() {
    authRepository = MockAuthRepository();
    when(() => authRepository.currentSession()).thenAnswer((_) async => null);
  });

  void usePhoneSize(WidgetTester tester) {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  testWidgets('MapPage shows the search bar and the flight setup',
      (tester) async {
    final authCubit = AuthCubit(authRepository);
    addTearDown(authCubit.close);

    await tester.pumpWidget(
      buildMapPageTestWidget(
        authCubit: authCubit,
        authRepository: authRepository,
      ),
    );
    await pumpRouterFrames(tester);

    expect(find.byType(MapSearchBar), findsOneWidget);
    expect(find.byType(ConfigBar), findsOneWidget);
    // Map tiles may fail HTTP in widget tests; layout chrome is what we assert.
  });

  testWidgets('typing works right after tapping the search bar', (
    tester,
  ) async {
    usePhoneSize(tester);
    final authCubit = AuthCubit(authRepository);
    addTearDown(authCubit.close);
    await tester.pumpWidget(
      buildMapPageTestWidget(
        authCubit: authCubit,
        authRepository: authRepository,
      ),
    );
    await pumpRouterFrames(tester);

    await tester.tap(find.byKey(const ValueKey('map_search_field')));
    await tester.pump();
    await tester.pump();

    // Not `enterText`, which would open the keyboard itself.
    expect(tester.testTextInput.hasAnyClients, isTrue);
    tester.testTextInput.enterText('Pa');
    await tester.pump();
    expect(find.text('Pa'), findsOneWidget);
    expect(find.semantics.byLabel('Map key'), findsNothing);
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('limits the text over the map but not in the sheet', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2.4;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    usePhoneSize(tester);
    final authCubit = AuthCubit(authRepository);
    addTearDown(authCubit.close);
    await tester.pumpWidget(
      buildMapPageTestWidget(
        authCubit: authCubit,
        authRepository: authRepository,
      ),
    );
    await pumpRouterFrames(tester);

    double scaleAt(Finder finder) =>
        MediaQuery.textScalerOf(tester.element(finder)).scale(10) / 10;

    expect(
      scaleAt(find.byType(MapSearchBar)),
      MapLayout.maxOverlayTextScale,
    );
    expect(scaleAt(find.byType(ConfigBar)), 2.4);
  });
}
