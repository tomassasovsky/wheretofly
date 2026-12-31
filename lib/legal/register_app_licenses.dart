import 'package:flutter/foundation.dart';

/// Names of the entries added by [registerAppLicenses], in the order in which
/// the licences page lists them.
const appLicenseNames = [
  'Map data',
  'Flight restriction zones',
  'Place search',
  'Weather overlay',
  'Weather alerts',
];

/// Registers the credits of the data sources, next to the package licences.
void registerAppLicenses() {
  LicenseRegistry.addLicense(() async* {
    yield const LicenseEntryWithLineBreaks(
      <String>['Map data'],
      'Basemap: Argenmap © Instituto Geográfico Nacional (IGN), Argentina.\n'
      'https://www.ign.gob.ar/AreaServicios/Argenmap/Introduccion',
    );
    yield const LicenseEntryWithLineBreaks(
      <String>['Weather overlay'],
      'Weather data by Open-Meteo.com, under CC BY 4.0.\n'
      'https://open-meteo.com/\n'
      'https://creativecommons.org/licenses/by/4.0/',
    );
    yield const LicenseEntryWithLineBreaks(
      <String>['Flight restriction zones'],
      'Zones combine the ANAC AIP, ANAC MADHEL open data, national park\n'
      'boundaries and sites from the Instituto Geográfico Nacional (IGN),\n'
      'runways, sites, power lines and borders from OpenStreetMap\n'
      '(© contributors, ODbL), terrain from Terrain Tiles (Mapzen), and\n'
      'optional OpenAIP exports, published via the Dónde Vuelo API.\n'
      'https://ais.anac.gob.ar/aip\n'
      'https://www.ign.gob.ar/\n'
      'https://datos.anac.gob.ar/madhel/\n'
      'https://www.openstreetmap.org/copyright\n'
      'https://www.openaip.net/',
    );
    yield const LicenseEntryWithLineBreaks(
      <String>['Place search'],
      'Geocoding via self-hosted Photon (OpenStreetMap Argentina index).\n'
      'https://www.openstreetmap.org/copyright',
    );
    yield const LicenseEntryWithLineBreaks(
      <String>['Weather alerts'],
      'Argentina Servicio Meteorológico Nacional (SMN) CAP RSS advisories.\n'
      'https://www.smn.gob.ar/',
    );
  });
}
