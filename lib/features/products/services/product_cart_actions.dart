import 'package:kafo_hypermarket/app/localization/lang.dart';
import '../../../core/models/product_model.dart';
import '../../../core/network/api_response.dart';
import '../../ads/controllers/offers_controller.dart';
import '../../cart/controllers/cart_controller.dart';
import '../models/product_unit_model.dart';
import 'package:get/get.dart';

/// Centralizes the product-to-cart orchestration shared by product UI widgets.
///
/// This class does not change the cart API contract. It only keeps offer-price
/// resolution and CartController.addItem invocation in one place.
class ProductCartActions {
  const ProductCartActions._();

  static Future<ApiResponse<void>> addUnit({
    required ProductModel product,
    required ProductUnitModel unit,
    int quantity = 1,
  }) {
    final offerUnit = Get.find<OffersController>().productUnitOffer(
      productId: product.id,
      unitId: unit.id,
    );

    return Get.find<CartController>().addItem(
      product: product,
      unit: unit,
      unitPrice: offerUnit?.price ?? unit.price,
      originalPrice: offerUnit?.oldPrice ?? unit.price,
      quantity: quantity,
    );
  }

  static Future<ApiResponse<void>> addDefaultUnit({
    required ProductModel product,
  }) {
    final unit = product.units.isEmpty ? null : product.units.first;

    if (unit == null) {
      return Future.value(ApiResponse.failure(lang.t('unit_not_selected')));
    }

    return addUnit(product: product, unit: unit);
  }
}
