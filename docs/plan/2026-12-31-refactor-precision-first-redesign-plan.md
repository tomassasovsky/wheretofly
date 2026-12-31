---
title: "refactor: precision-first redesign"
type: refactor
date: 2026-12-31
status: proposed
---

# Precision-first redesign

Goals, in the order they constrain the work: accurate data, precision, ease of
use, premium Flutter app.

## Summary

The app answers one question: "Can I fly this drone here, now, and how high?"
Today it can answer that question wrongly, and at the moment it does not show a
map. The redesign makes four changes:

1. Zone data stores facts (geometry, height limits, source, date). It no longer
   stores who may fly.
2. A separate rules package applies ANAC's published rules to those facts. The
   answer is a maximum height with a citation, not only yes or no.
3. Zone data is built and tested in CI, then published as a versioned file. A
   build that fails a check is not published.
4. The app becomes one map and one answer. Accounts, social and messaging are
   removed.

## What is wrong today

Measured on 2026-12-31 against the production API, `master` and the open PR
stack ([#8](https://github.com/tomassasovsky/where_to_fly/pull/8) to
[#12](https://github.com/tomassasovsky/where_to_fly/pull/12)).

### Broken now

| Problem | Evidence |
| --- | --- |
| The basemap does not load | Every CARTO tile tested, light and dark, returns the same "API KEY REQUIRED" image. Seen in the iOS simulator. |
| The wind layer does not load | `map-tiles.open-meteo.com` no longer resolves. The production wind endpoint returns 500. |
| Production zones are seven months old | `/v1/zones` serves `bundled-v1`, dated 2026-06-04. Nothing in the repo schedules the ingest. |
| Clients can stay on old zones | The ETag comes from a database row, not from the file. If the file is replaced without an ingest, clients still get 304. |

### Wrong answers

| Problem | Evidence |
| --- | --- |
| National parks are hand-placed circles | Compared with OpenStreetMap boundaries for 35 of 36 parks, the circles miss 48% of the real park area, and 49% of the circle area is outside any matching park. |
| Two parks are in the wrong place | Aconquija is about 115 km off. Iberá is about 170 km off. |
| Known no-fly places read as allowed | No production zone covers the Perito Moreno glacier, so the verdict there is "You can fly here". It is inside Los Glaciares National Park. The PR stack does not fix the parks. |
| Terrain height is assumed to be 0 m | In the PR stack's feed, SAR 103 Tunuyán has a floor of 609.6 m MSL. Ground there is 890 to 5,205 m. All 44 sampled points inside the zone are skipped as "too high to matter". |
| The rules are not ANAC's rules | See the next table. |

### Rules: code against regulation

Source: [Resolución ANAC 904/2026](https://www.argentina.gob.ar/normativa/nacional/norma-432478/texto),
in force since 2026-11-24. It amends RAAC 100, 101 and 102.

The last column is the state before 2026-12-31, except where it says "done".

| Subject | Regulation | App today |
| --- | --- | --- |
| Drones under 250 g | Outside RAAC 100 (100.01 c) | Never asks the weight |
| Controlled airspace near a runway | 43 m limit within 5 km of the thresholds; approach and climb-out surfaces prohibited (100.15 g) | Done: 5 km from the runway ends and the 53 control zones published in the AIP. The 43 m limit and the approach surfaces are not modelled |
| Heliports | Prohibited within 1 NM (1,852 m); 150 ft limit from 1 to 2 NM (100.17 c) | Done: 1 NM at any height, 1 to 2 NM above 150 ft |
| VFR corridors and helicorridors | Prohibited, plus ½ NM beside VFR corridors (100.17 b, d) | Missing |
| Military, security forces, prisons | 2 km around the site (100.17 g) | Three military sites and one prison |
| Power stations, fuel, chemical and water plants, high-voltage lines | No flight over them without the owner's approval (100.17 h, j) | Four sites |
| Flight with an observer | Allowed in the Open Category (101.07 a 1) | Requires "registered pilot" |
| Protected areas | ANAC's guidance names parks, reserves and protected areas | 36 parks, no reserves |

The permission picker (recreational, registered, commercial, special permit)
does not match the regulation's categories (Open, Specific, Certified).

### Harder to use than it needs to be

- The user must pick a permission, a flight type and a height range before the
  answer means anything. The answer card repeats all three above the reason.
- The reason is below the fold, under the weather card, and uses the raw MADHEL
  name.
- A weather failure is the most prominent element on a "You can fly" card.
- The outdated-data banner shows a raw timestamp.
- Startup waits for a zone download of up to 12 seconds before the first frame.

### Cost of unused code

`AppMode.mapOnly` is `true`, so accounts, social and messaging cannot be
reached. They are about 5,100 lines of the app and packages, plus most of the
backend. The wind decoder adds 1,600 lines and a 14 MB native library per
Android architecture.

## The new design

### Product

One screen: a full-screen map with one answer sheet. It opens on the user's
position with the answer already shown.

Setup asks one question, the drone's weight: under 250 g, 250 g to 25 kg, or
over 25 kg. Flight at night, beyond line of sight and special authorizations
are options on the sheet, off by default.

The answer has four forms:

| Answer | Example |
| --- | --- |
| Clear | "Up to 122 m" |
| Limited | "Up to 45 m. Heliport 2.4 km away." |
| Needs authorization | "Ask EANA. Mendoza control zone." |
| No | "No. Los Glaciares National Park." |

"Not sure" replaces any of these when a required source is missing or expired,
or when the point is closer to a boundary than the GPS error. It always names
the reason. It is never shown as a yes.

Every reason has a plain name, the distance, the article, the source and the
date it was checked. Every authorization names who grants it.

### Structure

```
data/                    source snapshots, golden points, validation reports
tooling/airspace_build/  fetch → normalize → validate → publish (runs in CI)
packages/
  airspace_data/         snapshot format, download, cache, signature check
  airspace_rules/        rules as pure Dart, versioned by resolution
  airspace_engine/       geometry, terrain, GPS error → FlightAnswer
  weather/  geocoding/  location/  settings/
  app_ui/                theme, type, motion, answer sheet, map style
lib/                     check/  onboarding/  settings/
```

`airspace_rules` is the central change. Each rule takes a feature and a flight
and returns a constraint:

```dart
Constraint(
  maxHeightAgl: 45.7,
  authority: Authority.heliportOperator,
  citation: Citation('RAAC 100.17(c)(ii)', 'Res. ANAC 904/2026'),
);
```

The answer is the most restrictive constraint. When ANAC publishes a new
resolution, a new ruleset is added and the tests show which answers change.

### Data sources

| Data | Source | Today → available |
| --- | --- | --- |
| Protected areas | IGN WFS `ign:area_protegida` | 36 circles → 506 areas, 39 of them national park polygons |
| Military sites | IGN `instalacion_militar_SU001` | 3 → 152 |
| Prisons | IGN `estructuras_operativas_y_defensivas_090101` | 1 → 186 |
| Heliports | MADHEL and IGN `GB035` | 34 → 154 in IGN, to be reconciled |
| Power stations | IGN `puntos_de_energia_AD010` | 4 → 445 |
| CTR, prohibited, restricted, danger | ANAC AIP, `tool/aip_airspace.json` | Done, waiting for a person's review. Of the TMAs only Posadas starts below 500 m; the others are left out |
| Runway thresholds | IGN `lineas_de_transporte_aereo_GB055` | Done for 490 of 519 aerodromes |
| Temporary restrictions | EANA NOTAM page | Parser in PR #12 |
| Ground elevation | Copernicus GLO-30 | None |

The IGN service states that its data may be reused and redistributed under
Ley 27.275.

IGN is a mapping agency, so its military, prison and power data shows where a
site is, not whether ANAC treats it as restricted. These features carry that
note in the app.

### Checks before a snapshot is published

- 150 golden points with a known answer and citation, including every national
  park and every controlled aerodrome. One false "clear" stops the build.
- Geometry is valid, inside Argentina, and no feature moved more than 500 m
  without a reviewed exception.
- No source lost more than 2% of its features. Today a failed download is
  silently published as an empty source.
- Every feature has a source, a source date and an expiry date.
- AIP coordinates need a person's approval before release.

### Map

Replace `flutter_map` and raster tiles with `maplibre_gl` and vector tiles.
This gives smooth zoom and rotation, a map style that matches the app, and
zones drawn on the GPU.

- Basemap: step 0 uses IGN's Argenmap raster tiles, which need no key. With
  vector tiles, OpenFreeMap first, which needs no key either. Then a
  PMTiles extract of Argentina on the existing server, so another provider
  change cannot blank the map.
- The minimums rise to iOS 15.5 and Android 7.0.
- Only zones that affect the current drone are drawn. Colour means the answer,
  not the zone category.

### Visual direction

- One neutral palette with one accent. Green, amber and red are used only for
  answers, always with an icon and text.
- The height is the largest text on screen.
- One sheet with three positions replaces the card, the bottom bar and the
  configuration sheet. Search and locate are the only floating controls.
- Motion only where it explains something: the sheet follows the finger, the
  height counts to its new value, and the limiting zone lights up. All of it
  respects the reduce-motion setting.
- Targets: first answer within 1 s from cached data, an answer within 100 ms of
  a tap, 120 fps while panning on supported phones, WCAG 2.2 AA.

### Backend

It becomes static snapshot files plus a small proxy for weather and geocoding.
Postgres, accounts, posts, messages and the wind renderer are removed. Two
security problems go with them: any signed-in user can trigger an ingest, and
the cron secret is the JWT signing key.

## Order of work

| Step | Result | Depends on |
| --- | --- | --- |
| 0. Stop wrong answers (code done 2026-12-31, not released) | Working basemap, IGN park polygons, wind hidden, outdated data shown as "not sure", feed ETag from the file | – |
| 1. Remove unused code | Social, messaging, accounts and wind deleted | 0 |
| 2. Rules | `airspace_rules` for Res. 904/2026 with tests per article | – |
| 3. Data build | CI build, golden points, versioned snapshot | 2 |
| 4. Engine | Height answer, distance to boundary, GPS error, terrain | 2, 3 |
| 5. New app | MapLibre, answer sheet, weight setup, `app_ui` | 1, 4 |
| 6. Live data | NOTAMs, scheduled refresh, expiry | 3 |

### What happens to PRs #8 to #12

Do not merge the stack as it is. PR #8 adds 242,000 lines and the stack builds
on circles and on permissions stored in the data. Reuse these parts:

- the four-state verdict and its typed reasons
- the AIP boundary parser and its tests
- the zone merger
- the NOTAM client and parser

## Decisions for the owner

1. **Remove social, messaging and accounts?** Recommended. They are switched off
   and make every change slower. Git history keeps them.
2. **Aerodromes in the Open Category.** 101.10 bars the Open Category from
   control zones and aerodromes, while 100.15(g) allows up to 43 m within 5 km.
   The app uses the stricter reading and answers "needs authorization" (done
   2026-12-31, after the owner asked for accurate rules).
3. **Drones under 250 g.** RAAC 100 excludes them. Park rules and emergency
   operations still need to apply. Confirm the wording with ANAC.

## Not verified

- The parts of RAAC 101 and 102 that Res. 904/2026 did not amend. The night
  rule here comes from ANAC's guidance page, not from the regulation text.
- The NOTAM reader against ANAC's live page, which did not answer on
  2026-12-31. It is tested with a page saved earlier.
- The VFR and helicopter corridors of Buenos Aires (AIP ENR 3.3 and 6.9 to
  6.12) and the Sarmiento corridor in Córdoba: ANAC's server did not send the
  charts, so they are not in the data.
- The new app on a device. This Mac has no iOS 26.5 platform installed, so the
  review used an iOS build from 17 June 2026.
