import 'package:flutter_test/flutter_test.dart';
import 'package:where_to_fly/l10n/gen/app_localizations_en.dart';
import 'package:where_to_fly/l10n/gen/app_localizations_es.dart';
import 'package:where_to_fly/map/zone_name_display.dart';

import 'helpers/test_zones.dart';

void main() {
  final es = AppLocalizationsEs();

  group(ZoneNameDisplay, () {
    test('shortens a name of the aerodrome list', () {
      final zone = testZone(
        'madhel_1',
        name: 'OPEN DOOR / LA SUPERBA - (HLS) - DRCE - PRIVADO NO CONTROLADO',
        details: 'Aeródromo',
      );

      expect(ZoneNameDisplay.label(es, zone), 'La Superba (Open Door)');
      expect(ZoneNameDisplay.isShortened(es, zone), isTrue);
    });

    test('says that a zone surrounds a heliport', () {
      final zone = testZone(
        'madhel_2',
        name: 'PILAR / HOSPITAL AUSTRAL - (HPA) - DRCE',
        details: 'Helipuerto privado',
      );

      expect(
        ZoneNameDisplay.label(es, zone),
        es.zoneNameHeliport('Hospital Austral (Pilar)'),
      );
    });

    test('spells out the abbreviations of the AIP', () {
      final zone = testZone('ctr', name: 'CTR Posadas');

      expect(ZoneNameDisplay.label(es, zone), es.zoneNameCtr('Posadas'));
      expect(
        ZoneNameDisplay.label(AppLocalizationsEn(), zone),
        'Posadas control zone',
      );
    });

    test('keeps other names', () {
      final zone = testZone('park', name: 'Parque Nacional Iguazú');

      expect(ZoneNameDisplay.label(es, zone), 'Parque Nacional Iguazú');
      expect(ZoneNameDisplay.isShortened(es, zone), isFalse);
    });

    test('says so when there is no name', () {
      expect(
        ZoneNameDisplay.label(es, testZone('x', name: ' ')),
        es.zoneNameUnnamed,
      );
    });
  });
}
