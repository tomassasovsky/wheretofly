import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:weather_repository/weather_repository.dart';
import 'package:where_to_fly/l10n/gen/app_localizations.dart';
import 'package:where_to_fly/map/cubit/map_weather_cubit.dart';
import 'package:where_to_fly/map/view/widgets/weather_row.dart';

import 'helpers/auth_router_test_helper.dart';
import 'helpers/pump_app.dart';
import 'helpers/test_zones.dart';

void main() {
  group(WeatherRow, () {
    Future<AppLocalizations> pumpWeather(
      WidgetTester tester, {
      required String reason,
      double? wind,
      bool? alertsChecked,
    }) async {
      final repository = MockWeatherRepository();
      when(() => repository.getWeather(testPoint)).thenAnswer(
        (_) async => WeatherSnapshot.fromJson({
          'fetchedAt': '2026-12-31T00:00:00Z',
          'current': {'wind_speed': wind, 'wind_gust': wind},
          'advisory': {
            'level': 'good',
            'reasons': [reason],
          },
          'alertsChecked': alertsChecked,
        }),
      );
      final cubit = MapWeatherCubit(weatherRepository: repository);
      addTearDown(cubit.close);
      await tester.pumpApp(
        BlocProvider.value(
          value: cubit,
          child: const WeatherRow(point: testPoint),
        ),
      );
      await cubit.fetchFor(testPoint);
      await tester.pump(const Duration(seconds: 1));
      await tester.pump();
      return AppLocalizations.of(tester.element(find.byType(WeatherRow)));
    }

    testWidgets('calls the conditions favorable when alerts were read', (
      tester,
    ) async {
      final l10n = await pumpWeather(
        tester,
        reason: 'favorable',
        wind: 2,
        alertsChecked: true,
      );

      expect(find.text(l10n.weatherReasonFavorable), findsOneWidget);
    });

    testWidgets('says when the storm alerts were not read', (tester) async {
      final l10n = await pumpWeather(tester, reason: 'favorable', wind: 2);

      expect(find.text(l10n.weatherReasonAlertsNotChecked), findsOneWidget);
      expect(find.text(l10n.weatherReasonFavorable), findsNothing);
    });

    testWidgets('says when there is no wind data', (tester) async {
      final l10n = await pumpWeather(tester, reason: 'windUnknown');

      expect(find.text(l10n.weatherReasonWindUnknown), findsOneWidget);
    });
  });
}
