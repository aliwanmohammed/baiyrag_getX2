import 'package:kafo_hypermarket/core/design_system/tokens/app_visual_tokens.dart';
import 'package:kafo_hypermarket/app/localization/lang.dart';
import 'package:flutter/material.dart';
import '../../../core/widgets/loading_widget.dart';
import 'package:go_router/go_router.dart';
import 'package:get/get.dart';
import 'package:kafo_hypermarket/core/design_system/tokens/app_colors.dart';
import 'package:kafo_hypermarket/core/design_system/tokens/app_radius.dart';
import 'package:kafo_hypermarket/core/design_system/tokens/app_spacing.dart';
import 'package:kafo_hypermarket/core/design_system/tokens/app_typography.dart';
import '../../../app/widgets/app_cached_image.dart';
import '../../../core/design_system/components/app_icon.dart';
import '../../../core/models/product_model.dart';
import '../../cart/controllers/cart_controller.dart';
import '../models/product_unit_offer_model.dart';
import '../../../core/widgets/app_message.dart';
import '../../favorites/controllers/favorites_controller.dart';
import '../models/product_unit_model.dart';
import '../controllers/product_controller.dart';

// ══════════════════════════════════════════════════════════════════════════════
// ProductDetailsSheet
// ══════════════════════════════════════════════════════════════════════════════

/// Bottom-sheet احترافي لعرض تفاصيل المنتج.
///
/// إذا كانت وحدات المنتج محملة مسبقاً في [product.units]، يُستخدم
/// [ProductController.setProduct] لتجنب طلب API إضافي.
/// في حال لم تكن الوحدات متوفرة يُجرى [ProductController.loadProduct].
part 'product_details_sheet_header.dart';
part 'product_details_sheet_units.dart';
part 'product_details_sheet_cart.dart';

class ProductDetailsSheet extends StatefulWidget {
  final ProductModel product;
  final int initialUnitIndex;

  const ProductDetailsSheet({
    super.key,
    required this.product,
    this.initialUnitIndex = 0,
  });

  @override
  State<ProductDetailsSheet> createState() => _ProductDetailsSheetState();
}

class _ProductDetailsSheetState extends State<ProductDetailsSheet> {
  int _imageIndex = 0;
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final controller = Get.find<ProductController>();
      if (widget.product.units.isNotEmpty) {
        // الوحدات موجودة → لا حاجة لطلب API
        controller.setProduct(widget.product);
        if (widget.initialUnitIndex > 0 &&
            widget.initialUnitIndex < widget.product.units.length) {
          controller.selectUnit(widget.initialUnitIndex);
        }
      } else {
        // الوحدات غير موجودة → جلب من API
        controller.loadProduct(widget.product.id);
      }
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  // ── Cart Actions ─────────────────────────────────────────────────────────

  Future<void> _addToCart() async {
    final productController = Get.find<ProductController>();
    final selectedUnit = productController.selectedUnit;

    if (selectedUnit == null) {
      return;
    }

    final cart = Get.find<CartController>();

    final currentQuantity = cart.getProductQuantity(
      widget.product.id,
      selectedUnit.id,
    );

    // المنتج موجود بالفعل في السلة.
    // الزيادة تتم من زر +.
    if (currentQuantity > 0) {
      if (mounted) {
        context.pop();
      }
      return;
    }

    final unitPrice = selectedUnit.finalPrice > 0
        ? selectedUnit.finalPrice
        : selectedUnit.price;
    final originalPrice = selectedUnit.originalPrice > unitPrice
        ? selectedUnit.originalPrice
        : unitPrice;

    final response = await cart.addItem(
      product: widget.product,
      unit: selectedUnit,
      originalPrice: originalPrice,
      unitPrice: unitPrice,
      quantity: 1,
    );

    if (!mounted) return;

    if (!response.isSuccess) {
      AppMessage.error(
        context,
        response.message.isNotEmpty
            ? response.message
            : lang.t('generic_error'),
      );
      return;
    }

    final productName = widget.product.name;
    final unitName = selectedUnit.unitName;

    context.pop();

    AppMessage.success(
      context,
      'تمت إضافة $productName ($unitName) للسلة',
    );
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ProductController>(
        builder: (_) => GetBuilder<FavoritesController>(
            builder: (_) => GetBuilder<CartController>(
                builder: (_) => _buildGetX0(context))));
  }

