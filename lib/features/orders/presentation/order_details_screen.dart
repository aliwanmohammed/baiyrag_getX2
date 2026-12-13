import 'package:kafo_hypermarket/core/design_system/tokens/app_visual_tokens.dart';
import 'package:kafo_hypermarket/app/localization/lang.dart';
import 'package:kafo_hypermarket/core/widgets/app_page_header.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:kafo_hypermarket/core/design_system/tokens/app_colors.dart';
import 'package:kafo_hypermarket/core/design_system/tokens/app_spacing.dart';
import 'package:kafo_hypermarket/core/design_system/tokens/app_radius.dart';
import 'package:kafo_hypermarket/core/design_system/tokens/app_typography.dart';
import '../../../core/design_system/patterns/app_responsive.dart';
import '../models/order_model.dart';
import '../models/order_status.dart';
// unused
import '../utils/payment_method_text.dart';
import '../widgets/order_progress.dart';
import '../controllers/orders_controller.dart';

class OrderDetailsScreen extends StatefulWidget {
  final OrderModel order;

  const OrderDetailsScreen({
    super.key,
    required this.order,
  });

  @override
  State<OrderDetailsScreen> createState() => _OrderDetailsScreenState();
}

class _OrderDetailsScreenState extends State<OrderDetailsScreen> {
  late OrderModel _order;

  @override
  void initState() {
    super.initState();
    _order = widget.order;
  }

