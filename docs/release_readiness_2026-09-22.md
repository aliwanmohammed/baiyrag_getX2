# BHM Release Readiness — 2026-09-22

## Completed in source
- Added INTERNET permission to the main Android manifest.
- Replaced Android release debug-signing fallback with a real keystore configuration that requires `android/key.properties`.
- Added `android/key.properties.example` and ignored local signing credentials/keystores.
- Added an iOS `Podfile` targeting iOS 15 and wired Flutter's standard pod helper.
- Removed the Delivery Earnings demo screen, navigation tab, route, and localization key.
- Reworked the Splash screen into a dark-emerald/gold animated launch experience.
- Added shared motion tokens, button haptics, and reusable animated skeleton primitives.

## Still requires the developer environment
- Android: create the private upload keystore and `android/key.properties` locally.
- iOS: run `flutter pub get`, `pod install`, open `ios/Runner.xcworkspace` on macOS/Xcode, select a Team, and test on the iPhone 13 Pro Max.
- Analytics/Crash reporting: connect a Firebase project with FlutterFire (`flutterfire configure`) and enable Analytics + Crashlytics. No Firebase project credentials were present in the supplied source, so no fake configuration was added.
- Release + Backend: build the signed release on the developer machine and exercise the real backend flows.
