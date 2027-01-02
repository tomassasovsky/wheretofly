# where_to_fly.ar — Dónde Volar 🇦🇷🚁

[![Flutter](https://img.shields.io/badge/Flutter-3.47+-02569B?logo=flutter)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.6+-0175C2?logo=dart)](https://dart.dev)

![where_to_fly — Know where you can and can't fly your drone across Argentina](where_to_fly-portfolio-cover.png)

**Know where you can — and can't — fly your drone across Argentina.**

Tap anywhere on the map and the app tells you whether you may fly there for your selected ANAC permission and flight modality — and, if not, how to request the right authorization. Built on the [ANAC regulatory framework](https://www.argentina.gob.ar/anac/nuevo-marco-normativo-para-la-operacion-de-drones) (Resolución ANAC 550/2025 and RAAC 100).

## Features

### Map & flight rules

- **Interactive map** — [flutter_map](https://pub.dev/packages/flutter_map) with the official **IGN Argenmap** basemap (light and dark, no API key; see [Map tiles](#map-tiles)). Colour-coded restriction zones across Argentina.
- **Tap-to-check** — verdicts *Podés volar* / *Podés volar con tu permiso* / *No podés volar* / *No estamos seguros*, with the zones involved. When the zones were last checked more than 28 days ago, the app says it is not sure instead of saying you can fly; it still shows where you can't.
- **Flight modality** — VLOS, EVLOS, **BVLOS / full FPV**, night, and over-people; each modality maps to a minimum ANAC authorization (e.g. BVLOS blocked for recreational pilots even in open airspace).
- **Permission levels** — Recreativo, piloto registrado ANAC, autorizado/comercial, permiso especial por zona; verdict updates live.
- **Zone categories** — controlled airspace (CTR), prohibited, restricted, national parks, critical infrastructure — fed from the backend (ANAC MADHEL, OpenAIP, bundled baseline).
- **Locate me** — centre on GPS and check the spot immediately.
- **Search** — geocode Argentine places via OpenStreetMap Nominatim (no API key); successful lookups cached for **offline** resolution.
- **Offline rules** — zone cache + local `FlightRulesRepository` verdicts work without a network; map tiles and first-time zone sync need connectivity.
- **Wind overlay** — off by default because the Open-Meteo tile host no longer resolves; gust raster (`.om` + `wasm_run`); see [Wind field](#wind-field-open-meteo).
- **Resources** — step-by-step guidance and links to official ANAC / Argentina.gob.ar permission pages.

### Account, social & messaging

- **Auth** — sign up / log in against the Dónde Volar backend; session restored on launch (`/splash` → map or login).
- **Social** — feed, explore, posts (photo/video), profiles, likes and comments.
- **Messaging** — direct threads and in-app chat.

### App experience

- **Bilingual (EN / ES)** — UI via Flutter `gen-l10n`; regulatory text stays in Spanish to match ANAC terminology.
- **Light & dark themes** — Cupertino and custom components (`lib/ui/`), persisted; map style follows appearance.
- **Layered monorepo** — VGV-style packages under `packages/`, Bloc + GoRouter in `lib/`.

## Architecture

[Very Good Ventures layered architecture][vgv-arch]: one-directional dependencies  
`data` ← `repository` ← `business logic` ← `presentation`. Repository packages do not import Flutter.

```
where_to_fly/
  lib/                          # presentation + business logic
    bootstrap.dart              # wires clients → repositories → App
    app/                        # MaterialApp, GoRouter, shell tabs
    auth/                       # AuthCubit, login, signup, splash
    map/                        # MapCubit, flutter_map UI, wind overlay
    social/                     # feed, explore, posts, profiles
    messaging/                  # threads, chat
    settings/  resources/  l10n/
  packages/
    auth_api_client/  auth_repository/
    backend_zones_api_client/  zones_api_client/
    flight_rules_repository/
    geocoding_api_client/  geocoding_repository/
    location_client/  location_repository/
    messaging_api_client/  messaging_repository/
    social_api_client/  social_repository/
    settings_repository/  storage/
    weather_api_client/  weather_repository/
    argentina_bounds/
  backend/                      # Dart API — zones ingest, auth, social, messaging
```

`MapCubit` composes `FlightRulesRepository` for geofence + verdict logic; zone polygons are the newest of the backend feed (`backend_zones_api_client`, with a local cache) and the bundled ones.

[vgv-arch]: https://engineering.verygood.ventures/development/architecture/architecture/

## Running

> Errors like *"Couldn't resolve `flutter_localizations`"* or missing `app_localizations.dart` → run `flutter pub get` (regenerates `lib/l10n/gen/`).

```bash
flutter pub get
flutter run
flutter test
flutter analyze
```

Point the app at your backend (see `lib/config/api_config.dart` or `--dart-define` for base URL). For iOS: `cd ios && pod install` (minimum iOS 15).

### Map tiles

The basemap is **Argenmap** from the Instituto Geográfico Nacional (IGN): `mapabase_gris` in light mode and `argenmap_oscuro` in dark mode. It needs no API key. The URLs are in `lib/map/map_config.dart`; IGN serves TMS, so tile rows count from the south. The credit to IGN must stay visible on the map.

### Wind field (Open-Meteo)

Off by default: `map-tiles.open-meteo.com` no longer resolves. To build it, add `- assets/om/` to the assets in `pubspec.yaml` (it is GPL-2.0-only, so the published app does not include it) and pass `--dart-define=WIND_MAP_ENABLED=true` to show the **wind** switch in the map legend; the wind and store screenshot tests in `integration_test/` need that flag too. Android/desktop decode `.om` tiles in-app (WASM in `assets/om/`, GPL-2.0-only). iOS and other targets fetch PNG tiles from the backend at `GET /v1/wind/tiles/{z}/{x}/{y}.png` (same API host as weather). Optional dev server: `dart run tooling/om_tile_server/bin/server.dart` with `--dart-define=WIND_TILE_BASE_URL=http://127.0.0.1:8765`.

```bash
flutter run --dart-define=WIND_MAP_ENABLED=true   # show the wind switch in the map legend
```

### Platform permissions

Configured in `AndroidManifest.xml` (`INTERNET`, location) and `Info.plist` (`NSLocationWhenInUseUsageDescription`).

### Branding assets

Launcher icon and native splash are generated from `assets/icon/`:

```bash
dart run flutter_launcher_icons
dart run flutter_native_splash:create
```

## Zone data

Published by the **Dónde Volar backend** (`GET /v1/zones`), merging:

1. **Bundled baseline**
   - control zones and prohibited, restricted and dangerous areas from the AIP (AD 2.17, ENR 2.1, ENR 5.1), up to 500 m above ground;
   - national parks and other nationally protected areas with the official IGN boundaries;
   - military, security-force and prison sites, energy, water, gas and chemical plants, substations, high-voltage lines, public buildings, police stations and embassies, from IGN and OpenStreetMap;
   - approach and take-off climb surfaces of instrument runways, past the 5 km of the aerodrome.
2. **ANAC MADHEL** — aerodromes and heliports, `https://datos.anac.gob.ar/madhel/api/v2/airports/`.
3. **OpenAIP** — controlled/restricted airspace when `OPENAIP_API_KEY` is set on the backend.

Temporary restrictions (NOTAMs) are a separate feed, `GET /v1/zones/notams`. The backend reads them from ANAC at most once an hour. If ANAC does not answer, it keeps serving the last list with its date, or a 503 when it has none. When the app has no list from the last 24 hours, it says that the NOTAMs were not checked.

The app opens with the zones on the phone and reads the feed in the background. It uses the feed only when it is newer than the bundled zones.

```bash
# Refresh feed
curl -X POST http://localhost:8080/v1/cron/zone_ingest \
  -H "x-cron-secret: <JWT_SECRET>"

# Refresh the bundled zones from their sources and rebuild the feed files
dart run packages/zones_api_client/tool/refresh_zones.dart
```

The ingest publishes nothing if MADHEL or a configured OpenAIP fails, so old data is never dated as current. The feed is dated no later than the last check of the AIP zones. The feed's ETag is a hash of the file and its date is the file's `dataUpdatedAt`.

**Refresh the zones at least every 28 days.** After that the app answers "not sure" instead of "you can fly".

`refresh_zones.dart` runs every importer and writes a summary of the zones added, removed and changed. It puts the files back, with their dates, and fails when a source does not answer after three tries, when its answer is incomplete, when a document of the AIP changed, or when a kind of zone loses more than 5% (and more than two) of its zones or of its outlines.

The workflow [`refresh-zones.yml`](.github/workflows/refresh-zones.yml) runs it every Monday, tests the package and opens or updates one pull request from `automation/zone-refresh`. It never merges. After merging, rebuild the `api` image: the server publishes the feed that is in the image. The workflow needs:

- the setting *Settings > Actions > General > Allow GitHub Actions to create and approve pull requests*;
- a connection to ANAC. If GitHub's machines have none, run the script on a machine that does and open the pull request from there, or save ANAC's three pages on that machine and pass them with `--madhel` and `--aip`;
- some activity in the repository: GitHub stops scheduled workflows after 60 days without any.

| Source | Refresh |
| --- | --- |
| MADHEL (ANAC): aerodromes and heliports | Automatic |
| OpenStreetMap: runways, sites, buildings and borders that follow a road, a railway or the coast | Automatic |
| IGN: parks, sites and runways | Automatic |
| Terrain for the approach surfaces | Automatic |
| AIP (ANAC): zones, thresholds and instrument runways | The check is automatic. When a document changed, the run names it and fails until a person reads it and corrects `aip_airspace.json`, `aip_thresholds.json` or `aip_instrument_runways.json` in `packages/zones_api_client/tool/` |
| Measured on satellite images: `measured_runways.json`, `traced_sites.json` | By hand |
| AIP supplements, AIP charts and new instrument approaches; closed sites that a source still lists | By hand. Nothing warns of a change |

| Place | Zone | Rule |
| --- | --- | --- |
| Aerodrome | 5 km from the runway thresholds, at both ends of every runway | RAAC 100.15 (g), 101.10 |
| Heliport | 1 NM at any height, and 1 to 2 NM above 150 ft | RAAC 100.17 (c) |
| Approach and take-off climb surface | From 5 to 15 km, above the height of the surface over the terrain | RAAC 100.17 (a), RAAC 154 |
| Control zone, prohibited, restricted or dangerous area | Limits published in the AIP | RAAC 101.10 |
| Helicopter corridor (Córdoba) | 150 m to each side, up to 1,000 ft | RAAC 100.17 (d) |
| Armed Forces, Gendarmería, Prefectura and prisons | 2 km from the outline | RAAC 100.17 (g) |
| Plants, substations, high-voltage lines, public buildings, police stations, embassies | The outline; 25 m around lines and around sites with only a position | RAAC 100.17 (h, i, j) |

Where the AIP follows a road, a railway or the coast, the outline follows that line in OpenStreetMap. Areas that start higher than 500 m above ground are left out.

Where the data comes from, when it is not ANAC:

- **Runway thresholds.** The AIP publishes 51 aerodromes. The others come from OpenStreetMap (409), satellite images (28) and IGN (27). Compared with the AIP, OpenStreetMap is 9 m off (median). Of the 27 from IGN, 22 were checked on satellite images and agree within 12 m; the other 5 (ALC, CII, CIT, GIT, LVA) cannot be seen there. Four private strips (BLO, CSN, PEP, ROH) appear in no source: they get 850 m more around the MADHEL position.
- **Sites.** 12,933 of 18,107 have an outline: 10,218 mapped as such, 2,599 from the building or grounds the position is in, and 116 measured on satellite images (`tool/traced_sites.json`, about 10 m of error). The other 5,174 have only a position. 4,651 of those are public buildings and police stations.
- **Public buildings.** The ones OpenStreetMap maps as a government office, town hall, courthouse, government building or police station. A building that nobody mapped is missing. RAAC 100.17 (i) does not list which buildings count. 42 of the outlines cover more than 3 hectares, because OpenStreetMap marks the whole grounds.
- **Approach surfaces.** The AIP text confirms an instrument landing system at 35 runway ends. It does not say which other ends are for instruments, so both ends count at the airports with an instrument chart. Terrain has about 30 m per pixel. Each surface is divided into cells that start at the lowest height of the surface in the cell. Below 150 m above ground, a cell starts 5 m under the real surface (median; 14 m at the 90th percentile). In steep terrain it can be more than 100 m.

Not included: the VFR and helicopter corridors of Buenos Aires and the Sarmiento corridor in Córdoba, which ANAC publishes only as charts.

The zones contain OpenStreetMap data (© contributors, [ODbL](https://www.openstreetmap.org/copyright)): show the attribution wherever they are used, and offer the zone feed under the same licence.

Protected areas and AIP zones are drawn with their outline. In the feed each zone is still a `Point` with a radius, and the outline is in `properties.boundary`, so older app versions can read it. **Always confirm current ANAC NOTAMs/AIP before flying.**

## Regulatory sources

- [ANAC — Nuevo marco normativo para drones](https://www.argentina.gob.ar/anac/nuevo-marco-normativo-para-la-operacion-de-drones)
- [ANAC — RPA / RPAS](https://www.argentina.gob.ar/anac/rpa-rpas)
- [Resolución ANAC 904/2026](https://www.argentina.gob.ar/normativa/nacional/norma-432478/texto) — amends RAAC 100, 101 and 102, in force since 2026-11-24.
- Resolución ANAC 550/2025 / RAAC 100 — Categorías Abierta, Específica, Certificada; 122 m ceiling; &lt; 250 g deregulation rules.

## License

The code is under the [MIT licence](LICENSE), with these exceptions:

- The Open-Meteo wind modules in `assets/om/` are under [GPL-2.0-only](LICENSES/GPL-2.0-only.txt).
- The zone data in `feed/` and `backend/data/` contains OpenStreetMap data, under the [ODbL](https://www.openstreetmap.org/copyright). The other sources are listed above and in the app's licences page.
