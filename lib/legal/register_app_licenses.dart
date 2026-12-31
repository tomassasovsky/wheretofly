import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Registers data-source attributions shown in [LicensePage] / [showLicensePage].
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
      'Zones combine ANAC MADHEL open data, national park boundaries from\n'
      'the Instituto Geográfico Nacional (IGN), runways, sites, power lines\n'
      'and borders from OpenStreetMap (© contributors, ODbL), terrain from\n'
      'Terrain Tiles (Mapzen), and optional OpenAIP exports, published via\n'
      'the Dónde Volar API.\n'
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
