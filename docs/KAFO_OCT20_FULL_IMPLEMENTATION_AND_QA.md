# KAFO Hypermarket — 20 October 2026 implementation and verification report

## Project baseline
- Built from `kafo_oct20_phase1_2026-10-20.zip`, itself created from the 19 October project upload.
- Restored complete iOS Xcode/Podfile project and essential Android Gradle wrapper/build files from the **19 October original archive**. Earlier Phase 1 ZIP had omitted these platform files.
- Kept backend contracts and main Home page layout intact. Category directory is the only deliberately redesigned customer page.

## Changes implemented (code review evidence)
1. **IDs and labels**: Android `namespace` and `applicationId` are `kafo.hypermarket`, with matching `MainActivity` source package. Removed the stale former Android activity. Android/iOS name is `كفو هايبر ماركت`; iOS Runner bundle ID and RunnerTests identifier changed consistently. App release-visible version `1.0.0` with build number `+1` (development only).
2. **Signing hygiene**: release signing configured from *local* `android/key.properties` + keystore; a Release Gradle task checks values and file existence, without blocking Debug. Added ignores and example properties. Keys, passwords and keystore ARE NOT included in the distributed ZIP.
3. **Scanner**: both camera and typed code use the existing single `lookupBarcode()` path. Removed `uniqueNumber` fallback; introduced `UnitBarcodeMatcher` matching **only the exact unit barcode**, preserving leading zeros and the matched unit index. Backend `/products?search=...` **must support barcode-search candidates**; this requires live backend verification.
4. **Calling**: standardized shared `AppCallButton`, backed by `AppActionsController.callPhone` and `LauncherUtils`; integrated into contact tile, delivery profile/details, and admin profile. Arabic/Persian digit normalization, `tel:` dialer attempt, fallback handler, invalid input checks, and Android DIAL query visibility. Calls require a device with a handler/dialer; app does not place calls without confirmation.
5. **Admin profile**: identity fields from authenticated session, phone dial control, logout control, and integrated admin reports/profile floating shell via router.
6. **Floating navigation**: removed role-specific BottomNavigationBar sheets; both admin and delivery now use the same shared floating visual bar treatment as the customer (active circle, selected outlined icon, filled unselected icon). Overlay avoids a solid navigation strip. Added bottom list space where practical to reduce obscured final items.
7. **Messages**: shared overlay-based AppMessage for notifications, add-to-cart, admin/delivery notices and older AppSnackBar facade; toast is theme-aware and permits four lines. Flutter debug yellow-black RenderFlex overflow markers require runtime reproduction; code changes are mitigation, not proof every overflow is fixed.
8. **Categories**: changed to an offers hero block plus horizontally composed image/name/action cards; responsive number of columns. Category data, route, special offers ID, pull-to-refresh and loading/error states preserved. Home screen layout untouched.
9. **Visual tokens**: extracted all literal hex colors, numeric `BorderRadius.circular`/`Radius.circular` values, and literal font sizes within feature files and shared `lib/app/widgets`, `lib/core/widgets` to exact-value Design System aliases in `app_visual_tokens.dart`, without modifying their numeric/visual values. Material palette aliases likewise centralized. This achieves a central source for direct visual constants in these folders, not yet a full semantic migration or full accessibility check. `Theme.colorScheme` remains preferred for dynamic theme components.
10. **Legal placeholder**: Terms route now explicitly says approved legal terms are unavailable until publication, rather than showing only an ambiguous title. Do not publish store submission without approved terms and policy.
11. **Tests**: added isolated unit tests for exact barcode matching/leading zero handling and Arabic/Persian phone number normalization.

## Confirmed preserved
- No changes to ProductRepository API request path, checkout API calls, auth controllers, existing models, or Home page widget tree.
- Product Card `soldCount` remains the **maximum of unit-specific** `soldQuantityLast2Days` values; indicator only if `>200`, **not sum**. This follows user's clarification.
- Checkout `locationId` still comes from `selectedAddress` (not forced to default), not runtime verified.
- All app image/icon assets remain present from the baseline project.

## What could NOT be verified in this environment
- Flutter/Dart CLI is not installed; no claim of `flutter analyze`, `flutter test`, Android APK/AAB compilation or app startup success from this revised package. Previous user-provided analyze + 4/4 tests results apply **only to the previous Phase 1 archive**.
- Android release keystore is private and not present, so cannot build and verify signed AAB here.
- iOS Xcode/CocoaPods requires a macOS machine, matching Apple requirements.
- Backend barcode-search support, address selection end-to-end, order submission, scanner camera, phone dialer, live auth/admin permissions and runtime performance require device/backend test.
- Firebase Analytics/Crashlytics not provisioned/configured; `AppTelemetry` remains local logging only. No fictitious credentials or Firebase app created.

## Current open items before store submission
- Run `flutter analyze`, `flutter test`, `flutter run`; resolve any new diagnostics against this archive.
- Run `flutter build appbundle --release` using locally-held Android signing data; verify the AAB is signed and works with the production API.
- Test barcode scan and manual entry against real backend including products with a barcode distinct from the item number.
- Test phone dialing from admin, delivery, and public contact pages on a real handset.
- Test admin and delivery floating nav on devices with gestures/3-button navigation, RTL/LTR, text scale and dark mode.
- Test categories new page with large category names and slow/corrupt images; regression-check Home, Cart, Checkout, Orders.
- Test address selection: choose a **non-default** address, place test order, confirm actual saved order location server-side.
- Order Tracking screen and notification `reference_id` direct routing remain deferred pending model and navigation API review (basic notifications exist).
- Points is Coming Soon until a verified backend contract is available.
- Publish approved terms, privacy/support/store data; determine Firebase telemetry choice and privacy requirements.
- Finish iOS signing/archive/TestFlight validation on macOS.
- Reduce remaining custom component-specific visual tokens to semantic tokens only when visual-regression evidence is available. The source-of-truth extraction is done but semantic classification requires review.

## Local commands (Windows PowerShell)
```powershell
flutter clean
flutter pub get
flutter analyze
flutter test
flutter run
flutter build appbundle --release
```
Keep `android/key.properties` private with actual `storePassword`, `keyPassword`, `keyAlias=upload`, `storeFile=upload-keystore.jks`; place the keystore in `android/app/`. Neither file belongs in ZIP or Git.
