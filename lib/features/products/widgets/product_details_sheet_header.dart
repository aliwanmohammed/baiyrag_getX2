// Extracted UI components from product_details_sheet.dart.
part of 'product_details_sheet.dart';

class _DragHandle extends StatelessWidget {
  const _DragHandle();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: 10, bottom: 4),
      child: Center(
        child: Container(
          width: 40,
          height: 4,
          decoration: BoxDecoration(
            color: AppColors.outline,
            borderRadius: BorderRadius.circular(AppVisualRadii.n2),
          ),
        ),
      ),
    );
  }
}

class _ImageSection extends StatelessWidget {
  final String productId;

  final List<String> images;
  final bool isFavorite;
  final int currentIndex;
  final PageController pageController;
  final ValueChanged<int> onPageChanged;
  final VoidCallback onClose;
  final VoidCallback onFavoriteToggle;

  const _ImageSection({
    required this.images,
    required this.productId,
    required this.isFavorite,
    required this.currentIndex,
    required this.pageController,
    required this.onPageChanged,
    required this.onClose,
    required this.onFavoriteToggle,
  });

  @override
  Widget build(BuildContext context) {
    final hasImages = images.isNotEmpty;

    return SizedBox(
      height: 260,
      child: Stack(
        children: [
          // ── الصورة / المعرض ──────────────────────────────────────────
          if (hasImages)
            PageView.builder(
              controller: pageController,
              onPageChanged: onPageChanged,
              itemCount: images.length,
              itemBuilder: (_, i) => Hero(
                tag: 'product_$productId',
                child: AppCachedImage(
                  imageUrl: images[i],
                  width: double.infinity,
                  height: 260,
                  radius: 0,
                  fit: BoxFit.cover,
                ),
              ),
            )
          else
            Container(
              width: double.infinity,
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              child: Center(
                child: Icon(
                  Icons.shopping_bag_rounded,
                  size: 80,
                  color: AppColors.primary,
                ),
              ),
            ),

          // ── Dot Indicators (عند تعدد الصور) ─────────────────────────
          if (images.length > 1)
            Positioned(
              bottom: 12,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  images.length,
                  (i) => AnimatedContainer(
                    duration: Duration(milliseconds: 200),
                    margin: EdgeInsets.symmetric(horizontal: 3),
                    width: currentIndex == i ? 20 : 7,
                    height: 7,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(AppVisualRadii.n4),
                      color: currentIndex == i
                          ? AppColors.primary
                          : AppMaterialColors.white.withValues(alpha: 0.7),
                    ),
                  ),
                ),
              ),
            ),

          // ── زر الإغلاق ───────────────────────────────────────────────
          PositionedDirectional(
            top: 12,
            start: 12,
            child: _CircleButton(icon: Icons.close_rounded, onTap: onClose),
          ),

          // ── زر المفضلة ───────────────────────────────────────────────
          PositionedDirectional(
            top: 12,
            end: 12,
            child: _CircleButton(
              icon: isFavorite
                  ? Icons.favorite_rounded
                  : Icons.favorite_border_rounded,
              iconColor: isFavorite ? AppColors.favorite : null,
              onTap: onFavoriteToggle,
            ),
          ),
        ],
      ),
    );
  }
}

class _CircleButton extends StatelessWidget {
  final IconData icon;
  final Color? iconColor;
  final VoidCallback onTap;

  const _CircleButton({
    required this.icon,
    required this.onTap,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.9),
      shape: CircleBorder(),
      elevation: 1,
      child: InkWell(
        customBorder: CircleBorder(),
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.xs),
          child: AppIcon(
            icon,
            size: AppIconSize.medium,
            color: iconColor ?? Theme.of(context).colorScheme.onSurface,
          ),
        ),
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final String label;
  const _CategoryChip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.primaryExtraLight,
        borderRadius: BorderRadius.circular(AppRadius.chip),
      ),
      child: Text(
        label,
        style: AppTypography.labelSmall.copyWith(color: AppColors.primaryDark),
      ),
    );
  }
}

