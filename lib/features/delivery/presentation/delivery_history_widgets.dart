// Extracted UI components from delivery_history_screen.dart.
part of 'delivery_history_screen.dart';

class _SummaryItem extends StatelessWidget {
  final String label;
  final String value;

  const _SummaryItem(
    this.label,
    this.value,
  );

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      children: [
        Text(
          value,
          style: AppTypography.titleMedium.copyWith(
            fontWeight: FontWeight.bold,
            color: colorScheme.primary,
          ),
        ),
        SizedBox(height: 4),
        Text(
          label,
          style: AppTypography.bodySmall.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _HistoryTile extends StatelessWidget {
  final DeliveryOrderModel order;

  const _HistoryTile({
    required this.order,
  });

  @override
  Widget build(BuildContext context) {
    final isDelivered = order.status == 'delivered';
    final colorScheme = Theme.of(context).colorScheme;

    final badgeColor = isDelivered ? AppMaterialColors.greenShade700 : colorScheme.error;

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppVisualRadii.n16),
        side: BorderSide(
          color: colorScheme.outlineVariant,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppVisualRadii.n16),
        onTap: () => _showOrderDetails(
          context,
        ),
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '#${order.orderNumber}',
                      style: AppTypography.titleMedium.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: badgeColor.withValues(
                        alpha: 0.1,
                      ),
                      borderRadius: BorderRadius.circular(AppVisualRadii.n20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AppIcon(
                          isDelivered
                              ? Icons.check_circle_outline
                              : Icons.cancel_outlined,
                          size: AppIconSize.small,
                          color: badgeColor,
                        ),
                        SizedBox(width: 4),
                        Text(
                          isDelivered
                              ? lang.t('delivered')
                              : lang.t('cancelled'),
                          style: AppTypography.labelSmall.copyWith(
                            color: badgeColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: AppSpacing.md),
              if (order.customerName.isNotEmpty)
                Row(
                  children: [
                    AppIcon(
                      Icons.person_outline,
                      size: AppIconSize.medium,
                      color: colorScheme.onSurfaceVariant,
                    ),
                    SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        order.customerName,
                        style: AppTypography.bodyMedium.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              if (order.customerName.isNotEmpty)
                SizedBox(height: AppSpacing.sm),
              if (order.address.isNotEmpty)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppIcon(
                      Icons.location_on_outlined,
                      size: AppIconSize.medium,
                      color: colorScheme.onSurfaceVariant,
                    ),
                    SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        order.address,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.bodySmall.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              SizedBox(height: AppSpacing.md),
              Divider(height: 1),
              SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        AppIcon(
                          Icons.access_time_rounded,
                          size: AppIconSize.small,
                          color: colorScheme.onSurfaceVariant,
                        ),
                        SizedBox(width: AppSpacing.xs),
                        Flexible(
                          child: Text(
                            order.createdAt ?? '—',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.labelSmall.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '${order.total.toStringAsFixed(0)} ر.ي',
                    style: AppTypography.titleMedium.copyWith(
                      fontWeight: FontWeight.bold,
                      color: colorScheme.primary,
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

  void _showOrderDetails(BuildContext context) {
    DeliveryOrderDetailsSheet.show(
      context,
      order,
    );
  }
}

