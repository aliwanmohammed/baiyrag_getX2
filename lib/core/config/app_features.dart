import 'package:flutter/foundation.dart';

/// Feature switches that depend on backend readiness.
///
/// Flip a switch here (one line) instead of hunting through screens.
class AppFeatures {
  AppFeatures._();

  /// Loyalty points / customer wallet.
  ///
  /// The real API is not connected yet. Until then the points screen runs on a
  /// LOCAL MOCK repository, enabled only in debug builds so fake numbers can
  /// never reach customers. Release builds keep showing the "coming soon"
  /// state.
  ///
  /// When the backend is ready:
  ///  1. implement `ApiPointsRepository` (same `PointsRepository` interface),
  ///  2. register it in `app_bindings.dart`,
  ///  3. set [pointsApiReady] to true.
  static const bool pointsApiReady = false;
  static const bool pointsUseMockData = kDebugMode;

  /// Debug only: show the points screen with the mock data even when nobody
  /// is logged in (useful while the backend/database is down and login is
  /// impossible). Set to false to review the guest ("log in") state.
  static const bool pointsPreviewWithoutLogin = kDebugMode;

  static const bool pointsAvailable = pointsApiReady || pointsUseMockData;
}
