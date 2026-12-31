# App Store — first release (v1.0.0)

## Build and upload

Signing needs a paid Apple Developer membership and an "Apple Distribution" certificate, which Xcode
creates on the first upload.

```bash
flutter build ipa --release
open build/ios/archive/Runner.xcarchive
```

In the Xcode window: **Distribute App → App Store Connect**. The bundle ID is `dev.aquiles.wheretofly`.

## App Store Connect checklist

1. **New app** — iOS, primary language Spanish (Mexico) or English (U.S.), bundle ID as above.
2. **Texts** — copy from `store/listing.md`.
3. **iPhone screenshots** — `store/marketing/<locale>/ios_6.7/` (1290×2796).
4. **iPad screenshots** — `store/screenshots/<locale>/ios_ipad_13_raw/` (2064×2752).
5. **Category** — Navigation. Secondary: Weather or Utilities.
6. **Privacy policy** — `https://dondevolar.aquiles.dev/privacy`.
7. **App privacy** — see the answers below. They match `ios/Runner/PrivacyInfo.xcprivacy`.
8. **Export compliance** — the app only uses HTTPS and the encryption of iOS.
9. **Review notes** — "The app needs no account. Tap any point on the map to get an answer. The data
   covers Argentina only: search for 'Buenos Aires' if the device is elsewhere."

## App privacy answers

| Data | Used for | Linked to the user | Tracking |
|------|----------|--------------------|----------|
| Precise location | App functionality | No | No |
| Search history | App functionality | No | No |

Nothing else is collected: the release has no accounts, ads, analytics or crash reports.
