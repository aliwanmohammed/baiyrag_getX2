// Extracted UI components from product_details_sheet.dart.
part of 'product_details_sheet.dart';

class _UnitsSection extends StatelessWidget {
  final List<ProductUnitModel> units;
  final int selectedIndex;
  final ValueChanged<int> onSelect;

  const _UnitsSection({
    required this.units,
    required this.selectedIndex,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            AppIcon(
              Icons.layers_outlined,
              size: AppIconSize.small,
              color: AppColors.primary,
            ),
            SizedBox(width: AppSpacing.xs),
            Text(lang.t('select_unit'), style: AppTypography.titleSmall),
            SizedBox(width: 8),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(AppRadius.chip),
              ),
              child: Text('${units.length}', style: AppTypography.badge),
            ),
          ],
        ),
        SizedBox(height: 12),
        ...List.generate(units.length, (i) {
          final unit = units[i];
          final offer = unit.offer;
          final price = unit.finalPrice > 0 ? unit.finalPrice : unit.price;
          final oldPrice =
              unit.originalPrice > price ? unit.originalPrice : null;

          return _UnitCard(
            unit: unit,
            price: price,
            oldPrice: oldPrice,
            promoOffer: offer,
            isSelected: selectedIndex == i,
            onTap: () => onSelect(i),
          );
        }),
      ],
    );
  }
}

class _UnitCard extends StatelessWidget {
  final ProductUnitModel unit;
  final double price;
  final double? oldPrice;
  final ProductUnitOfferModel? promoOffer;
  final bool isSelected;
  final VoidCallback onTap;

  const _UnitCard({
    required this.unit,
    required this.price,
    required this.oldPrice,
    this.promoOffer,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final hasDiscount = oldPrice != null && oldPrice! > price;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: Duration(milliseconds: 180),
        margin: EdgeInsets.only(bottom: AppSpacing.sm),
        padding: EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primaryExtraLight
              : AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppMaterialColors.transparent,
            width: 1.5,
          ),
        ),
        child: Column(
          children: [
            Row(
              children: [
                AnimatedContainer(
                  duration: Duration(milliseconds: 150),
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isSelected ? AppColors.primary : AppColors.outline,
                      width: 2,
                    ),
                    color: isSelected ? AppColors.primary : AppMaterialColors.transparent,
                  ),
                  child: isSelected
                      ? AppIcon(Icons.check_rounded,
                          size: AppIconSize.small, color: AppMaterialColors.white)
                      : null,
                ),
                SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              unit.unitName,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.titleSmall.copyWith(
                                color: isSelected
                                    ? AppColors.primaryDark
                                    : Theme.of(context).colorScheme.onSurface,
                              ),
                            ),
                          ),
                          if (promoOffer != null) ...[
                            SizedBox(width: 6),
                            Container(
                              padding: EdgeInsets.symmetric(
                                  horizontal: 4, vertical: 1),
                              decoration: BoxDecoration(
                                color: promoOffer!.isGift
                                    ? Theme.of(context).colorScheme.tertiary
                                    : Theme.of(context).colorScheme.error,
                                borderRadius: BorderRadius.circular(AppVisualRadii.n2),
                              ),
                              child: Text(
                                promoOffer!.isPercentage
                                    ? lang.t('discount')
                                    : promoOffer!.isGift
                                        ? lang.t('gift')
                                        : lang.t('special_offer'),
                                style: AppTypography.caption.copyWith(
                                  color: promoOffer!.isGift
                                      ? Theme.of(context).colorScheme.onTertiary
                                      : Theme.of(context).colorScheme.onError,
                                  fontSize: AppVisualFontSizes.n9,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      if (unit.quantity > 1) ...[
                        SizedBox(height: 2),
                        Text('${unit.quantity}',
                            style: AppTypography.bodySmall),
                      ],
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    if (hasDiscount)
                      Text(
                        '${oldPrice!.toStringAsFixed(2)} ر.ي',
                        style: AppTypography.caption.copyWith(
                          decoration: TextDecoration.lineThrough,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    Text(
                      '${price.toStringAsFixed(2)} ر.ي',
                      style: AppTypography.priceMedium.copyWith(
                        color: isSelected
                            ? AppColors.primaryDark
                            : AppColors.price,
                        fontSize: AppVisualFontSizes.n17,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            if (promoOffer?.isGift == true &&
                promoOffer!.giftProductName.isNotEmpty) ...[
              SizedBox(height: AppSpacing.sm),
              Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.tertiaryContainer,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.card_giftcard_rounded,
                      size: 17,
                      color: Theme.of(context).colorScheme.onTertiaryContainer,
                    ),
                    SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: Text(
                        'هدية: ${promoOffer!.giftProductName}'
                        '${promoOffer!.giftUnitName.isNotEmpty ? ' (${promoOffer!.giftUnitName})' : ''}'
                        '${promoOffer!.giftQuantity > 0 ? ' × ${promoOffer!.giftQuantity}' : ''}',
                        style: AppTypography.bodySmall.copyWith(
                          color:
                              Theme.of(context).colorScheme.onTertiaryContainer,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _UnitsLoadingState extends StatelessWidget {
  const _UnitsLoadingState();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: List.generate(
        2,
        (_) => Container(
          margin: EdgeInsets.only(bottom: AppSpacing.sm),
          height: 62,
          decoration: BoxDecoration(
            color: AppColors.surfaceVariant,
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
        ),
      ),
    );
  }
}

class _UnitsErrorState extends StatelessWidget {
  final String error;
  const _UnitsErrorState({required this.error});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.errorLight,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.error.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          AppIcon(Icons.error_outline_rounded,
              color: AppColors.error, size: AppIconSize.medium),
          SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              error.isNotEmpty ? error : lang.t('product_load_error'),
              style: AppTypography.bodySmall.copyWith(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
  }
}

class _NoUnitsWarning extends StatelessWidget {
  const _NoUnitsWarning();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.warningLight,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.warning.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          AppIcon(Icons.info_outline_rounded,
              color: AppColors.warning, size: AppIconSize.medium),
          SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              lang.t('no_units_product'),
              style: AppTypography.bodySmall.copyWith(color: AppColors.warning),
            ),
          ),
        ],
      ),
    );
  }
}