  Future<void> _refresh() async {
    final controller = Get.find<OrdersController>();
    await controller.reload();

    if (!mounted) return;

    OrderModel? updated;
    for (final item in controller.orders) {
      if (item.id == _order.id || item.orderNumber == _order.orderNumber) {
        updated = item;
        break;
      }
    }

    if (updated != null) {
      setState(() => _order = updated!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: AppPageHeader(
        title: lang.t('order_details'),
      ),
      body: SafeArea(
        child: AppConstrainedContent(
          child: RefreshIndicator(
            onRefresh: _refresh,
            color: colorScheme.primary,
            child: ListView(
              physics: AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.all(AppSpacing.md),
              children: [
                // ================================================================
                // معلومات الطلب الأساسية
                // ================================================================
                Container(
                  decoration: BoxDecoration(
                    color: colorScheme.surface,
                    borderRadius: BorderRadius.circular(AppRadius.card),
                    border: Border.all(color: colorScheme.outlineVariant),
                  ),
                  child: ListTile(
                    contentPadding: EdgeInsets.symmetric(
                        horizontal: AppSpacing.md, vertical: AppSpacing.xs),
                    title: Text(
                      _order.orderNumber,
                      style: AppTypography.titleMedium
                          .copyWith(fontWeight: FontWeight.bold),
                    ),
                    subtitle:
                        Text(_order.createdAt, style: AppTypography.bodyMedium),
                    trailing: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: _order.statusEnum.color.withValues(
                          alpha: .15,
                        ),
                        borderRadius: BorderRadius.circular(AppRadius.xxl),
                      ),
                      child: Text(
                        _order.statusEnum.label,
                        style: AppTypography.labelLarge.copyWith(
                          color: _order.statusEnum.color,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),

                SizedBox(height: AppSpacing.xl),

                // ================================================================
                // حالة الطلب
                // ================================================================
                Text(
                  lang.t('order_status'),
                  style: AppTypography.titleMedium
                      .copyWith(fontWeight: FontWeight.bold),
                ),

                SizedBox(height: AppSpacing.md),

                OrderProgress(
                  status: _order.status,
                ),

                SizedBox(height: AppSpacing.xl),

                // ================================================================
                // معلومات الطلب
                // ================================================================
                Container(
                  decoration: BoxDecoration(
                    color: colorScheme.surface,
                    borderRadius: BorderRadius.circular(AppRadius.card),
                    border: Border.all(color: colorScheme.outlineVariant),
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(AppSpacing.md),
                    child: Column(
                      children: [
                        _infoRow(
                          lang.t('order_number'),
                          _order.orderNumber,
                          colorScheme,
                        ),
                        _infoRow(
                          lang.t('payment_method'),
                          paymentMethodText(_order.paymentMethod),
                          colorScheme,
                        ),
                        _infoRow(
                          lang.t('payment_status'),
                          _order.paymentStatus.toLowerCase() == 'pending'
                              ? lang.t('pending')
                              : _order.paymentStatus,
                          colorScheme,
                        ),
                        _infoRow(
                          lang.t('address'),
                          _order.location.address,
                          colorScheme,
                        ),
                        if (_order.notes != null &&
                            _order.notes!.trim().isNotEmpty)
                          _infoRow(
                            lang.t('notes'),
                            _order.notes!,
                            colorScheme,
                          ),
                      ],
                    ),
                  ),
                ),

                SizedBox(height: AppSpacing.xl),

                // ================================================================
                // المنتجات
                // ================================================================
                Text(
                  lang.t('products'),
                  style: AppTypography.titleMedium
                      .copyWith(fontWeight: FontWeight.bold),
                ),

                SizedBox(height: AppSpacing.sm),

                ..._order.items.map(
                  (item) => Padding(
                    padding: EdgeInsets.only(bottom: AppSpacing.sm),
                    child: Container(
                      decoration: BoxDecoration(
                        color: colorScheme.surface,
                        borderRadius: BorderRadius.circular(AppRadius.card),
                        border: Border.all(color: colorScheme.outlineVariant),
                      ),
                      child: ListTile(
                        contentPadding: EdgeInsets.all(AppSpacing.sm),
                        leading: CircleAvatar(
                          backgroundColor: item.isGift
                              ? AppColors.success.withValues(alpha: 0.1)
                              : colorScheme.surfaceContainerHighest,
                          child: Icon(
                            item.isGift
                                ? Icons.card_giftcard
                                : Icons.shopping_bag_outlined,
                            color: item.isGift
                                ? AppColors.success
                                : colorScheme.onSurfaceVariant,
                          ),
                        ),
                        title: Row(
                          children: [
                            Expanded(
                              child: Text(
                                item.product?.nameAr ??
                                    lang.t('product_unavailable'),
                                style: AppTypography.bodyLarge,
                              ),
                            ),
                            if (item.isGift)
                              Container(
                                padding: EdgeInsets.symmetric(
                                    horizontal: 6, vertical: 2),
                                margin: EdgeInsetsDirectional.only(
                                    start: AppSpacing.xs),
                                decoration: BoxDecoration(
                                  color: AppColors.success,
                                  borderRadius:
                                      BorderRadius.circular(AppRadius.sm),
                                ),
                                child: Text(
                                  lang.t('gift'),
                                  style: AppTypography.labelSmall
                                      .copyWith(color: AppMaterialColors.white),
                                ),
                              ),
                          ],
                        ),
                        subtitle: Padding(
                          padding: EdgeInsets.only(top: AppSpacing.xs),
                          child: Text(
                            '${item.unit?.unitName ?? lang.t('unknown')} • ${item.price} ر.ي',
                            style: AppTypography.bodyMedium,
                          ),
                        ),
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              '× ${item.quantity}',
                              style: AppTypography.bodyMedium
                                  .copyWith(fontWeight: FontWeight.bold),
                            ),
                            SizedBox(height: 2),
                            Text(
                              '${item.total} ر.ي',
                              style: AppTypography.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                SizedBox(height: AppSpacing.lg),

                // ================================================================
                // ملخص الأسعار
                // ================================================================
                Container(
                  decoration: BoxDecoration(
                    color: colorScheme.surface,
                    borderRadius: BorderRadius.circular(AppRadius.card),
                    border: Border.all(color: colorScheme.outlineVariant),
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(AppSpacing.md),
                    child: Column(
                      children: [
                        // المجموع قبل الخصم
                        _priceRow(
                          lang.t('subtotal'),
                          _order.subtotal,
                        ),

                        // رسوم التوصيل
                        _priceRow(
                          lang.t('delivery_fee'),
                          _order.deliveryFee,
                        ),

                        // الخصم العام
                        if (_order.discount > 0)
                          _priceRow(
                            lang.t('discount'),
                            -_order.discount,
                            color: AppColors.success,
                          ),

                        // خصم الكوبون
                        if (_order.couponDiscount > 0)
                          _priceRow(
                            lang.t('coupon_discount'),
                            -_order.couponDiscount,
                            color: AppColors.success,
                          ),

                        Padding(
                          padding:
                              EdgeInsets.symmetric(vertical: AppSpacing.sm),
                          child: Divider(),
                        ),

                        // الإجمالي النهائي القادم من Backend
                        _priceRow(
                          lang.t('total'),
                          _order.total,
                          bold: true,
                        ),
                      ],
                    ),
                  ),
                ),

                SizedBox(height: AppSpacing.xxl),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ==========================================================================
  // معلومات
  // ==========================================================================

  Widget _infoRow(
    String title,
    String value,
    ColorScheme colorScheme,
  ) {
    return Padding(
      padding: EdgeInsets.symmetric(
        vertical: 6,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(
              title,
              style: AppTypography.bodyMedium.copyWith(
                fontWeight: FontWeight.bold,
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: AppTypography.bodyMedium
                  .copyWith(color: colorScheme.onSurface),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================================================
  // الأسعار
  // ==========================================================================

  Widget _priceRow(
    String title,
    double value, {
    bool bold = false,
    Color? color,
  }) {
    final style = AppTypography.bodyMedium.copyWith(
      fontWeight: bold ? FontWeight.bold : FontWeight.normal,
      color: color,
    );

    return Padding(
      padding: EdgeInsets.symmetric(
        vertical: 6,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: style,
          ),
          Text(
            '${value.toStringAsFixed(2)} ر.ي',
            style: style,
          ),
        ],
      ),
    );
  }
}