  Widget _buildGetX0(BuildContext context) {
    final controller = Get.find<ProductController>();
    final isFavorite =
        Get.find<FavoritesController>().isFavorite(widget.product.id);

    final units = controller.units;
    final selectedUnit = controller.selectedUnit;

    final cartQuantity = selectedUnit == null
        ? 0
        : Get.find<CartController>().getProductQuantity(
            widget.product.id,
            selectedUnit.id,
          );

    final images = widget.product.images;

    final isQuantityProcessing = selectedUnit == null
        ? false
        : Get.find<CartController>().isItemProcessing(
            widget.product.id,
            selectedUnit.id,
          );

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.90,
      ),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadius.sheet),
        ),
        boxShadow: [
          BoxShadow(
            color: AppMaterialColors.black.withValues(alpha: 0.18),
            blurRadius: 24,
            offset: Offset(0, -6),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Column(
          children: [
            // ── Drag Handle ────────────────────────────────────────────────
            _DragHandle(),

            // ── Scrollable Content ─────────────────────────────────────────
            Expanded(
              child: SingleChildScrollView(
                physics: ClampingScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // صورة المنتج
                    _ImageSection(
                      images: images,
                      productId: widget.product.id,
                      isFavorite: isFavorite,
                      currentIndex: _imageIndex,
                      pageController: _pageController,
                      onPageChanged: (i) => setState(() => _imageIndex = i),
                      onClose: () => context.pop(),
                      onFavoriteToggle: () => Get.find<FavoritesController>()
                          .toggle(widget.product.id),
                    ),

                    Padding(
                      padding: EdgeInsetsDirectional.fromSTEB(
                          AppSpacing.lg, AppSpacing.md, AppSpacing.lg, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // التصنيف
                          if (widget.product.categoryName.isNotEmpty) ...[
                            _CategoryChip(label: widget.product.categoryName),
                            SizedBox(height: AppSpacing.sm),
                          ],

                          // اسم المنتج
                          Text(
                            widget.product.name,
                            style: AppTypography.headlineSmall,
                          ),

                          // الوصف
                          if (widget.product.description.isNotEmpty) ...[
                            SizedBox(height: 12),
                            Text(
                              widget.product.description,
                              style: AppTypography.bodyMedium.copyWith(
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurfaceVariant,
                                height: 1.65,
                              ),
                            ),
                          ],

                          SizedBox(height: AppSpacing.lg),

                          // ── قسم الوحدات ──────────────────────────────
                          if (controller.isLoading)
                            _UnitsLoadingState()
                          else if (controller.error != null)
                            _UnitsErrorState(error: controller.error!)
                          else if (units.isNotEmpty)
                            _UnitsSection(
                              units: units,
                              selectedIndex: controller.selectedUnitIndex,
                              onSelect: (i) =>
                                  Get.find<ProductController>().selectUnit(i),
                            )
                          else
                            _NoUnitsWarning(),

                          // مسافة لشريط الأسفل
                          SizedBox(height: 110),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // ── Bottom Action Bar ──────────────────────────────────────────
            if (selectedUnit != null)
              _BottomBar(
                selectedUnit: selectedUnit,
                price: selectedUnit.finalPrice > 0
                    ? selectedUnit.finalPrice
                    : selectedUnit.price,
                oldPrice: selectedUnit.originalPrice >
                        (selectedUnit.finalPrice > 0
                            ? selectedUnit.finalPrice
                            : selectedUnit.price)
                    ? selectedUnit.originalPrice
                    : null,
                quantity: cartQuantity,
                isLoading: isQuantityProcessing,
                onIncrease: () async {
                  final cart = Get.find<CartController>();

                  await cart.setQuantity(
                    productId: widget.product.id,
                    unitId: selectedUnit.id,
                    quantity: cartQuantity + 1,
                  );
                },
                onDecrease: () async {
                  final cart = Get.find<CartController>();

                  if (cartQuantity <= 0) {
                    return;
                  }

                  await cart.setQuantity(
                    productId: widget.product.id,
                    unitId: selectedUnit.id,
                    quantity: cartQuantity - 1,
                  );
                },
                onAddToCart: _addToCart,
              )
            else if (!controller.isLoading)
              _UnavailableBottomBar(),
          ],
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
// _DragHandle
// ══════════════════════════════════════════════════════════════════════════════

// ══════════════════════════════════════════════════════════════════════════════
// _ImageSection
// ══════════════════════════════════════════════════════════════════════════════

// ══════════════════════════════════════════════════════════════════════════════
// _CircleButton
// ══════════════════════════════════════════════════════════════════════════════

// ══════════════════════════════════════════════════════════════════════════════
// _CategoryChip
// ══════════════════════════════════════════════════════════════════════════════

// ══════════════════════════════════════════════════════════════════════════════
// _UnitsSection
// ══════════════════════════════════════════════════════════════════════════════

// ══════════════════════════════════════════════════════════════════════════════
// _BottomBar
// ══════════════════════════════════════════════════════════════════════════════

// ══════════════════════════════════════════════════════════════════════════════
// _QuantitySelector
// ══════════════════════════════════════════════════════════════════════════════

// ══════════════════════════════════════════════════════════════════════════════
// State Widgets
// ══════════════════════════════════════════════════════════════════════════════
