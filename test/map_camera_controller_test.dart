import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:where_to_fly/map/map_camera_controller.dart';

void main() {
  group(MapCameraController, () {
    const size = Size(390, 844);
    const target = LatLng(-34.6, -58.6);
    late MapController map;
    late MapCameraController camera;

    setUp(() {
      map = MapController();
      addTearDown(map.dispose);
      camera = MapCameraController()
        ..setPadding(const EdgeInsets.only(top: 100, bottom: 400));
    });

    Future<void> pumpMap(WidgetTester tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        CupertinoApp(
          home: FlutterMap(
            mapController: map,
            options: const MapOptions(
              initialCenter: LatLng(-40, -64),
              initialZoom: 4,
            ),
            children: const [],
          ),
        ),
      );
      camera.registerNativeController(map, vsync: tester);
      addTearDown(camera.disposeNative);
    }

    Offset onScreen() {
      final point = map.camera.latLngToScreenPoint(target);
      return Offset(point.x, point.y);
    }

    testWidgets('keeps the target on screen while it zooms in', (tester) async {
      await pumpMap(tester);
      final start = onScreen();
      expect((Offset.zero & size).contains(start), isTrue);

      unawaited(camera.moveTo(target, zoom: 11.5));
      const end = Offset(195, 272);
      final path = Rect.fromPoints(start, end).inflate(1);
      await tester.pump();
      for (var i = 0; i < 30; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        expect(path.contains(onScreen()), isTrue, reason: '${onScreen()}');
      }

      expect((onScreen() - end).distance, lessThan(1));
      expect(map.camera.zoom, 11.5);
    });

    testWidgets('jumps to the target with reduced motion', (tester) async {
      await pumpMap(tester);
      camera.reduceMotion = true;

      await camera.moveTo(target, zoom: 11.5);

      expect((onScreen() - const Offset(195, 272)).distance, lessThan(1));
    });
  });
}
