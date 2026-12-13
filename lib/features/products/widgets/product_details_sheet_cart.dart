// Extracted UI components from product_details_sheet.dart.
part of 'product_details_sheet.dart';

class _BottomBar extends StatelessWidget {
  final ProductUnitModel selectedUnit;
  final double price;
  final double? oldPrice;
  final int quantity;
  final bool isLoading;
  final VoidCallback onIncrease;
  final VoidCallback onDecrease;
  final VoidCallback onAddToCart;

  const _BottomBar({
    required this.selectedUnit,
    required this.price,
    this.oldPrice,
    required this.quantity,
    required this.isLoading,
    required this.onIncrease,
    required this.onDecrease,
    required this.onAddToCart,
  });

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    final isInCart = quantity > 0;
    final effectiveQuantity = quantity > 0 ? quantity : 1;

    return Container(
      padding: EdgeInsetsDirectional.fromSTEB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.lg,
        bottomPadding + AppSpacing.md,
      ),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: AppMaterialColors.black.withValues(alpha: 0.07),
            blurRadius: 20,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: Row(
        children: [
          _QuantitySelector(
            quantity: quantity,
            onIncrease: onIncrease,
            onDecrease: onDecrease,
          ),
          SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (oldPrice != null && oldPrice! > price)
                  Text(
                    '${(oldPrice! * effectiveQuantity).toStringAsFixed(2)} ر.ي',
                    style: AppTypography.caption.copyWith(
                      decoration: TextDecoration.lineThrough,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                Text(
                  '${(price * effectiveQuantity).toStringAsFixed(2)} ر.ي',
                  style: AppTypography.priceLarge,
                ),
                Text(
                  selectedUnit.unitName,
                  style: AppTypography.caption,
                ),
              ],
            ),
          ),
          SizedBox(width: AppSpacing.sm),
          SizedBox(
            height: 48,
            child: FilledButton.icon(
              onPressed: isLoading ? null : onAddToCart,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppMaterialColors.white,
                disabledBackgroundColor:
                    AppColors.primary.withValues(alpha: 0.5),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(
                    AppRadius.md,
                  ),
                ),
                padding: EdgeInsets.symmetric(
                  horizontal: 18,
                ),
              ),
              icon: isLoading
                  ? AppLoading(
                      type: AppLoadingType.bars,
                      size: 18,
                      color: AppMaterialColors.white,
                    )
                  : AppIcon(
                      isInCart
                          ? Icons.check_rounded
                          : Icons.shopping_cart_outlined,
                      size: AppIconSize.medium,
                    ),
              label: Text(
                isLoading
                    ? lang.t('updating_cart')
                    : isInCart
                        ? lang.t('cart_updated')
                        : lang.t('add_to_cart'),
                style: AppTypography.button,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuantitySelector extends StatelessWidget {
  final int quantity;
  final VoidCallback onIncrease;
  final VoidCallback onDecrease;

  const _QuantitySelector({
    required this.quantity,
    required this.onIncrease,
    required this.onDecrease,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(
          color: AppColors.border,
        ),
        borderRadius: BorderRadius.circular(
          AppRadius.md,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _QtyButton(
            icon: Icons.add_rounded,
            onTap: onIncrease,
          ),
          SizedBox(
            width: 36,
            child: Center(
              child: Text(
                '$quantity',
                style: AppTypography.titleSmall,
              ),
            ),
          ),
          _QtyButton(
            icon: Icons.remove_rounded,
            onTap: quantity > 0 ? onDecrease : null,
          ),
        ],
      ),
    );
  }
}

class _QtyButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;

  const _QtyButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: Padding(
        padding: EdgeInsets.all(10),
        child: AppIcon(
          icon,
          size: AppIconSize.small,
          color: onTap != null
              ? AppColors.primary
              : Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _UnavailableBottomBar extends StatelessWidget {
  const _UnavailableBottomBar();

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).padding.bottom;
    return Container(
      padding: EdgeInsetsDirectional.fromSTEB(AppSpacing.lg, AppSpacing.md,
          AppSpacing.lg, bottomPadding + AppSpacing.md),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: AppMaterialColors.black.withValues(alpha: 0.06),
            blurRadius: 16,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AppIcon(Icons.block_rounded,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              size: AppIconSize.small),
          SizedBox(width: AppSpacing.xs),
          Text(
            lang.t('product_unavailable_purchase'),
            style: AppTypography.bodyMedium.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

