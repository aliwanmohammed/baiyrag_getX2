# Kafo release update — 2026-09-23

Applied on top of `kafo_hypermarket_release_polish_2026-09-22.zip`.

## Implemented
- Preserved the existing Home and feature layouts; no UI architecture rewrite.
- Replaced the BHM visual logo assets with the supplied Kafo logo.
- Brand primary palette now uses the orange sampled from the supplied logo: `#DB702C`.
- Rebuilt Android and iOS launcher icon assets from the supplied Kafo logo.
- Replaced the animated custom-painter Splash with a lightweight single-color orange Splash, removing the `_GoldenRoutePainter` crash path. The English `kafo` on the Flutter splash is black.
- Native Android/iOS launch backgrounds use the same orange to avoid a white flash before Flutter renders.
- Checkout address selection is now independent from the default address. Selecting an address from Checkout stores that explicit selection and the order uses its `locationId`.
- Product cards show a compact purchase-count row directly under the image when `sold_quantity_last_2_days > 200`, using the existing backend field.
- Notification taps now mark read and route order notifications to Orders, and offer/promotion notifications to Ads, without inventing unsupported detail-fetch endpoints.
- Settings/localized displayed version corrected from `v1.0.0` to `v1.0.1` to match project version `1.0.1+5`.
- Android main INTERNET permission remains present.
- Release signing Gradle configuration includes the null-safe property handling validated during the user's local debug build.
- Obsolete duplicate Android MainActivity under `com/example/kafo_hypermarket` removed; `BM.hypermarket` remains the application namespace/id.
- iOS Podfile from the latest release-polish baseline is preserved.

## Intentionally not fabricated
- The archive does not contain `android/key.properties` or `android/app/upload-keystore.jks`; signing secrets/private keys must not be packaged. Copy/use the user's existing local files when building the release.
- A signed AAB cannot be verified in this environment because Flutter/Dart CLI and the user's private keystore are unavailable here. Run `flutter analyze`, `flutter test`, then `flutter build appbundle --release` locally.
- Real-backend release validation requires the reachable production/staging backend and valid credentials/data.
- Final iOS signing/archive requires macOS + Xcode/CocoaPods.
- Analytics/crash-reporting provider integration is not invented without the provider project/config files.
- Points/Terms remain dependent on real product/legal/backend content; no fake balances, contracts, or legal text were introduced.
