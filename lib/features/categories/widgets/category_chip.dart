import 'package:kafo_hypermarket/core/design_system/tokens/app_visual_tokens.dart';
import 'package:flutter/material.dart';

import 'package:kafo_hypermarket/core/design_system/tokens/app_typography.dart';
import '../../../app/widgets/app_cached_image.dart';
import '../../../core/design_system/components/app_icon.dart';
import '../../../core/models/category_model.dart';
import 'category_icon_resolver.dart';

class CategoryChip extends StatelessWidget {
  final CategoryModel? category;
  final bool selected;
  final VoidCallback onTap;

  const CategoryChip({
    super.key,
    this.category,
    required this.selected,
    required this.onTap,
  });

  /// Backward-compatible facade for the shared resolver.
  static IconData resolveCategoryIcon(String rawName) =>
      CategoryIconResolver.resolve(rawName);

  @override
  Widget build(BuildContext context) {
    final title = category?.name ?? 'الكل';
    final isSpecialOffers = category?.id == 'special_offers';
    final isAll = category == null;

    return SizedBox(
      width: 60,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppVisualRadii.n14),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // ── Rounded Square Card matching reference image ────────────
            AnimatedContainer(
              duration: Duration(milliseconds: 180),
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppMaterialColors.white,
                borderRadius: BorderRadius.circular(AppVisualRadii.n14),
                border: Border.all(
                  color: isAll && selected
                      ? AppVisualColors.cFFD97706
                      : (isSpecialOffers && selected
                          ? AppVisualColors.cFFE53935
                          : (selected
                              ? AppVisualColors.cFFD97706
                              : AppVisualColors.cFFEEEEEE)),
                  width: selected ? 1.5 : 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppMaterialColors.black
                        .withValues(alpha: selected ? 0.08 : 0.03),
                    blurRadius: 8,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Padding(
                padding: EdgeInsets.all(8),
                child: isAll
                    ? Center(
                        child: AppIcon(
                          Icons.grid_view_rounded,
                          color: AppVisualColors.cFFD97706,
                          size: AppIconSize.medium,
                        ),
                      )
                    : isSpecialOffers
                        ? Center(
                            child: AppIcon(
                              Icons.local_offer_rounded,
                              color: AppVisualColors.cFFE53935,
                              size: AppIconSize.medium,
                            ),
                          )
                        : Hero(
                            tag: 'cat_${category!.id}',
                            child: category!.imageUrl.isNotEmpty
                                ? AppCachedImage(
                                    imageUrl: category!.imageUrl,
                                    fit: BoxFit.contain,
                                    radius: 0,
                                  )
                                : Center(
                                    child: AppIcon(
                                      resolveCategoryIcon(category!.name),
                                      color: selected
                                          ? AppVisualColors.cFFD97706
                                          : AppVisualColors.cFF424242,
                                      size: AppIconSize.medium,
                                    ),
                                  ),
                          ),
              ),
            ),
            SizedBox(height: 3),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: AppTypography.labelSmall.copyWith(
                fontSize: AppVisualFontSizes.n11_5,
                fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                color: isAll
                    ? AppVisualColors.cFFD97706
                    : (isSpecialOffers
                        ? (selected
                            ? AppVisualColors.cFFE53935
                            : AppVisualColors.cFF2D2D2D)
                        : (selected
                            ? AppVisualColors.cFFD97706
                            : AppVisualColors.cFF2D2D2D)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
