import 'package:kafo_hypermarket/app/localization/lang.dart';
import 'package:get/get.dart';

import '../domain/repositories/order_repository.dart';
import '../models/order_model.dart';
import '../../auth/controllers/auth_controller.dart';
import '../../../core/services/session_events.dart';
import '../../../core/design_system/components/feedback/app_error_message.dart';

class OrdersController extends GetxController {
  OrdersController(this._repository, this._auth);

  final OrderRepository _repository;
  final AuthController _auth;

  final List<OrderModel> _orders = [];
  List<OrderModel> get orders => _orders;

  bool _loading = false;
  bool get loading => _loading;

  bool _loadingMore = false;
  bool get loadingMore => _loadingMore;

  String? _error;
  String? get error => _error;

  int _currentPage = 1;
  bool _hasMore = true;
  int _requestGeneration = 0;
  bool get hasMore => _hasMore;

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

  /// Drops the signed-out user's orders. Bumping the generation makes any
  /// in-flight page request discard its result.
  void clearUserData() {
    _requestGeneration++;
    _orders.clear();
    _currentPage = 1;
    _hasMore = true;
    _loading = false;
    _loadingMore = false;
    _error = null;
    update();
  }

  Future<void> loadOrders({bool refresh = false}) async {
    if (_loading) return;

    final requestGeneration = ++_requestGeneration;

    if (refresh) {
      _currentPage = 1;
      _hasMore = true;
    }

    if (!_auth.isLoggedIn) return;

    _loading = true;
    _error = null;
    update();

    try {
      final response = await _repository.getOrders(page: 1);

      if (requestGeneration != _requestGeneration) return;

      if (response.isSuccess && response.data != null) {
        _orders.clear();
        _orders.addAll(response.data!.items);
        _hasMore = response.data!.meta.hasNext;
        _currentPage = _hasMore ? 2 : 1;
        _error = null;
      } else {
        _error = AppErrorMessage.from(
            message: response.message,
            statusCode: response.statusCode,
            fallback: lang.t('orders_load_error_retry'));
      }
    } catch (e) {
      _error = lang.t('orders_load_error_retry');
    } finally {
      _loading = false;
      update();
    }
  }

  Future<void> loadMore() async {
    if (!_hasMore || _loading || _loadingMore) return;

    if (!_auth.isLoggedIn) return;

    final requestGeneration = _requestGeneration;
    _loadingMore = true;
    update();

    try {
      final response = await _repository.getOrders(page: _currentPage);

      if (requestGeneration != _requestGeneration) return;

      if (response.isSuccess && response.data != null) {
        final newOrders = response.data!.items;

        final existingIds = _orders.map((e) => e.id).toSet();
        for (final order in newOrders) {
          if (!existingIds.contains(order.id)) {
            _orders.add(order);
          }
        }

        _hasMore = response.data!.meta.hasNext;
        if (_hasMore) {
          _currentPage++;
        }
      }
    } catch (e) {
      // Keep the existing list visible; the next loadMore can retry.
    } finally {
      _loadingMore = false;
      update();
    }
  }

  Future<void> reload() async {
    await loadOrders(refresh: true);
  }
}
