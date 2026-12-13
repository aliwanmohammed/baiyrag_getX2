# Kafo — 2026-10-21 targeted fixes & QA

Source baseline: `kafo_oct20_complete_review_2026-10-20.zip` (user's last shared delivery), not a fresh architectural rewrite. Scope is barcode search, messages, category browser, and bottom navigation overlay. Customer home layout, authentication, admin profile, telephone action, and existing backend contract remain unchanged.

## Implemented in source

1. **Barcode scan and manual entry:** Both use `BarcodeScannerController.lookupBarcode()` and match **unit.barcode** exactly. No product `uniqueNumber` fallback. Preserves leading zeros. Manual entry now returns a code and closes before product lookup or ProductDetailsSheet; camera is paused while typing. Camera pause/resume failures no longer block manual lookup. Existing `GET /products?search=<barcode>` is attempted first, then an exact-unit-match bounded catalog pagination fallback (max 15 pages) for a server whose generic text search omits unit barcodes. The fallback is a compatibility workaround only: for a large catalog it does not guarantee all units can be searched. If the limit is reached, the UI displays an *inconclusive search* message, NOT the false claim that the item does not exist.
2. **Unified AppMessage:** Single overlay component for success/error/warning/info, icon and distinct color, title support, closing control, flexible multi-line height, no inherited text decoration, optional action, positioning above keyboard and no full-screen tap interception. Existing `AppMessage.*` calls preserved. Yellow debug overflow indicators in other widgets still require a Flutter runtime screenshot/log check.
3. **Categories:** A genuine parent/child browser resembling the supplied reference: compact category imagery on a rail, picture grid for real subcategories, primary category fallback with entry to products and an additional all-main-categories grid when child categories are absent, and local search. Uses `CategoryController`, `CategoryModel.parentId`, image URL, and the existing category route; does not invent subcategory data. Kept existing special-offers entry as a compact strip.
4. **Floating nav:** Removed the customer navigation shell's *outer* bottom Padding that left a visibly blank painted region. Navigation now overlays full-page content, while the end of Home, Categories, Profile, Cart and delivery lists has scrollable clearance (roughly 130dp). Delivery/admin bars were already rendered in Stack/Positioned and remain so. Preserved active icon/tab layout.
5. **Localization:** Added separate AR/EN help text specifying **unit barcode, not item number** and a message for incomplete barcode search.
6. **Tests:** Added `test/scanner_lookup_fallback_test.dart` for a product returned only by catalog listing, with barcode distinct from item code. Existing tests are unchanged.

## Backend issue still requiring verification

- Admin screenshot: the unit's barcode is `556644`. Customer code hits `GET /products?search=556644` and only accepts results with `product.units[].barcode == '556644'`.
- The server's general search currently appears not to include that unit barcode; there is **no documented exact-barcode endpoint** in the Flutter repository, so none was fabricated.
- Verify the live JSON response for `GET /products?search=556644` with the same customer access. It should contain the matching product with its `units` data. If not, extend the **existing** server search to include `units.barcode` via the actual ORM relation, with exact matching and proper indexing, or document a dedicated GET endpoint that returns product+matched unit. The latter would need agreement on route, auth, and response fields before wiring.
- If the unit's barcode is absent from customer API responses despite existing in admin, the backend serializer/repository also needs correction. Neither can be confirmed in this environment without a real backend response.

## Required on-device QA

Run in a new copy of the project:

```
flutter pub get
flutter analyze
flutter test
flutter run
```

Verify:

- `556644` manually: after the manual sheet closes it should search and open the matching product unit when included in retrieved product pages; also scan an actual physical barcode using the camera.
- A number that is only `unique_number`, not any unit barcode: **must not match**.
- A barcode with leading zeros: **must not lose zeros**.
- Product beyond the first 15 catalogue pages: requires indexed backend search; should show inconclusive result if the cap is hit.
- Messages: short/long, AR/EN, keyboard open, failure from scanner, dismiss button, no yellow `RenderFlex OVERFLOWED` marker.
- Categories: with subcategories, without subcategories, image present/missing, search, RTL/LTR, click to category products, click Offers.
- Floating nav: Home and categories long scroll, Cart totals and checkout button, customer Profile, Delivery home/history/profile, admin reports/profile. Ensure last actionable item is reachable and no opaque strip hides page content.

## Validation limitations

Flutter CLI/Dart SDK is unavailable in this runtime. No claim of `flutter analyze`, `flutter test`, emulator run, actual backend request, or signed AAB success is made for this new archive. Android/iOS signing files are excluded from distribution. User explicitly confirmed phone action and admin profile were working; they were not altered.
