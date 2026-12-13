import 'package:kafo_hypermarket/core/models/product_model.dart';
import 'package:kafo_hypermarket/core/network/api_response.dart';
import 'package:kafo_hypermarket/core/pagination/pagination_meta.dart';
import 'package:kafo_hypermarket/features/products/domain/repositories/product_repository.dart';
import 'package:kafo_hypermarket/features/products/models/product_unit_model.dart';
import 'package:kafo_hypermarket/features/scanner/controllers/barcode_scanner_controller.dart';
import 'package:flutter_test/flutter_test.dart';

class _BarcodeRepository extends Fake implements ProductRepository {
  final requests = <String>[];

  @override
  Future<ApiResponse<PaginatedResult<List<ProductModel>>>> getProducts({
    String? categoryId,
    String? search,
    int page = 1,
  }) async {
    requests.add('search=$search,page=$page');
    final items = search != null ? <ProductModel>[] : <ProductModel>[_product];
    return ApiResponse.success(PaginatedResult<List<ProductModel>>(
      items: items,
      meta: const PaginationMeta(
          currentPage: 1,
          lastPage: 1,
          total: 1,
          perPage: 15,
          from: 1,
          to: 1,
          hasNext: false,
          hasPrevious: false),
    ));
  }
}

final _product = ProductModel(
  id: '1',
  uniqueNumber: '999',
  categoryId: '2',
  nameAr: 'فاصوليا',
  nameEn: 'Beans',
  descriptionAr: '',
  descriptionEn: '',
  categoryNameAr: '',
  categoryNameEn: '',
  images: [],
  price: 1000,
  units: const [ProductUnitModel(id: '10', barcode: '556644', price: 1000)],
);

void main() {
  test(
      'scanner finds exact unit barcode when text search excludes units barcode',
      () async {
    final repository = _BarcodeRepository();
    final controller = BarcodeScannerController(repository);
    final product = await controller.lookupBarcode(' 556644 ');
    expect(product?.id, '1');
    expect(controller.selectedUnit?.barcode, '556644');
    expect(controller.selectedUnitIndex, 0);
    expect(repository.requests, ['search=556644,page=1', 'search=null,page=1']);
  });
}
