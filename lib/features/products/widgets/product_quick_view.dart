import 'package:kafo_hypermarket/core/design_system/tokens/app_visual_tokens.dart';
import 'package:kafo_hypermarket/core/widgets/app_message.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/widgets/app_button.dart';
import 'package:kafo_hypermarket/core/design_system/tokens/app_colors.dart';
import 'package:kafo_hypermarket/core/design_system/tokens/app_radius.dart';
import '../../../app/localization/language_controller.dart';
import '../../../app/widgets/app_cached_image.dart';
import '../../../app/widgets/app_price.dart';
import '../../../core/models/product_model.dart';
import '../services/product_cart_actions.dart';

class ProductQuickView extends StatelessWidget {
  final ProductModel product;

  const ProductQuickView({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final lang = Get.find<LanguageController>();
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadius.sheet),
        ),
      ),
      padding: EdgeInsets.all(20),
      child: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: Container(
                  width: 45,
                  height: 5,
                  decoration: BoxDecoration(
                    color: AppColors.outline,
                    borderRadius: BorderRadius.circular(AppVisualRadii.n20),
                  ),
                ),
              ),
              SizedBox(height: 20),
              SizedBox(
                height: 220,
                width: double.infinity,
                child: AppCachedImage(
                  imageUrl: product.image,
                  fit: BoxFit.contain,
                ),
              ),
              SizedBox(height: 20),
              Text(
                product.name,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              AppPrice(price: product.price),
              SizedBox(height: 15),
              Text(
                product.description,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              SizedBox(height: 25),
              AppButton(
                icon: Icons.shopping_cart_outlined,
                text: lang.t('add_to_cart'),
                onPressed: () {
                  if (product.units.isEmpty) return;

                  ProductCartActions.addDefaultUnit(product: product);

                  // The root overlay persists even after this sheet is popped.
                  AppMessage.success(
                      context, '${product.name} ${lang.t('added_to_cart')}');
                  Navigator.pop(context);
                },
              ),
              SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }
}
