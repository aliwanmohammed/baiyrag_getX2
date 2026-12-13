import 'package:kafo_hypermarket/app/localization/lang.dart';
import 'package:get/get.dart';
import 'unit_barcode_matcher.dart';
import '../../../core/models/product_model.dart';
import '../../products/domain/repositories/product_repository.dart';
import '../../products/models/product_unit_model.dart';

enum ScannerState {
  idle,
  scanning,
  loading,
  found,
  notFound,
  permissionDenied,
  error,
}

class BarcodeScannerController extends GetxController {
  final ProductRepository _productRepository;

  BarcodeScannerController(this._productRepository);

  ScannerState _state = ScannerState.scanning;
  ProductModel? _scannedProduct;
  ProductUnitModel? _selectedUnit;
  int _selectedUnitIndex = 0;
  String? _lastScannedBarcode;
  String? _errorMessage;
  bool _isTorchOn = false;

  ScannerState get state => _state;
  ProductModel? get scannedProduct => _scannedProduct;
  ProductUnitModel? get selectedUnit => _selectedUnit;
  int get selectedUnitIndex => _selectedUnitIndex;
  String? get lastScannedBarcode => _lastScannedBarcode;
  String? get errorMessage => _errorMessage;
  bool get isTorchOn => _isTorchOn;

  bool get isLoading => _state == ScannerState.loading;

  void toggleTorch() {
    _isTorchOn = !_isTorchOn;
    update();
  }

  void setTorch(bool value) {
    if (_isTorchOn != value) {
      _isTorchOn = value;
      update();
    }
  }

  void reset() {
    _state = ScannerState.scanning;
    _scannedProduct = null;
    _selectedUnit = null;
    _selectedUnitIndex = 0;
    _lastScannedBarcode = null;
    _errorMessage = null;
    update();
  }

  void selectUnit(int index) {
    if (_scannedProduct == null || _scannedProduct!.units.isEmpty) return;
    if (index >= 0 && index < _scannedProduct!.units.length) {
      _selectedUnitIndex = index;
      _selectedUnit = _scannedProduct!.units[index];
      update();
    }
  }

  /// Looks up a product by barcode using the existing ProductRepository.
  /// Matches exact unit if possible, selects it prominently, and resolves sibling units.
  Future<ProductModel?> lookupBarcode(String rawBarcode) async {
    final barcode = rawBarcode.trim();
    if (barcode.isEmpty) {
      _errorMessage = lang.t('invalid_barcode');
      _state = ScannerState.error;
      update();
      return null;
    }

    _lastScannedBarcode = barcode;
    _state = ScannerState.loading;
    _errorMessage = null;
    update();

    try {
      // The existing GET /products?search=... endpoint is a general text
      // search. Some backends do not include units.barcode in this search.
      // Always verify the exact unit barcode, never unique_number.
      final response =
          await _productRepository.getProducts(search: barcode, page: 1);
      if (!response.isSuccess || response.data == null) {
        _state = ScannerState.error;
        _errorMessage = lang.t('product_search_error_retry');
        _scannedProduct = null;
        _selectedUnit = null;
        update();
        return null;
      }

      ProductModel? matchedProduct;
      int matchedUnitIndex = 0;

      bool matchProducts(List<ProductModel> items) {
        for (final product in items) {
          final index = UnitBarcodeMatcher.findIndex(
            product.units.map((unit) => unit.barcode),
            barcode,
          );
          if (index >= 0) {
            matchedProduct = product;
            matchedUnitIndex = index;
            return true;
          }
        }
        return false;
      }

      var found = matchProducts(response.data!.items);
      var catalogueExhausted = false;

      // Compatibility fallback for backends whose text search excludes the
      // barcode stored in product units. Bounded to avoid an unbounded scan
      // over a potentially huge supermarket catalogue. Definitive support
      // needs a documented indexed barcode endpoint/search filter on server.
      if (!found) {
        const maxFallbackPages = 15;
        for (var page = 1; page <= maxFallbackPages; page++) {
          final listing = await _productRepository.getProducts(page: page);
          if (!listing.isSuccess || listing.data == null) {
            _state = ScannerState.error;
            _errorMessage = lang.t('product_search_error_retry');
            _scannedProduct = null;
            _selectedUnit = null;
            update();
            return null;
          }
          found = matchProducts(listing.data!.items);
          if (!listing.data!.meta.hasNext || listing.data!.items.isEmpty) {
            catalogueExhausted = true;
          }
          if (found || catalogueExhausted) break;
        }
      }

      final product = matchedProduct;
      if (!found || product == null) {
        // When the fallback hit its safety cap, the result is inconclusive.
        // Do not falsely claim the backend contains no matching unit.
        _state =
            catalogueExhausted ? ScannerState.notFound : ScannerState.error;
        _errorMessage = catalogueExhausted
            ? lang.t('no_unit_for_barcode', {'barcode': barcode})
            : lang.t('barcode_search_incomplete');
        _scannedProduct = null;
        _selectedUnit = null;
        update();
        return null;
      }

      if (product.units.isNotEmpty) {
        _selectedUnitIndex =
            matchedUnitIndex < product.units.length ? matchedUnitIndex : 0;
        _selectedUnit = product.units[_selectedUnitIndex];
      } else {
        _selectedUnitIndex = 0;
        _selectedUnit = null;
      }

      _scannedProduct = product;
      _state = ScannerState.found;
      _errorMessage = null;
      update();
      return product;
    } catch (e) {
      _state = ScannerState.error;
      _errorMessage = lang.t('product_search_error_retry');
      _scannedProduct = null;
      _selectedUnit = null;
      update();
      return null;
    }
  }
}
