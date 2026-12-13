import 'package:kafo_hypermarket/core/design_system/tokens/app_visual_tokens.dart';
import 'package:kafo_hypermarket/app/localization/lang.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:kafo_hypermarket/core/design_system/tokens/app_spacing.dart';
import 'package:kafo_hypermarket/core/design_system/tokens/app_typography.dart';
import '../../../../core/design_system/components/app_icon.dart';
import '../../../../core/design_system/components/feedback/app_loading.dart';
import '../../../../core/controllers/app_actions_controller.dart';
import '../../../../core/design_system/components/app_call_button.dart';
import '../../../../core/widgets/app_message.dart';
import '../../models/delivery_order_model.dart';
import '../../controllers/delivery_controller.dart';

part 'delivery_order_details_widgets.dart';

class DeliveryOrderDetailsSheet extends StatefulWidget {
  final DeliveryOrderModel order;

  const DeliveryOrderDetailsSheet({
    super.key,
    required this.order,
  });

  static void show(
    BuildContext context,
    DeliveryOrderModel order,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppMaterialColors.transparent,
      builder: (_) => DeliveryOrderDetailsSheet(
        order: order,
      ),
    );
  }

  @override
  State<DeliveryOrderDetailsSheet> createState() =>
      _DeliveryOrderDetailsSheetState();
}

class _DeliveryOrderDetailsSheetState extends State<DeliveryOrderDetailsSheet> {
  bool _isClaiming = false;
  bool _isDelivering = false;

  @override
  Widget build(BuildContext context) {
    return GetBuilder<DeliveryController>(builder: (_) => _buildGetX0(context));
  }

