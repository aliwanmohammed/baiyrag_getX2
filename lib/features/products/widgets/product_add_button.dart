import 'package:kafo_hypermarket/core/design_system/tokens/app_visual_tokens.dart';
import 'package:kafo_hypermarket/core/widgets/app_message.dart';
import 'package:kafo_hypermarket/app/localization/lang.dart';

import 'package:flutter/material.dart';
import '../../../core/models/product_model.dart';
import '../../../core/design_system/components/app_icon.dart';
import '../services/product_cart_actions.dart';

class ProductAddButton extends StatelessWidget {
  final ProductModel product;

  const ProductAddButton({
    super.key,
    required this.product,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: lang.t('add_to_cart'),
      child: Material(
        color: AppMaterialColors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppVisualRadii.n10),
          onTap: () async {
            final response = await ProductCartActions.addDefaultUnit(
              product: product,
            );

            if (!context.mounted) {
              return;
            }

            final text = response.isSuccess
                ? lang.t('added_product_dynamic', {'product': product.name})
                : response.message;
            if (response.isSuccess) {
              AppMessage.success(context, text);
            } else {
              AppMessage.error(context, text);
            }
          },
          child: Ink(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: AppMaterialColors.white,
              borderRadius: BorderRadius.circular(AppVisualRadii.n6),
              border: Border.all(
                color: AppVisualColors.cFF39BFE7,
                width: 1.2,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppMaterialColors.black.withValues(alpha: .08),
                  blurRadius: 10,
                  offset: Offset(0, 3),
                ),
              ],
            ),
            child: AppIcon(
              Icons.add_rounded,
              color: AppVisualColors.cFF39BFE7,
              size: AppIconSize.small,
            ),
          ),
        ),
      ),
    );
  }
}
