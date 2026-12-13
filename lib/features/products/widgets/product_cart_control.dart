import 'package:kafo_hypermarket/core/design_system/tokens/app_visual_tokens.dart';
import 'package:kafo_hypermarket/app/localization/lang.dart';
import 'package:kafo_hypermarket/features/products/models/product_unit_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:kafo_hypermarket/core/design_system/tokens/app_radius.dart';
import 'package:kafo_hypermarket/core/design_system/tokens/app_spacing.dart';
import 'package:kafo_hypermarket/core/design_system/tokens/app_typography.dart';
import '../../../core/design_system/components/app_icon.dart';
import '../../../core/models/product_model.dart';
import '../../../core/network/api_response.dart';
import '../../../core/widgets/app_message.dart';
import '../../../core/widgets/loading_widget.dart';
import '../../cart/controllers/cart_controller.dart';
import '../services/product_cart_actions.dart';

class ProductCartControl extends StatelessWidget {
  final ProductModel product;

  const ProductCartControl({
    super.key,
    required this.product,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final cart = Get.find<CartController>();
      // Read the revision signal so this small control rebuilds only when
      // cart state relevant to quantity/processing changes.
      cart.revision.value;
      return _build(context, cart);
    });
  }

  Widget _build(BuildContext context, CartController cart) {
    final selectedUnit = product.units.isEmpty ? null : product.units.first;

    final unitId = selectedUnit?.id ?? '0';

    final cartQuantity = cart.getProductQuantity(product.id, unitId);

    final isProcessing = cart.isItemProcessing(product.id, unitId);

    if (cartQuantity == 0) {
      return _buildAddButton(
        context,
        selectedUnit,
        isProcessing,
      );
    }

    return _buildQuantitySelector(
      context,
      selectedUnit,
      cartQuantity,
      isProcessing,
    );
  }

  Widget _buildAddButton(
    BuildContext context,
    ProductUnitModel? selectedUnit,
    bool isProcessing,
  ) {
    return Material(
      color: AppMaterialColors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppVisualRadii.n6),
        onTap: isProcessing
            ? null
            : () async {
                final response = selectedUnit == null
                    ? await Future.value(
                        ApiResponse.failure(lang.t('unit_not_selected')),
                      )
                    : await ProductCartActions.addDefaultUnit(product: product);

                if (!context.mounted) {
                  return;
                }

                if (!response.isSuccess) {
                  AppMessage.error(
                    context,
                    response.message,
                  );
                }
              },
        child: Semantics(
          button: true,
          label: lang.t('add_to_cart'),
          child: Ink(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(AppRadius.sm),
              border: Border.all(
                color: AppVisualColors.cFF39BFE7, // Intentional Exception
                width: 1.2,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppMaterialColors.black.withValues(
                      alpha:
                          .08), // Intentional Exception to retain specific blur
                  blurRadius: 10,
                  offset: Offset(0, 3),
                ),
              ],
            ),
            child: isProcessing
                ? Center(
                    child: AppLoading(
                      type: AppLoadingType.dots,
                      size: 12,
                      color: AppVisualColors.cFF39BFE7,
                    ),
                  )
                : AppIcon(
                    Icons.add_rounded,
                    color: AppVisualColors.cFF39BFE7,
                    size: AppIconSize.small,
                  ),
          ),
        ),
      ),
    );
  }

  Widget _buildQuantitySelector(
    BuildContext context,
    ProductUnitModel? selectedUnit,
    int quantity,
    bool isProcessing,
  ) {
    final unitId = selectedUnit?.id ?? '0';

    return Container(
      height: 30,
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.xs),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(
          color: Theme.of(context).colorScheme.outlineVariant,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          InkWell(
            onTap: isProcessing
                ? null
                : () {
                    final index = Get.find<CartController>().getCartItemIndex(
                      product.id,
                      unitId,
                    );

                    if (index != -1) {
                      Get.find<CartController>().increase(index);
                    }
                  },
            child: Semantics(
              button: true,
              label: lang.t('increase_quantity'),
              child: SizedBox(
                width: 22,
                child: AppIcon(
                  Icons.add,
                  size: AppIconSize.small,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
            ),
          ),
          SizedBox(
            width: 22,
            child: Center(
              child: isProcessing
                  ? AppLoading(
                      type: AppLoadingType.dots,
                      size: 14,
                      color: Theme.of(context).colorScheme.primary,
                    )
                  : Text(
                      quantity.toString(),
                      style: AppTypography.bodyMedium.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
            ),
          ),
          InkWell(
            onTap: isProcessing
                ? null
                : () {
                    final index = Get.find<CartController>().getCartItemIndex(
                      product.id,
                      unitId,
                    );

                    if (index != -1) {
                      Get.find<CartController>().decrease(index);
                    }
                  },
            child: Semantics(
              button: true,
              label: lang.t('decrease_quantity'),
              child: SizedBox(
                width: 22,
                child: AppIcon(
                  Icons.remove,
                  size: AppIconSize.small,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
