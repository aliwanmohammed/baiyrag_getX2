import 'package:flutter/foundation.dart';

typedef SessionCallback = void Function();

/// Tiny, dependency-free event channel between the network layer, the auth
/// layer and the user-scoped controllers.
///
/// Why it exists:
///  * The Dio interceptor (core) must tell [AuthController] (feature) that the
///    session is gone, without importing the feature layer.
///  * Every controller that holds per-user data (cart, orders, favorites,
///    addresses, notifications, ...) must drop that data when the user logs
///    out or the session expires, so the next person who signs in on the same
///    device never sees the previous user's data.
class SessionEvents {
  SessionEvents._();

  /// Registered by `AuthController`. Invoked when the stored session can no
  /// longer be refreshed (401 after refresh, refresh failure, ...).
  static SessionCallback? onSessionExpired;

  static final List<SessionCallback> _userDataClearedListeners =
      <SessionCallback>[];

  /// Controllers call this from `onInit`, passing their `clearUserData`.
  static void addUserDataClearedListener(SessionCallback callback) {
    if (!_userDataClearedListeners.contains(callback)) {
      _userDataClearedListeners.add(callback);
    }
  }

  /// Controllers call this from `onClose`.
  static void removeUserDataClearedListener(SessionCallback callback) {
    _userDataClearedListeners.remove(callback);
  }

  /// Called by the network layer when the session expired for good.
  static void notifySessionExpired() {
    final callback = onSessionExpired;
    if (callback == null) return;
    try {
      callback();
    } catch (error, stackTrace) {
      debugPrint('[SessionEvents] session-expired handler failed: $error');
      debugPrintStack(stackTrace: stackTrace);
    }
  }

  /// Called by `AuthController` on logout / session expiry.
  static void notifyUserDataCleared() {
    // Iterate over a copy: listeners may unregister themselves while running.
    for (final callback
        in List<SessionCallback>.of(_userDataClearedListeners)) {
      try {
        callback();
      } catch (error, stackTrace) {
        debugPrint('[SessionEvents] clear-user-data listener failed: $error');
        debugPrintStack(stackTrace: stackTrace);
      }
    }
  }
}
