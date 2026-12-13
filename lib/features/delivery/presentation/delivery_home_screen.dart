import 'package:kafo_hypermarket/core/design_system/tokens/app_layout.dart';
import 'package:kafo_hypermarket/core/design_system/tokens/app_visual_tokens.dart';
import 'package:kafo_hypermarket/core/widgets/app_message.dart';
import 'package:kafo_hypermarket/app/localization/lang.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:kafo_hypermarket/core/design_system/tokens/app_spacing.dart';
import 'package:kafo_hypermarket/core/design_system/tokens/app_typography.dart';
import '../../../core/design_system/components/app_button.dart';
import '../../../core/design_system/components/app_icon.dart';
import '../../../core/design_system/components/feedback/app_empty_state.dart';
import '../../../core/design_system/components/feedback/app_error_state.dart';
import '../../../core/design_system/components/feedback/app_loading.dart';
import '../../../core/design_system/patterns/app_responsive.dart';
import '../../auth/controllers/auth_controller.dart';
import '../models/delivery_order_model.dart';
import '../controllers/delivery_controller.dart';
import 'widgets/delivery_order_details_sheet.dart';

part 'delivery_home_widgets.dart';

class DeliveryHomeScreen extends StatefulWidget {
  const DeliveryHomeScreen({super.key});

  @override
  State<DeliveryHomeScreen> createState() => _DeliveryHomeScreenState();
}

