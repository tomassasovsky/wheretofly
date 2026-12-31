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
      'Wind gust and direction fields from Open-Meteo (DWD ICON model).\n'
      'https://open-meteo.com/',
    );
    yield const LicenseEntryWithLineBreaks(
      <String>['Flight restriction zones'],
      'Zones combine the ANAC AIP, ANAC MADHEL open data, national park\n'
      'boundaries from the Instituto Geográfico Nacional (IGN), OpenAIP\n'
      'exports and zones added by the project, published via the Dónde\n'
      'Volar API.\n'
      'https://ais.anac.gob.ar/aip\n'
      'https://www.ign.gob.ar/\n'
      'https://datos.anac.gob.ar/madhel/\n'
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