  Widget _buildGetX0(BuildContext context) {
    final controller = Get.find<DeliveryController>();
    final colorScheme = Theme.of(context).colorScheme;

    final isAvailableOrder = controller.availableOrders.any(
      (order) => order.id == widget.order.id,
    );

    final currentOrder = controller.orders.firstWhere(
      (order) => order.id == widget.order.id,
      orElse: () => controller.selectedOrder?.id == widget.order.id
          ? controller.selectedOrder!
          : widget.order,
    );

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppVisualRadii.n24),
        ),
      ),
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.9,
      ),
      child: Column(
        children: [
          SizedBox(height: 12),

          // Drag handle
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: colorScheme.outlineVariant,
              borderRadius: BorderRadius.circular(AppVisualRadii.n2),
            ),
          ),

          SizedBox(height: AppSpacing.md),

          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildOrderHeader(
                    currentOrder,
                    colorScheme,
                  ),
                  SizedBox(height: AppSpacing.xl),
                  _SectionTitle(
                    lang.t('customer'),
                  ),
                  _InfoRow(
                    icon: Icons.person_outline,
                    title: currentOrder.customerName,
                  ),
                  if (currentOrder.customerPhone.isNotEmpty)
                    _buildPhoneRow(
                      currentOrder.customerPhone,
                      colorScheme,
                    ),
                  SizedBox(height: AppSpacing.xl),
                  _buildAddressSection(
                    currentOrder,
                    colorScheme,
                  ),
                  if (currentOrder.notes != null &&
                      currentOrder.notes!.trim().isNotEmpty) ...[
                    SizedBox(height: AppSpacing.xl),
                    _SectionTitle(
                      lang.t('notes'),
                    ),
                    _buildNotes(
                      currentOrder.notes!,
                      colorScheme,
                    ),
                  ],
                  SizedBox(height: AppSpacing.xl),
                  _buildPaymentSection(
                    currentOrder,
                    colorScheme,
                  ),
                  SizedBox(height: AppSpacing.xl),
                  _SectionTitle(
                    lang.t(
                        'products_count', {'count': currentOrder.items.length}),
                  ),
                  ...currentOrder.items.map(
                    (item) => _buildOrderItem(item, colorScheme),
                  ),
                  SizedBox(height: 40),
                ],
              ),
            ),
          ),

          _buildBottomAction(
            controller: controller,
            order: currentOrder,
            isAvailableOrder: isAvailableOrder,
            colorScheme: colorScheme,
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // Header
  // ===========================================================================

  Widget _buildOrderHeader(
    DeliveryOrderModel order,
    ColorScheme colorScheme,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            lang.t('order_number_dynamic', {'number': order.orderNumber}),
            style: AppTypography.titleLarge.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        SizedBox(width: AppSpacing.md),
        _StatusBadge(
          status: order.status,
        ),
      ],
    );
  }

  // ===========================================================================
  // Phone
  // ===========================================================================

  Widget _buildPhoneRow(
    String phone,
    ColorScheme colorScheme,
  ) {
    return Row(
      children: [
        Expanded(
          child: _InfoRow(
            icon: Icons.phone_outlined,
            title: phone,
            isPhone: true,
          ),
        ),
        IconButton(
          tooltip: lang.t('copy_number'),
          onPressed: () async {
            final ok = await Get.find<AppActionsController>().copyText(phone);
            if (!mounted) return;
            if (ok) AppMessage.success(context, lang.t('number_copied'));
          },
          icon: AppIcon(
            Icons.copy,
            size: AppIconSize.small,
            color: colorScheme.onSurfaceVariant,
          ),
        ),
        AppCallButton(phone: phone),
      ],
    );
  }

  // ===========================================================================
  // Address
  // ===========================================================================

  Widget _buildAddressSection(
    DeliveryOrderModel order,
    ColorScheme colorScheme,
  ) {
    final location = order.location;

    final hasCoordinates =
        location?.latitude != null && location?.longitude != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionTitle(
          lang.t('delivery_address'),
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppIcon(
              Icons.location_on_outlined,
              color: colorScheme.onSurfaceVariant,
            ),
            SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                order.address.isEmpty ? lang.t('no_address') : order.address,
                style: AppTypography.bodyMedium,
              ),
            ),
            Column(
              children: [
                IconButton(
                  tooltip: lang.t('copy_address'),
                  onPressed: order.address.isEmpty
                      ? null
                      : () async {
                          final ok = await Get.find<AppActionsController>()
                              .copyText(order.address);
                          if (!mounted) return;
                          if (ok) {
                            AppMessage.success(
                                context, lang.t('address_copied'));
                          }
                        },
                  icon: AppIcon(
                    Icons.copy,
                    size: AppIconSize.small,
                    color: colorScheme.onSurfaceVariant,
                  ),
                  constraints: BoxConstraints(),
                  padding: EdgeInsets.only(
                    bottom: 8,
                  ),
                ),
                if (hasCoordinates || order.address.isNotEmpty)
                  IconButton(
                    tooltip: lang.t('open_maps'),
                    onPressed: () => _openMap(
                      latitude: location?.latitude,
                      longitude: location?.longitude,
                      address: order.address,
                    ),
                    icon: AppIcon(
                      Icons.map,
                      size: AppIconSize.small,
                      color: colorScheme.primary,
                    ),
                    constraints: BoxConstraints(),
                    padding: EdgeInsets.zero,
                  ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _openMap({
    double? latitude,
    double? longitude,
    String? address,
  }) async {
    final success = await Get.find<AppActionsController>().openMap(
      latitude: latitude,
      longitude: longitude,
      address: address,
    );

    if (!mounted) return;

    if (!success) {
      AppMessage.error(
        context,
        lang.t('maps_open_error'),
      );
    }
  }

  // ===========================================================================
  // Notes
  // ===========================================================================

  Widget _buildNotes(
    String notes,
    ColorScheme colorScheme,
  ) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppMaterialColors.orangeShade50,
        borderRadius: BorderRadius.circular(AppVisualRadii.n8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppIcon(
            Icons.info_outline,
            color: AppMaterialColors.orangeShade700,
            size: AppIconSize.small,
          ),
          SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              notes,
              style: AppTypography.bodyMedium.copyWith(
                color: AppMaterialColors.orangeShade900,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // Payment
  // ===========================================================================

  Widget _buildPaymentSection(
    DeliveryOrderModel order,
    ColorScheme colorScheme,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionTitle(
          'الدفع (${order.paymentMethod})',
        ),
        _PriceRow(
          lang.t('subtotal'),
          order.subtotal,
        ),
        _PriceRow(
          lang.t('delivery_fee'),
          order.deliveryFee,
        ),
        if (order.discount > 0)
          _PriceRow(
            lang.t('discount'),
            -order.discount,
            isDiscount: true,
          ),
        if (order.couponDiscount > 0)
          _PriceRow(
            lang.t('coupon_discount'),
            -order.couponDiscount,
            isDiscount: true,
          ),
        Divider(
          height: 24,
        ),
        _PriceRow(
          lang.t('total'),
          order.total,
          isTotal: true,
        ),
        SizedBox(height: AppSpacing.md),
        Row(
          children: [
            Text(
              lang.t('payment_status_colon'),
              style: AppTypography.bodyMedium,
            ),
            Text(
              _paymentStatusLabel(
                order.paymentStatus,
              ),
              style: AppTypography.bodyMedium.copyWith(
                fontWeight: FontWeight.bold,
                color: _paymentStatusColor(
                  order.paymentStatus,
                  colorScheme,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  String _paymentStatusLabel(
    String status,
  ) {
    switch (status) {
      case 'paid':
        return lang.t('paid');

      case 'pending':
        return lang.t('unpaid');

      case 'failed':
        return lang.t('payment_failed');

      default:
        return status.isEmpty ? lang.t('not_specified') : status;
    }
  }

  Color _paymentStatusColor(
    String status,
    ColorScheme colorScheme,
  ) {
    switch (status) {
      case 'paid':
        return AppMaterialColors.greenShade700;

      case 'failed':
        return colorScheme.error;

      case 'pending':
      default:
        return AppMaterialColors.orangeShade700;
    }
  }

  // ===========================================================================
  // Items
  // ===========================================================================

  Widget _buildOrderItem(
    DeliveryOrderItemModel item,
    ColorScheme colorScheme,
  ) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: AppSpacing.md,
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(AppVisualRadii.n8),
            ),
            alignment: Alignment.center,
            child: Text(
              '${item.quantity}x',
              style: AppTypography.labelLarge.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.product?.displayName ?? lang.t('product'),
                  style: AppTypography.bodyMedium.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (item.unit != null)
                  Text(
                    item.unit!.displayName,
                    style: AppTypography.bodySmall.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
          if (item.isGift)
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: 4,
              ),
              decoration: BoxDecoration(
                color: AppMaterialColors.pinkShade50,
                borderRadius: BorderRadius.circular(
                  12,
                ),
              ),
              child: Text(
                lang.t('gift'),
                style: AppTypography.labelSmall.copyWith(
                  color: AppMaterialColors.pink,
                ),
              ),
            )
          else
            Text(
              '${item.total.toStringAsFixed(2)} ر.س',
              style: AppTypography.bodyMedium,
            ),
        ],
      ),
    );
  }

  // ===========================================================================
  // Bottom Action
  // ===========================================================================

  Widget _buildBottomAction({
    required DeliveryController controller,
    required DeliveryOrderModel order,
    required bool isAvailableOrder,
    required ColorScheme colorScheme,
  }) {
    // Available order → claim it.
    if (isAvailableOrder) {
      return _buildClaimAction(
        order: order,
        colorScheme: colorScheme,
      );
    }

    // Assigned order → deliver it.
    if (order.status == 'shipped') {
      return _buildDeliverAction(
        order: order,
        colorScheme: colorScheme,
      );
    }

    // Delivered / cancelled / other final states.
    return SizedBox.shrink();
  }

  // ===========================================================================
  // Claim button
  // ===========================================================================

  Widget _buildClaimAction({
    required DeliveryOrderModel order,
    required ColorScheme colorScheme,
  }) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg,
        MediaQuery.of(context).padding.bottom + AppSpacing.lg,
      ),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: AppMaterialColors.black.withValues(
              alpha: 0.05,
            ),
            blurRadius: 10,
            offset: Offset(0, -5),
          ),
        ],
      ),
      child: SizedBox(
        width: double.infinity,
        child: FilledButton(
          onPressed: _isClaiming
              ? null
              : () => _claimOrder(
                    order,
                  ),
          style: FilledButton.styleFrom(
            padding: EdgeInsets.symmetric(
              vertical: AppSpacing.lg,
            ),
            backgroundColor: colorScheme.primary,
            foregroundColor: colorScheme.onPrimary,
          ),
          child: _isClaiming
              ? AppLoading(
                  type: AppLoadingType.bars,
                  size: 24,
                  color: colorScheme.onPrimary,
                )
              : Text(
                  lang.t('receive_order'),
                  style: AppTypography.titleMedium.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
        ),
      ),
    );
  }

  // ===========================================================================
  // Deliver button
  // ===========================================================================

  Widget _buildDeliverAction({
    required DeliveryOrderModel order,
    required ColorScheme colorScheme,
  }) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg,
        MediaQuery.of(context).padding.bottom + AppSpacing.lg,
      ),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: AppMaterialColors.black.withValues(
              alpha: 0.05,
            ),
            blurRadius: 10,
            offset: Offset(0, -5),
          ),
        ],
      ),
      child: SizedBox(
        width: double.infinity,
        child: FilledButton.icon(
          onPressed: _isDelivering
              ? null
              : () => _deliverOrder(
                    order,
                  ),
          icon: _isDelivering
              ? SizedBox.shrink()
              : AppIcon(
                  Icons.check_circle_outline,
                  color: AppMaterialColors.white,
                ),
          style: FilledButton.styleFrom(
            padding: EdgeInsets.symmetric(
              vertical: AppSpacing.lg,
            ),
            backgroundColor: AppMaterialColors.greenShade700,
            foregroundColor: AppMaterialColors.white,
          ),
          label: _isDelivering
              ? AppLoading(
                  type: AppLoadingType.bars,
                  size: 24,
                  color: AppMaterialColors.white,
                )
              : Text(
                  lang.t('delivered'),
                  style: AppTypography.titleMedium.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
        ),
      ),
    );
  }

  // ===========================================================================
  // Claim
  // ===========================================================================

  Future<void> _claimOrder(
    DeliveryOrderModel order,
  ) async {
    if (_isClaiming) return;

    setState(() {
      _isClaiming = true;
    });

    final controller = Get.find<DeliveryController>();

    final error = await controller.claimOrder(
      order.id,
    );

    if (!mounted) return;

    setState(() {
      _isClaiming = false;
    });

    if (error != null) {
      AppMessage.error(
        context,
        error,
      );

      return;
    }

    AppMessage.success(
      context,
      lang.t('order_claimed_success'),
    );

    Navigator.of(context).pop();
  }

  // ===========================================================================
  // Deliver
  // ===========================================================================

  Future<void> _deliverOrder(
    DeliveryOrderModel order,
  ) async {
    if (_isDelivering) return;

    setState(() {
      _isDelivering = true;
    });

    final controller = Get.find<DeliveryController>();

    final error = await controller.updateOrderStatus(
      order.id,
      status: 'delivered',
      paymentStatus: 'paid',
    );

    if (!mounted) return;

    setState(() {
      _isDelivering = false;
    });

    if (error != null) {
      AppMessage.error(
        context,
        error,
      );

      return;
    }

    AppMessage.success(
      context,
      lang.t('order_delivered_success'),
    );

    Navigator.of(context).pop();
  }
}

// =============================================================================
// Status Badge
// =============================================================================

// =============================================================================
// Section Title
// =============================================================================

// =============================================================================
// Info Row
// =============================================================================

// =============================================================================
// Price Row
// =============================================================================
