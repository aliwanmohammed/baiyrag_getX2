// Extracted UI components from delivery_home_screen.dart.
part of 'delivery_home_screen.dart';

class _Header extends StatelessWidget {
  final String userName;
  final int activeOrdersCount;

  const _Header({
    required this.userName,
    required this.activeOrdersCount,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: EdgeInsets.fromLTRB(20, 20, 20, 18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            colorScheme.primary,
            colorScheme.primary.withValues(alpha: 0.8),
          ],
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
        ),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: colorScheme.onPrimary.withValues(alpha: 0.24),
            child: AppIcon(
              Icons.delivery_dining,
              color: colorScheme.onPrimary,
              size: AppIconSize.large,
            ),
          ),
          SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  lang.t('hello_user', {'name': userName}),
                  style: AppTypography.titleMedium.copyWith(
                    color: colorScheme.onPrimary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  lang.t('delivery_driver'),
                  style: AppTypography.labelMedium.copyWith(
                    color: colorScheme.onPrimary.withValues(alpha: 0.7),
                  ),
                ),
              ],
            ),
          ),
          if (activeOrdersCount > 0)
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: 6,
              ),
              decoration: BoxDecoration(
                color: colorScheme.onPrimary.withValues(alpha: 0.24),
                borderRadius: BorderRadius.circular(AppVisualRadii.n20),
              ),
              child: Text(
                lang.t('orders_count', {'count': activeOrdersCount}),
                style: AppTypography.labelMedium.copyWith(
                  color: colorScheme.onPrimary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _AvailableOrderCard extends StatelessWidget {
  final DeliveryOrderModel order;

  const _AvailableOrderCard({
    required this.order,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      margin: EdgeInsets.only(bottom: AppSpacing.lg),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppVisualRadii.n16),
        side: BorderSide(color: colorScheme.outlineVariant),
      ),
      elevation: 0,
      child: InkWell(
        onTap: () {
          DeliveryOrderDetailsSheet.show(
            context,
            order,
          );
        },
        borderRadius: BorderRadius.circular(AppVisualRadii.n16),
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    lang.t(
                        'order_number_dynamic', {'number': order.orderNumber}),
                    style: AppTypography.titleMedium.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '${order.total.toStringAsFixed(0)} ر.ي',
                    style: AppTypography.titleMedium.copyWith(
                      color: colorScheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  AppIcon(
                    Icons.person_outline,
                    size: AppIconSize.small,
                    color: colorScheme.onSurfaceVariant,
                  ),
                  SizedBox(width: AppSpacing.sm),
                  Text(
                    order.customerName,
                    style: AppTypography.bodyMedium,
                  ),
                ],
              ),
              SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  AppIcon(
                    Icons.location_on_outlined,
                    size: AppIconSize.small,
                    color: colorScheme.onSurfaceVariant,
                  ),
                  SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      order.address,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.bodySmall.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  AppIcon(
                    Icons.shopping_bag_outlined,
                    size: AppIconSize.small,
                    color: colorScheme.onSurfaceVariant,
                  ),
                  SizedBox(width: AppSpacing.sm),
                  Text(
                    lang.t('products_count', {'count': order.items.length}),
                    style: AppTypography.bodyMedium,
                  ),
                  Spacer(),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(AppVisualRadii.n8),
                    ),
                    child: Text(
                      order.paymentMethod,
                      style: AppTypography.labelSmall,
                    ),
                  ),
                ],
              ),
              SizedBox(height: AppSpacing.lg),
              SizedBox(
                width: double.infinity,
                child: AppButton(
                  variant: AppButtonVariant.secondary,
                  onPressed: () {
                    DeliveryOrderDetailsSheet.show(
                      context,
                      order,
                    );
                  },
                  text: lang.t('view_details_and_receive'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MyOrderCard extends StatelessWidget {
  final DeliveryOrderModel order;

  const _MyOrderCard({
    required this.order,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      margin: EdgeInsets.only(bottom: AppSpacing.lg),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppVisualRadii.n16),
        side: BorderSide(color: colorScheme.outlineVariant),
      ),
      elevation: 0,
      child: InkWell(
        onTap: () {
          DeliveryOrderDetailsSheet.show(
            context,
            order,
          );
        },
        borderRadius: BorderRadius.circular(AppVisualRadii.n16),
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    lang.t(
                        'order_number_dynamic', {'number': order.orderNumber}),
                    style: AppTypography.titleMedium.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  _StatusBadge(
                    status: order.status,
                  ),
                ],
              ),
              SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  AppIcon(
                    Icons.person_outline,
                    size: AppIconSize.small,
                    color: colorScheme.onSurfaceVariant,
                  ),
                  SizedBox(width: AppSpacing.sm),
                  Text(
                    order.customerName,
                    style: AppTypography.bodyMedium,
                  ),
                ],
              ),
              SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  AppIcon(
                    Icons.location_on_outlined,
                    size: AppIconSize.small,
                    color: colorScheme.onSurfaceVariant,
                  ),
                  SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      order.address,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.bodySmall.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final String status;

  const _StatusBadge({
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: _backgroundColor(status, context),
        borderRadius: BorderRadius.circular(AppVisualRadii.n8),
      ),
      child: Text(
        _label(status),
        style: AppTypography.labelSmall.copyWith(
          color: _foregroundColor(status, context),
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  String _label(String value) {
    switch (value) {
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
        return value.isEmpty ? lang.t('unspecified') : value;
    }
  }

  Color _backgroundColor(String value, BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    switch (value) {
      case 'pending':
      case 'confirmed':
      case 'processing':
        return AppMaterialColors.orange.withValues(alpha: 0.1);
      case 'shipped':
        return colorScheme.primary.withValues(alpha: 0.1);
      case 'delivered':
        return AppMaterialColors.green.withValues(alpha: 0.1);
      case 'cancelled':
        return colorScheme.error.withValues(alpha: 0.1);
      default:
        return colorScheme.surfaceContainerHighest;
    }
  }

  Color _foregroundColor(String value, BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    switch (value) {
      case 'pending':
      case 'confirmed':
      case 'processing':
        return AppMaterialColors.orangeShade700;
      case 'shipped':
        return colorScheme.primary;
      case 'delivered':
        return AppMaterialColors.greenShade700;
      case 'cancelled':
        return colorScheme.error;
      default:
        return colorScheme.onSurfaceVariant;
    }
  }
}

