import 'package:kafo_hypermarket/app/localization/lang.dart';
import 'package:get/get.dart';
import 'package:kafo_hypermarket/app/router/app_routes.dart';
import 'package:flutter/material.dart';

import '../../../core/services/session_events.dart';
import '../domain/repositories/auth_repository.dart';
import '../models/user_model.dart';

enum LoginMethod { email }

class AuthController extends GetxController {
  AuthController(this._repository);

  bool _sessionInitialized = false;
  bool _sessionInitializing = false;

  bool get sessionInitialized => _sessionInitialized;
  final AuthRepository _repository;

  UserModel? _user;
  bool _isLoading = false;
  String? _pendingRedirect;
  String consumePendingRedirect() {
    final path = _pendingRedirect;
    _pendingRedirect = null;
    return path ?? AppRoutes.home;
  }

  @override
  void onInit() {
    super.onInit();
    // The network layer reports an unrecoverable 401 through this hook.
    SessionEvents.onSessionExpired = handleSessionExpired;
  }

  @override
  void onClose() {
    if (SessionEvents.onSessionExpired == handleSessionExpired) {
      SessionEvents.onSessionExpired = null;
    }
    super.onClose();
  }

  /// Called when the stored session is dead (refresh failed / repeated 401).
  ///
  /// Storage was already cleared by the interceptor; this brings the in-memory
  /// auth state in line so the router guard stops treating the user as signed
  /// in, and drops every piece of user-scoped data.
  void handleSessionExpired() {
    _user = null;
    _pendingRedirect = null;
    SessionEvents.notifyUserDataCleared();
    update();
  }

  UserModel? get user => _user;
  bool get isLoading => _isLoading;
  bool get isLoggedIn => _user != null;
  bool get isAdmin => _user?.isAdmin ?? false;
  bool get isDelivery => _user?.isDelivery ?? false;
  String? get pendingRedirect => _pendingRedirect;

  /// Restore session from secure storage (non-blocking for guests).
  Future<void> initSession() async {
    if (_sessionInitialized || _sessionInitializing) {
      return;
    }

    _sessionInitializing = true;

    try {
      _user = await _repository.loadStoredUser();
      if (_user != null) {
        debugPrint('[AuthController] session restored for role=${_user!.role}');
      }
    } catch (error, stackTrace) {
      // Session restoration must never leave the router waiting on splash
      // forever if secure storage or the repository fails unexpectedly.
      // A failed restore is treated as an anonymous session for this launch;
      // the normal login flow remains available.
      debugPrint('[AuthController] session restore failed: $error');
      debugPrintStack(stackTrace: stackTrace);
      _user = null;
    } finally {
      _sessionInitialized = true;
      _sessionInitializing = false;
      update();
    }
  }

  void setPendingRedirect(String? path) {
    _pendingRedirect = path;
  }

  void clearPendingRedirect() {
    _pendingRedirect = null;
  }

  Future<String?> login({
    required String email,
    required String password,
  }) async {
    _setLoading(true);

    try {
      final response = await _repository.login(
        email: email,
        password: password,
      );

      if (response.isSuccess && response.data != null) {
        _user = response.data;
        update();
        return null;
      }

      return response.message;
    } catch (_) {
      return lang.t('login_error_retry');
    } finally {
      _setLoading(false);
    }
  }

  Future<String?> register({
    required String name,
    required String phone,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    _setLoading(true);

    try {
      final response = await _repository.register(
        name: name,
        phone: phone,
        email: email,
        password: password,
        passwordConfirmation: passwordConfirmation,
      );

      if (response.isSuccess && response.data != null) {
        _user = response.data;
        update();
        return null;
      }

      return response.message;
    } catch (_) {
      return lang.t('register_error_retry');
    } finally {
      _setLoading(false);
    }
  }

  Future<void> logout() async {
    try {
      await _repository.logout();
    } catch (error, stackTrace) {
      // Logout is still completed locally when the server is unavailable.
      debugPrint('[AuthController] remote logout failed: $error');
      debugPrintStack(stackTrace: stackTrace);
    } finally {
      _user = null;
      _pendingRedirect = null;
      // Never leave the previous user's cart/orders/addresses/favorites in
      // memory (or in local cache) for the next person on this device.
      SessionEvents.notifyUserDataCleared();
      update();
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    update();
  }
}
