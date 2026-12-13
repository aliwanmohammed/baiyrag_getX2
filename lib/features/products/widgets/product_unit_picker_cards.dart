// Extracted UI components from product_unit_picker_sheet.dart.
part of 'product_unit_picker_sheet.dart';

class _ProductPickerCard extends StatefulWidget {
  final ProductModel product;
  final bool isSelected;
  final List<ProductUnitModel> selectedUnits;
  final ValueChanged<ProductUnitModel> onToggleUnit;

  const _ProductPickerCard({
    required this.product,
    required this.isSelected,
    required this.selectedUnits,
    required this.onToggleUnit,
  });

  @override
  State<_ProductPickerCard> createState() => _ProductPickerCardState();
}

class _ProductPickerCardState extends State<_ProductPickerCard> {
  bool _expanded = false;

  @override
  void initState() {
    super.initState();

    // If one of its units is already selected,
    // open it automatically.
    _expanded = widget.isSelected;
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final units = product.units.cast<ProductUnitModel>();

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: AppRadius.lgRadius,
        border: Border.all(
          color: widget.isSelected
              ? AppColors.primary.withValues(alpha: .5)
              : AppColors.borderLight,
        ),
      ),
      child: Column(
        children: [
          InkWell(
            borderRadius: AppRadius.lgRadius,
            onTap: () {
              setState(() {
                _expanded = !_expanded;
              });
            },
            child: Padding(
              padding: AppSpacing.cardSmall,
              child: Row(
                children: [
                  _ProductImage(image: product.image),
                  AppSpacing.h12,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          product.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.labelLarge,
                        ),
                        AppSpacing.v8,
                        Text(
                          lang.t(
                              'available_units_count', {'count': units.length}),
                          style: AppTypography.labelSmall.copyWith(
                            color: widget.isSelected
                                ? AppColors.primary
                                : AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  AnimatedRotation(
                    turns: _expanded ? .5 : 0,
                    duration: Duration(milliseconds: 200),
                    child: AppIcon(Icons.keyboard_arrow_down_rounded,
                        size: AppIconSize.medium),
                  ),
                ],
              ),
            ),
          ),
          AnimatedCrossFade(
            duration: Duration(milliseconds: 200),
            crossFadeState: _expanded
                ? CrossFadeState.showFirst
                : CrossFadeState.showSecond,
            firstChild: Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.md),
              child: Column(
                children: [
                  Divider(height: 1),
                  AppSpacing.v8,
                  ...units.map(
                    (unit) => _UnitOption(
                      unit: unit,
                      selected: widget.selectedUnits.any(
                        (selected) => selected.id == unit.id,
                      ),
                      onTap: () {
                        widget.onToggleUnit(unit);
                        setState(() {});
                      },
                    ),
                  ),
                ],
              ),
            ),
            secondChild: SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}

class _UnitOption extends StatelessWidget {
  final ProductUnitModel unit;
  final bool selected;
  final VoidCallback onTap;

  const _UnitOption({
    required this.unit,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: AppRadius.mdRadius,
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: AppSpacing.xs + AppSpacing.xs / 2),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 10),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.primary.withValues(alpha: .07)
              : AppColors.surfaceVariant,
          borderRadius: AppRadius.mdRadius,
          border: Border.all(
            color: selected ? AppColors.primary : AppMaterialColors.transparent,
          ),
        ),
        child: Row(
          children: [
            AnimatedContainer(
              duration: Duration(milliseconds: 150),
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: selected ? AppColors.primary : AppMaterialColors.transparent,
                border: Border.all(
                  color: selected ? AppColors.primary : AppColors.outline,
                  width: 2,
                ),
              ),
              child: selected
                  ? AppIcon(Icons.check_rounded,
                      size: AppIconSize.small, color: AppMaterialColors.white)
                  : null,
            ),
            AppSpacing.h12,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    unit.unitName,
                    style: AppTypography.titleSmall.copyWith(
                      color: selected ? AppColors.primary : null,
                    ),
                  ),
                  if (unit.quantity > 0)
                    Text(
                      lang.t('quantity_value', {'quantity': unit.quantity}),
                      style: AppTypography.bodySmall,
                    ),
                ],
              ),
            ),
            Text(
              '${unit.price.toStringAsFixed(0)} ر.ي',
              style: AppTypography.titleSmall.copyWith(
                color: selected ? AppColors.primary : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProductImage extends StatelessWidget {
  final String image;

  const _ProductImage({required this.image});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 62,
      height: 62,
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: AppRadius.lgRadius,
      ),
      clipBehavior: Clip.antiAlias,
      child: image.isEmpty
          ? AppIcon(Icons.inventory_2_outlined,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              size: AppIconSize.large)
          : AppCachedImage(imageUrl: image, fit: BoxFit.contain),
    );
  }
}

