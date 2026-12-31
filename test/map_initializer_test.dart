import 'package:argentina_bounds/argentina_bounds.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:settings_repository/settings_repository.dart';
import 'package:where_to_fly/map/map_config.dart';
import 'package:where_to_fly/map/map_initializer.dart';

void main() {
  test('argentina center and geographic bounds', () {
    expect(MapInitializer.argentinaCenter.latitude, -38.4161);
    expect(MapInitializer.argentinaCenter.longitude, -63.6167);
    final extent = ArgentinaBounds.geographicExtent;
    final bounds = MapInitializer.argentinaBounds;
    expect(bounds.south, closeTo(extent.minLat, 0.01));
    expect(bounds.north, closeTo(extent.maxLat, 0.01));
    expect(bounds.west, closeTo(extent.minLon, 0.01));
    expect(bounds.east, closeTo(extent.maxLon, 0.01));
  });

  testWidgets('mapBrightnessFor uses the chosen appearance', (tester) async {
    late BuildContext context;

    await tester.pumpWidget(
      Builder(
        builder: (ctx) {
          context = ctx;
          return const SizedBox();
        },
      ),
    );

    expect(
      MapInitializer.mapBrightnessFor(context, AppThemeMode.dark),
      Brightness.dark,
    );
  });

  test('tileUrlTemplateFor picks the IGN style for each brightness', () {
    expect(
      MapConfig.tileUrlTemplateFor(Brightness.light),
      contains('mapabase_gris'),
    );
    expect(
      MapConfig.tileUrlTemplateFor(Brightness.dark),
      contains('argenmap_oscuro'),
    );
  });
}