class _DeliveryHomeScreenState extends State<DeliveryHomeScreen>
    with WidgetsBindingObserver {
  static const Duration _autoRefreshInterval = Duration(seconds: 60);

  Timer? _refreshTimer;

  bool _isRefreshing = false;
  bool _initialSnapshotReady = false;

  Set<String> _knownAvailableOrderIds = <String>{};
  Map<String, String> _knownOrderStatuses = <String, String>{};

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addObserver(this);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      _initialLoad();

      _refreshTimer = Timer.periodic(
        _autoRefreshInterval,
        (_) => _autoRefresh(),
      );
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _refreshTimer?.cancel();
    super.dispose();
  }

  // ===========================================================================
  // App lifecycle
  // ===========================================================================

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _refreshOnResume();
    }
  }

  // ===========================================================================
  // Initial load
  // ===========================================================================

  Future<void> _initialLoad() async {
    if (!mounted) return;

    final controller = Get.find<DeliveryController>();

    await controller.reload();

    if (!mounted) return;

    _createInitialSnapshot(controller);
  }

  // ===========================================================================
  // Automatic refresh
  // ===========================================================================

  Future<void> _autoRefresh() async {
    if (!mounted || _isRefreshing) return;

    await _refreshAndDetectChanges(
      showRefreshIndicator: false,
    );
  }

  // ===========================================================================
  // Refresh when returning to app
  // ===========================================================================

  Future<void> _refreshOnResume() async {
    if (!mounted || _isRefreshing) return;

    await _refreshAndDetectChanges(
      showRefreshIndicator: false,
    );
  }

  // ===========================================================================
  // Pull to refresh
  // ===========================================================================

  Future<void> _manualRefresh() async {
    await _refreshAndDetectChanges(
      showRefreshIndicator: true,
    );
  }

  // ===========================================================================
  // Central refresh
  // ===========================================================================

  Future<void> _refreshAndDetectChanges({
    required bool showRefreshIndicator,
  }) async {
    if (!mounted || _isRefreshing) return;

    _isRefreshing = true;

    try {
      final controller = Get.find<DeliveryController>();

      final oldAvailableIds = Set<String>.from(
        _knownAvailableOrderIds,
      );

      final oldStatuses = Map<String, String>.from(
        _knownOrderStatuses,
      );

      await controller.reload();

      if (!mounted) return;

      final newAvailableOrders = controller.availableOrders;

      final newAvailableIds = newAvailableOrders
          .map((order) => order.id)
          .where((id) => id.isNotEmpty)
          .toSet();

      final newOrders = newAvailableOrders.where(
        (order) => order.id.isNotEmpty && !oldAvailableIds.contains(order.id),
      );

      final statusChanges = <DeliveryOrderModel>[];

      for (final order in controller.orders) {
        final previousStatus = oldStatuses[order.id];

        if (previousStatus != null && previousStatus != order.status) {
          statusChanges.add(order);
        }
      }

      _knownAvailableOrderIds = newAvailableIds;

      _knownOrderStatuses = {
        for (final order in controller.orders)
          if (order.id.isNotEmpty) order.id: order.status,
      };

      if (!_initialSnapshotReady) {
        _initialSnapshotReady = true;
        return;
      }

      // -----------------------------------------------------------------------
      // New available orders
      // -----------------------------------------------------------------------

      final newOrdersList = newOrders.toList();

      if (newOrdersList.isNotEmpty) {
        _showNotification(
          title: lang.t('new_order'),
          message: newOrdersList.length == 1
              ? lang.t('new_order_available')
              : lang.t('new_orders_available'),
          icon: Icons.delivery_dining,
        );
      }

      // -----------------------------------------------------------------------
      // Existing order status changed
      // -----------------------------------------------------------------------

      if (statusChanges.isNotEmpty && newOrdersList.isEmpty) {
        final changedOrder = statusChanges.first;

        _showNotification(
          title: lang.t('order_updated'),
          message:
              'تم تحديث حالة الطلب #${changedOrder.orderNumber} إلى ${_statusLabel(changedOrder.status)}',
          icon: Icons.sync,
        );
      }
    } finally {
      _isRefreshing = false;
    }
  }

  // ===========================================================================
  // Initial snapshot
  // ===========================================================================

  void _createInitialSnapshot(DeliveryController controller) {
    _knownAvailableOrderIds = controller.availableOrders
        .map((order) => order.id)
        .where((id) => id.isNotEmpty)
        .toSet();

    _knownOrderStatuses = {
      for (final order in controller.orders)
        if (order.id.isNotEmpty) order.id: order.status,
    };

    _initialSnapshotReady = true;
  }

  // ===========================================================================
  // Notification
  // ===========================================================================

  void _showNotification({
    required String title,
    required String message,
    required IconData icon,
  }) {
    if (!mounted) return;
    AppMessage.info(context, '$title\n$message');
  }

  String _statusLabel(String status) {
    switch (status) {
      case 'pending':
        return lang.t('pending');

      case 'confirmed':
        return lang.t('confirmed_status');

      case 'processing':
        return lang.t('processing');

      case 'shipped':
        return lang.t('out_for_delivery');

      case 'delivered':
        return lang.t('delivered');

      case 'cancelled':
        return lang.t('cancelled');

      default:
        return status.isEmpty ? lang.t('unspecified') : status;
    }
  }

  // ===========================================================================
  // Build
  // ===========================================================================

  @override
  Widget build(BuildContext context) {
    return GetBuilder<AuthController>(
        builder: (_) => GetBuilder<DeliveryController>(
            builder: (_) => _buildGetX0(context)));
  }

  Widget _buildGetX0(BuildContext context) {
    final user = Get.find<AuthController>().user;
    final controller = Get.find<DeliveryController>();
    final colorScheme = Theme.of(context).colorScheme;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: colorScheme.surface,
        body: SafeArea(
          child: Column(
            children: [
              _Header(
                userName: user?.name ?? lang.t('driver'),
                activeOrdersCount: controller.activeOrders.length,
              ),
              Material(
                color: colorScheme.surface,
                child: TabBar(
                  tabs: [
                    Tab(text: lang.t('available_orders')),
                    Tab(text: lang.t('orders')),
                  ],
                ),
              ),
              Expanded(
                child: AppConstrainedContent(
                  child: controller.isLoading &&
                          controller.availableOrders.isEmpty &&
                          controller.orders.isEmpty
                      ? Center(child: AppLoading())
                      : TabBarView(
                          children: [
                            _buildAvailableOrders(
                              controller,
                            ),
                            _buildMyOrders(
                              controller,
                            ),
                          ],
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ===========================================================================
  // Available orders
  // ===========================================================================

  Widget _buildAvailableOrders(
    DeliveryController controller,
  ) {
    if (controller.error != null && controller.availableOrders.isEmpty) {
      return AppErrorState(
        message: controller.error!,
        onRetry: _manualRefresh,
      );
    }

    if (controller.availableOrders.isEmpty) {
      return RefreshIndicator(
        onRefresh: _manualRefresh,
        child: ListView(
          physics: AlwaysScrollableScrollPhysics(),
          children: [
            SizedBox(height: 160),
            AppEmptyState(
              title: lang.t('no_available_orders'),
              icon: Icons.list_alt,
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _manualRefresh,
      child: ListView.builder(
        physics: AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppLayout.floatingNavClearance),
        itemCount: controller.availableOrders.length,
        itemBuilder: (context, index) {
          return _AvailableOrderCard(
            order: controller.availableOrders[index],
          );
        },
      ),
    );
  }

  // ===========================================================================
  // My active orders
  // ===========================================================================

  Widget _buildMyOrders(
    DeliveryController controller,
  ) {
    if (controller.error != null && controller.activeOrders.isEmpty) {
      return AppErrorState(
        message: controller.error!,
        onRetry: _manualRefresh,
      );
    }

    if (controller.activeOrders.isEmpty) {
      return RefreshIndicator(
        onRefresh: _manualRefresh,
        child: ListView(
          physics: AlwaysScrollableScrollPhysics(),
          children: [
            SizedBox(height: 160),
            AppEmptyState(
              title: lang.t('no_active_deliveries'),
              icon: Icons.delivery_dining,
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _manualRefresh,
      child: ListView.builder(
        physics: AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppLayout.floatingNavClearance),
        itemCount: controller.activeOrders.length,
        itemBuilder: (context, index) {
          return _MyOrderCard(
            order: controller.activeOrders[index],
          );
        },
      ),
    );
  }
}

// =============================================================================
// Header
// =============================================================================

// =============================================================================
// Available Order Card
// =============================================================================

// =============================================================================
// My Order Card
// =============================================================================

// =============================================================================
// Status Badge
// =============================================================================
