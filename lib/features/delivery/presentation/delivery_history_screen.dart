import 'package:kafo_hypermarket/core/design_system/tokens/app_layout.dart';
import 'package:kafo_hypermarket/core/design_system/tokens/app_visual_tokens.dart';
import 'package:kafo_hypermarket/core/widgets/app_message.dart';
import 'package:kafo_hypermarket/app/localization/lang.dart';
import 'dart:async';

import 'package:kafo_hypermarket/core/widgets/app_page_header.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:kafo_hypermarket/core/design_system/tokens/app_spacing.dart';
import 'package:kafo_hypermarket/core/design_system/tokens/app_typography.dart';
import '../../../core/design_system/components/app_icon.dart';
import '../../../core/design_system/components/feedback/app_empty_state.dart';
import '../../../core/design_system/components/feedback/app_error_state.dart';
import '../../../core/design_system/components/feedback/app_loading.dart';
import '../../../core/design_system/patterns/app_responsive.dart';
import '../models/delivery_order_model.dart';
import '../controllers/delivery_controller.dart';
import 'widgets/delivery_order_details_sheet.dart';

part 'delivery_history_widgets.dart';

class DeliveryHistoryScreen extends StatefulWidget {
  const DeliveryHistoryScreen({super.key});

  @override
  State<DeliveryHistoryScreen> createState() => _DeliveryHistoryScreenState();
}

class _DeliveryHistoryScreenState extends State<DeliveryHistoryScreen>
    with WidgetsBindingObserver {
  static const Duration _autoRefreshInterval = Duration(seconds: 60);

  Timer? _refreshTimer;

  bool _isRefreshing = false;
  bool _initialSnapshotReady = false;

  Map<String, String> _knownStatuses = <String, String>{};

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
  // Lifecycle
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

    if (controller.orders.isEmpty && !controller.isLoading) {
      await controller.loadOrders();
    }

    if (!mounted) return;

    _createSnapshot(controller);
  }

  // ===========================================================================
  // Automatic refresh
  // ===========================================================================

  Future<void> _autoRefresh() async {
    if (!mounted || _isRefreshing) return;

    await _refresh();
  }

  // ===========================================================================
  // Resume
  // ===========================================================================

  Future<void> _refreshOnResume() async {
    if (!mounted || _isRefreshing) return;

    await _refresh();
  }

  // ===========================================================================
  // Pull to refresh
  // ===========================================================================

  Future<void> _manualRefresh() async {
    await _refresh();
  }

  // ===========================================================================
  // Refresh
  // ===========================================================================

  Future<void> _refresh() async {
    if (!mounted || _isRefreshing) return;

    _isRefreshing = true;

    try {
      final controller = Get.find<DeliveryController>();

      final oldStatuses = Map<String, String>.from(
        _knownStatuses,
      );

      await controller.reload();

      if (!mounted) return;

      final changedOrders = <DeliveryOrderModel>[];

      for (final order in controller.orders) {
        final oldStatus = oldStatuses[order.id];

        if (oldStatus != null && oldStatus != order.status) {
          changedOrders.add(order);
        }
      }

      _createSnapshot(controller);

      if (!_initialSnapshotReady) {
        _initialSnapshotReady = true;
        return;
      }

      if (changedOrders.isNotEmpty) {
        final order = changedOrders.first;

        _showNotification(
          lang.t('order_updated'),
          'تم تحديث حالة الطلب #${order.orderNumber} إلى ${_statusLabel(order.status)}',
        );
      }
    } finally {
      _isRefreshing = false;
    }
  }

  // ===========================================================================
  // Snapshot
  // ===========================================================================

  void _createSnapshot(DeliveryController controller) {
    _knownStatuses = {
      for (final order in controller.orders)
        if (order.id.isNotEmpty) order.id: order.status,
    };

    _initialSnapshotReady = true;
  }

  // ===========================================================================
  // Notification
  // ===========================================================================

  void _showNotification(String title, String message) {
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
    return GetBuilder<DeliveryController>(builder: (_) => _buildGetX0(context));
  }

  Widget _buildGetX0(BuildContext context) {
    final controller = Get.find<DeliveryController>();
    final colorScheme = Theme.of(context).colorScheme;

    final history = controller.orders
        .where(
          (o) => o.status == 'delivered' || o.status == 'cancelled',
        )
        .toList();

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: AppPageHeader(
        title: lang.t('delivery_history'),
        showBack: false,
      ),
      body: AppConstrainedContent(
        child: controller.isLoading && controller.orders.isEmpty
            ? Center(child: AppLoading())
            : controller.error != null && controller.orders.isEmpty
                ? AppErrorState(
                    message: controller.error!,
                    onRetry: _manualRefresh,
                  )
                : RefreshIndicator(
                    onRefresh: _manualRefresh,
                    child: Column(
                      children: [
                        Container(
                          margin: EdgeInsets.all(AppSpacing.md),
                          padding: EdgeInsets.all(AppSpacing.lg),
                          decoration: BoxDecoration(
                            color: colorScheme.primary.withValues(
                              alpha: 0.08,
                            ),
                            borderRadius:
                                BorderRadius.circular(AppVisualRadii.n16),
                            border: Border.all(
                              color: colorScheme.primary.withValues(alpha: 0.2),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              _SummaryItem(
                                lang.t('total_orders'),
                                '${history.length}',
                              ),
                              _SummaryItem(
                                lang.t('delivered_feminine'),
                                '${history.where((o) => o.status == 'delivered').length}',
                              ),
                              _SummaryItem(
                                lang.t('cancelled_feminine'),
                                '${history.where((o) => o.status == 'cancelled').length}',
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: history.isEmpty
                              ? ListView(
                                  physics: AlwaysScrollableScrollPhysics(),
                                  children: [
                                    SizedBox(height: 160),
                                    AppEmptyState(
                                      title: lang.t('no_delivery_history'),
                                      icon: Icons.history,
                                    ),
                                  ],
                                )
                              : ListView.separated(
                                  physics: AlwaysScrollableScrollPhysics(),
                                  padding: const EdgeInsets.fromLTRB(
                                      AppSpacing.md, 0, AppSpacing.md, AppLayout.floatingNavClearance),
                                  itemCount: history.length,
                                  separatorBuilder: (_, __) =>
                                      SizedBox(height: AppSpacing.sm),
                                  itemBuilder: (_, i) {
                                    return _HistoryTile(
                                      order: history[i],
                                    );
                                  },
                                ),
                        ),
                      ],
                    ),
                  ),
      ),
    );
  }
}

// =============================================================================
// Summary
// =============================================================================

// =============================================================================
// History Tile
// =============================================================================
