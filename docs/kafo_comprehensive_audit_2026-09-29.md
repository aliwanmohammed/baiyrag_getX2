# Kafo / BHM — Comprehensive Static Audit — 2026-09-29

## Scope
Audit based on the latest Kafo release-candidate archive from this conversation plus the 2026-09-29 requested visual corrections. Existing user-facing Home structure and backend/business logic were intentionally preserved.

## Applied in this revision
- Splash remains a single official orange background (`#DB702C`).
- Splash logo corrected: Arabic `كفو` white, check mark black, English `kafo` black, dot white; white slogan added below.
- Removed the previous animated route painter crash path; current Splash uses only fade/scale and image/text.
- Launcher icon corrected for visibility: white background, Arabic Kafo black, check/dot orange, English black with orange `f`.
- Android adaptive launcher background changed to white and generated Android/iOS icon assets refreshed.
- Version name restored to `1.0.0`; build number retained as `+5` to avoid unnecessary version-code rollback.
- Settings/localized visible version strings restored to `v1.0.0`.
- Home no-ads header height corrected to prevent the observed RenderFlex bottom overflow while preserving layout structure.
- Loading-state logo reference changed from the old BHM logo to the new Kafo asset.

## Verified existing fixes
- Main Android manifest contains `android.permission.INTERNET`.
- Android namespace/applicationId remain `BM.hypermarket`.
- Release signing configuration reads `android/key.properties`; private keystore/credentials are not bundled in this archive.
- iOS Podfile exists and targets iOS 15.0.
- Product card reads `sold_quantity_last_2_days` and shows the purchase-count line only when the maximum unit count is > 200.
- Checkout submits `locationId` from `AddressController.selectedAddress`; checkout address selection explicitly calls `selectAddress(address.id)` before returning.
- Notification tap routing exists for order notifications and offer/promotion notifications.
- Points screen explicitly presents the feature as coming soon; it does not fabricate a balance.

## Remaining functional/product gaps
1. **Order Tracking**: `OrderTrackingScreen` exists, but no router registration/navigation path was found. Decide whether to wire it from order details using real order status, or keep it hidden.
2. **Terms of Use**: `/terms-of-use` is still a placeholder Scaffold containing only `شروط الاستخدام`. Real approved terms content is required before production.
3. **Points**: intentionally Coming Soon. A real points API contract is still required before showing balance/history/redemption.
4. **Notification deep navigation**: current order notifications open the Orders list, not a specific Order Details page by `reference_id`. Offers open Ads, not necessarily a specific referenced ad. This can be improved only after confirming reference semantics/route contracts.
5. **Brand naming**: app display/localization strings still say `البيرق هايبر ماركت / Al Bayraq Hypermarket`; only visual identity assets were changed to Kafo. This was left untouched because the request changed logo/colors, not the legal/display app name.

## Design-system consistency remaining
Static counts in `lib/features` after this revision:
- direct `Color(0x...)`: 25 occurrences.
- direct `BorderRadius.circular(...)`: 126 occurrences.
- direct `fontSize:`: 22 occurrences.
These are consistency debt, not release-blocking bugs. Highest radius concentrations include Checkout, Product Details, Delivery widgets, Address, and Order Details. Do not mass-replace without visual regression testing.

## Localization remaining
Arabic text still appears directly in a number of feature files. Some occurrences are comments/debug/model strings rather than user-facing UI, so raw counts must not be treated as 1:1 UI bugs. Confirmed user-facing hard-coded text remains in Points and the Terms placeholder; Splash slogan is intentionally fixed Arabic per the requested design.

## Testing / QA remaining
Only the existing Auth/widget test set is present; coverage is still limited for Cart, Checkout, Orders, Coupons, Favorites, Notifications, Delivery, route guards, API errors, and concurrency/race cases.

Required local validation because Flutter CLI is unavailable in this execution environment:
1. `flutter clean`
2. `flutter pub get`
3. `flutter analyze`
4. `flutter test`
5. `flutter run`
6. Validate Splash and Home on the emulator and a physical Android device.
7. `flutter build appbundle --release` using the user's local `android/key.properties` and `android/app/upload-keystore.jks`.
8. Test the release build against the real backend: login/session restore, home, search, product units/offers, cart, checkout with a non-default selected address, order creation/details, notifications, favorites, coupon flows, delivery flows, logout/relogin.

## Platform remaining
- Android release signing cannot be certified until the local AAB build succeeds with the private keystore.
- iOS source preparation exists, but final `pod install`, device build, Xcode signing/archive and App Store validation require macOS/Xcode.
- `mobile_scanner` KGP warning observed previously is a future Flutter compatibility warning; it is not the current runtime failure but should be revisited when a compatible plugin release is available.

## Performance remaining
The previous Splash `Bad state: No element` painter path is gone. Performance still needs profiling on a physical device for Home scrolling, product grid/image decoding, search, cart, notifications, lifecycle resume, and API call duplication. Emulator skipped-frame logs alone are not sufficient for a production performance verdict.

## Release readiness status
The project is a release-candidate, not yet production-certified. The immediate gates are clean analyze/tests/run, successful signed AAB, real-backend release smoke test, Terms content decision, Tracking decision, and physical-device QA. iOS certification remains a separate Mac/Xcode step.
