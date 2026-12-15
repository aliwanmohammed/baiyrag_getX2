import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import '../../../core/config/app_features.dart';
import '../../../core/services/session_events.dart';
import '../../auth/controllers/auth_controller.dart';
import '../domain/repositories/points_repository.dart';
import '../models/points_models.dart';

/// Read-only state for the points / wallet screen.
///
/// Future money operations (redeem, top-up, transfer) must go through the
/// server with an idempotency key; this controller only displays results.
class PointsController extends GetxController {
  PointsController(
    this._repository,
    this._auth, {
    bool? previewWithoutLogin,
  }) : _previewWithoutLogin =
            previewWithoutLogin ?? AppFeatures.pointsPreviewWithoutLogin;

  final PointsRepository _repository;
  final AuthController _auth;
  final bool _previewWithoutLogin;

  PointsSummary? _summary;
  List<PointsTransaction> _transactions = [];
  bool _loading = false;
  String? _error;

  /// Bumped on logout so a response that arrives later is ignored.
  int _epoch = 0;

  PointsSummary? get summary => _summary;
  List<PointsTransaction> get transactions => _transactions;
  bool get isLoading => _loading;
  String? get error => _error;
  bool get hasData => _summary != null;

  @override
  void onInit() {
    super.onInit();
    SessionEvents.addUserDataClearedListener(clearUserData);
  }

  @override
  void onClose() {
    SessionEvents.removeUserDataClearedListener(clearUserData);
    super.onClose();
  }

  /// Loads summary + recent ledger. Safe to call repeatedly (pull-to-refresh).
  Future<void> load() async {
    if ((!_auth.isLoggedIn && !_previewWithoutLogin) || _loading) return;

    final epoch = _epoch;
    _loading = true;
    _error = null;
    update();

    try {
      final results = await Future.wait([
        _repository.getSummary(),
        _repository.getTransactions(),
      ]);

      // Logged out while the request was in flight.
      if (epoch != _epoch) return;

      final summaryResponse = results[0];
      final transactionsResponse = results[1];

      if (summaryResponse.isSuccess && summaryResponse.data != null) {
        _summary = summaryResponse.data as PointsSummary;
        _transactions = transactionsResponse.isSuccess &&
                transactionsResponse.data != null
            ? List<PointsTransaction>.from(
                transactionsResponse.data as List<PointsTransaction>,
              )
            : <PointsTransaction>[];
      } else {
        _error = summaryResponse.message;
      }
    } catch (error, stackTrace) {
      debugPrint('[PointsController] load failed: $error');
      debugPrintStack(stackTrace: stackTrace);
      if (epoch == _epoch) _error = 'error';
    } finally {
      if (epoch == _epoch) {
        _loading = false;
        update();
      }
    }
  }

  /// Drops the signed-out user's wallet data.
  void clearUserData() {
    _epoch++;
    _summary = null;
    _transactions = [];
    _loading = false;
    _error = null;
    update();
  }
}
