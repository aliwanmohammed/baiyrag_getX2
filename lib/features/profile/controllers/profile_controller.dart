import 'package:get/get.dart';

import '../../address/controllers/address_controller.dart';
import '../../favorites/controllers/favorites_controller.dart';
import '../../orders/controllers/orders_controller.dart';

/// Coordinates profile-page data without changing any feature/API contracts.
///
/// Orders, addresses, and favorites remain owned by their existing controllers;
/// this controller only decides when the profile screen should ask them to load.
class ProfileController extends GetxController {
  bool _isRefreshing = false;

  bool get isRefreshing => _isRefreshing;

  @override
  void onReady() {
    super.onReady();
    loadIfNeeded();
  }

  void loadIfNeeded() {
    final orders = Get.find<OrdersController>();
    final addresses = Get.find<AddressController>();

    if (orders.orders.isEmpty) {
      orders.loadOrders();
    }

    if (addresses.addresses.isEmpty) {
      addresses.loadAddresses();
    }
  }

  @override
  Future<void> refresh() async {
    if (_isRefreshing) return;
    _isRefreshing = true;
    update();

    try {
      await Future.wait([
        Get.find<OrdersController>().loadOrders(refresh: true),
        Get.find<AddressController>().loadAddresses(),
        Get.find<FavoritesController>().loadFromServer(),
      ]);
    } finally {
      _isRefreshing = false;
      update();
    }
  }
}
