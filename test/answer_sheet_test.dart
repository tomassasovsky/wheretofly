import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flight_rules_repository/flight_rules_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:where_to_fly/l10n/gen/app_localizations.dart';
import 'package:where_to_fly/map/cubit/map_cubit.dart';
import 'package:where_to_fly/map/cubit/map_search_cubit.dart';
import 'package:where_to_fly/map/cubit/map_weather_cubit.dart';
import 'package:where_to_fly/map/height_advice.dart';
import 'package:where_to_fly/map/verdict_style.dart';
import 'package:where_to_fly/map/view/widgets/answer_sheet.dart';
import 'package:where_to_fly/map/view/widgets/map_sheet.dart';

import 'helpers/auth_router_test_helper.dart';
import 'helpers/pump_app.dart';
import 'helpers/test_zones.dart';

void main() {
  late MapCubit mapCubit;
  late MapSearchCubit searchCubit;
  late MapWeatherCubit weatherCubit;

  setUp(() {
    final weather = MockWeatherRepository();
    mapCubit = MapCubit(FlightRulesRepository.fromZoneData(const []));
    searchCubit = MapSearchCubit(
      geocodingRepository: MockGeocodingRepository(),
      locationRepository: MockLocationRepository(),
    );
    weatherCubit = MapWeatherCubit(weatherRepository: weather);
    addTearDown(mapCubit.close);
    addTearDown(searchCubit.close);
    addTearDown(weatherCubit.close);
  });

  Future<AppLocalizations> pumpSheet(
    WidgetTester tester,
    FlightAssessment assessment, {
    bool expanded = true,
    bool syncing = false,
    DateTime? zonesDate,
    HeightAdvice? heightAdvice,
    ValueChanged<FlyZone>? onShowZone,
    ValueChanged<bool>? onExpandedChanged,
    Size size = const Size(390, 3000),
    double textScale = 1,
    Locale? locale,
  }) async {
    tester.useScreen(size);
    final state = MapState(
      zones: assessment.zones,
      zonesDate: zonesDate,
      syncing: syncing,
      selectedPoint: testPoint,
    ).withAssessment(assessment, heightAdvice: heightAdvice);
    await tester.pumpApp(
      locale: locale,
      MultiBlocProvider(
        providers: [
          BlocProvider.value(value: mapCubit),
          BlocProvider.value(value: searchCubit),
          BlocProvider.value(value: weatherCubit),
        ],
        child: MediaQuery(
          data: MediaQueryData(
            size: size,
            textScaler: TextScaler.linear(textScale),
          ),
          child: Align(
            alignment: Alignment.bottomCenter,
            child: AnswerSheet(
              state: state,
              maxHeight: size.height - 72,
              floating: false,
              expanded: expanded,
              onExpandedChanged: onExpandedChanged ?? (_) {},
              onClose: () {},
              onShowZone: onShowZone ?? (_) {},
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    return AppLocalizations.of(tester.element(find.byType(AnswerSheet)));
  }

  final controlled = testZone(
    'ctr',
    name: 'CTR Morón',
    category: ZoneCategory.controlledAirspace,
  );

  for (final status in VerdictStatus.values) {
    testWidgets('states ${status.name} in words and with its own icon', (
      tester,
    ) async {
      final l10n = await pumpSheet(
        tester,
        testAssessment(
          status,
          zones: [if (status == VerdictStatus.blocked) testZone('zone')],
        ),
      );

      expect(find.text(status.headline(l10n)), findsOneWidget);
      expect(find.byIcon(status.icon), findsWidgets);
      for (final other in VerdictStatus.values) {
        if (other == status) continue;
        expect(find.text(other.headline(l10n)), findsNothing);
      }
    });
  }

  testWidgets('says which zone blocks the flight and who can authorise it', (
    tester,
  ) async {
    final l10n = await pumpSheet(
      tester,
      testAssessment(VerdictStatus.blocked, zones: [controlled]),
    );

    expect(
      find.text(l10n.reasonInsideZone('Morón control zone')),
      findsOneWidget,
    );
    expect(find.text(l10n.whoCanAuthorise), findsOneWidget);
    expect(find.textContaining(l10n.commercialNotEnough), findsOneWidget);
    expect(find.text(l10n.howToRequest), findsOneWidget);
    expect(find.text(l10n.controlledAirspaceCoordination), findsNothing);
  });

  testWidgets('does not say how to get a permit when the answer is unknown', (
    tester,
  ) async {
    final l10n = await pumpSheet(
      tester,
      testAssessment(
        VerdictStatus.uncertain,
        reasons: const [VerdictReason.zoneDataUnavailable],
      ),
    );

    expect(find.text(l10n.uncertainReasonsHeading), findsOneWidget);
    expect(find.text(l10n.reasonZoneDataUnavailable), findsWidgets);
    expect(find.text(l10n.reasonNoZones), findsNothing);
    expect(find.text(l10n.howToRequest), findsNothing);
  });

  testWidgets('shows how old the zones are without opening the details', (
    tester,
  ) async {
    final date = DateTime(2026, 6, 2);
    final l10n = await pumpSheet(
      tester,
      testAssessment(
        VerdictStatus.uncertain,
        reasons: const [VerdictReason.zoneDataOutdated],
      ),
      zonesDate: date,
      expanded: false,
    );

    expect(find.text(l10n.reasonDataOld(date)), findsOneWidget);
  });

  testWidgets('warns about heights above sea level without opening details', (
    tester,
  ) async {
    final assessment = testAssessment(
      VerdictStatus.allowed,
      reasons: const [VerdictReason.mslGroundElevationUnknown],
      skipped: [testZone('tma', fromMetersMsl: 914)],
    );
    final l10n = await pumpSheet(tester, assessment, expanded: false);
    expect(find.text(l10n.reasonUnknownHeight), findsOneWidget);

    await pumpSheet(tester, assessment);
    expect(find.text(l10n.mslGroundElevationDisclaimer), findsOneWidget);
  });

  for (final status in [VerdictStatus.allowed, VerdictStatus.conditional]) {
    testWidgets(
        'warns about unread NOTAMs without opening details when the answer is '
        '${status.name}', (tester) async {
      final l10n = await pumpSheet(
        tester,
        testAssessment(
          status,
          reasons: const [VerdictReason.notamsNotChecked],
        ),
        expanded: false,
      );

      expect(find.text(l10n.reasonNotamsNotChecked), findsOneWidget);
    });
  }

  testWidgets('says that NOTAMs are being read before warning about them', (
    tester,
  ) async {
    final l10n = await pumpSheet(
      tester,
      testAssessment(
        VerdictStatus.allowed,
        reasons: const [VerdictReason.notamsNotChecked],
      ),
      expanded: false,
      syncing: true,
    );

    expect(find.text(l10n.checkingNotams), findsOneWidget);
    expect(find.text(l10n.reasonNotamsNotChecked), findsNothing);
  });

  testWidgets('does not mention NOTAMs when they were read', (tester) async {
    final l10n = await pumpSheet(tester, testAssessment(VerdictStatus.allowed));

    expect(find.text(l10n.reasonNotamsNotChecked), findsNothing);
  });

  testWidgets('reminds of the general rules when the point is clear', (
    tester,
  ) async {
    final l10n = await pumpSheet(tester, testAssessment(VerdictStatus.allowed));

    expect(find.text(l10n.reasonNoZones), findsOneWidget);
    expect(find.text(l10n.generalRules), findsOneWidget);
  });

  testWidgets('asks to coordinate when the permit covers a control zone', (
    tester,
  ) async {
    final l10n = await pumpSheet(
      tester,
      testAssessment(
        VerdictStatus.conditional,
        permission: PermissionLevel.specialPermit,
        zones: [controlled],
      ),
    );

    expect(find.text(l10n.controlledAirspaceCoordination), findsOneWidget);
  });

  testWidgets('changes the flight to the height that works', (tester) async {
    final zone = testZone('above', fromMetersAgl: 60);
    final l10n = await pumpSheet(
      tester,
      testAssessment(VerdictStatus.blocked, zones: [zone]),
      heightAdvice: HeightAdvice(
        minMetersAgl: 0,
        maxMetersAgl: 59,
        status: VerdictStatus.allowed,
        zone: zone,
      ),
      expanded: false,
    );
    expect(find.text(l10n.verdictNotAllowed), findsOneWidget);

    await tester.tap(find.text(l10n.heightAdviceAction(0, 59)));
    expect(mapCubit.state.altitudeRange.maxMetersAgl, 59);
  });

  testWidgets('groups heliports and shows a zone on the map', (tester) async {
    FlyZone? shown;
    final l10n = await pumpSheet(
      tester,
      testAssessment(
        VerdictStatus.blocked,
        zones: [
          controlled.copyForTest(radiusMeters: 100),
          for (var i = 0; i < 9; i++)
            testZone(
              'madhel_$i',
              name: 'BUENOS AIRES / EDIFICIO $i - (H0$i) - DRCE',
              details: 'Helipuerto',
            ),
        ],
      ),
      onShowZone: (zone) => shown = zone,
    );

    expect(find.text(l10n.zonesHere(10)), findsOneWidget);
    expect(find.text(l10n.heliportsCount(9)), findsOneWidget);

    await tester.tap(find.text('Morón control zone').first);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text(l10n.showOnMap).first);
    expect(shown?.id, 'ctr');
  });

  testWidgets('starts at the top when its subject changes', (tester) async {
    tester.useScreen(const Size(390, 844));
    final key = GlobalKey();
    Future<void> pumpSubject(String subject) => tester.pumpApp(
          MapSheet(
            contentKey: key,
            subject: subject,
            maxHeight: 400,
            floating: false,
            header: const Text('header'),
            body: [Text(subject), const SizedBox(height: 900)],
          ),
        );

    await pumpSubject('first');
    await tester.drag(find.text('first'), const Offset(0, -300));
    await tester.pumpAndSettle();
    final before = tester.getTopLeft(find.text('first')).dy;

    await pumpSubject('second');
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.text('second')).dy, greaterThan(before));
  });

  testWidgets('fits a small phone with very large text', (tester) async {
    for (final locale in const [Locale('es'), Locale('en')]) {
      await pumpSheet(
        tester,
        testAssessment(VerdictStatus.blocked, zones: [controlled]),
        size: const Size(320, 568),
        textScale: 3,
        locale: locale,
      );
      expect(tester.takeException(), isNull);
    }
  });
}

extension on FlyZone {
  FlyZone copyForTest({required double radiusMeters}) => testZone(
        id,
        name: name,
        category: category,
        radiusMeters: radiusMeters,
      );
}
