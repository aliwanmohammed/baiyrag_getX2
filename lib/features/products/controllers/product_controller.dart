import 'dart:collection';
import 'package:kafo_hypermarket/app/localization/lang.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import '../../../core/models/product_model.dart';
import '../../../core/pagination/pagination_meta.dart';
import '../domain/repositories/product_repository.dart';
import '../models/product_unit_model.dart';

class ProductController extends GetxController {
  ProductController(this._repository);

  final ProductRepository _repository;

  // ===========================================================================
  // Product Details
  // ===========================================================================

  ProductModel? _product;
  List<ProductUnitModel> _units = [];
  List<ProductModel> _related = [];

  bool _isLoading = false;
  String? _error;

  int _productRequestId = 0;

  int _selectedUnitIndex = 0;
  int _quantity = 1;

  ProductModel? get product => _product;

  List<ProductUnitModel> get units => UnmodifiableListView(_units);

  List<ProductModel> get related => UnmodifiableListView(_related);

  bool get isLoading => _isLoading;

  String? get error => _error;

  int get quantity => _quantity;

  int get selectedUnitIndex => _selectedUnitIndex;

  ProductUnitModel? get selectedUnit {
    if (_units.isEmpty) return null;

    if (_selectedUnitIndex < 0 || _selectedUnitIndex >= _units.length) {
      return _units.first;
    }

    return _units[_selectedUnitIndex];
  }

  // ===========================================================================
  // Load Product Details
  // ===========================================================================
  Future<void> loadProduct(String productId) async {
    final currentRequestId = ++_productRequestId;

    _product = null;
    _units = [];
    _related = [];
    _selectedUnitIndex = 0;
    _quantity = 1;
    _isLoading = true;
    _error = null;

    update();

    try {
      final productResponse = await _repository.getProductById(productId);

      if (currentRequestId != _productRequestId) {
        return;
      }

      if (!productResponse.isSuccess || productResponse.data == null) {
        _product = null;
        _units = [];
        _related = [];
        _error = productResponse.message;
        _isLoading = false;
        update();
        return;
      }

      _product = productResponse.data!;
      _units = _product!.units;

      if (_product!.categoryId.isNotEmpty) {
        final relatedResponse = await _repository.getProducts(
          categoryId: _product!.categoryId,
          page: 1,
        );

        if (currentRequestId != _productRequestId) {
          return;
        }

        if (relatedResponse.isSuccess && relatedResponse.data != null) {
          _related = relatedResponse.data!.items
              .where((e) => e.id != _product!.id)
              .take(6)
              .toList();
        } else {
          _related = [];
        }
      } else {
        _related = [];
      }

      if (currentRequestId != _productRequestId) {
        return;
      }

      _selectedUnitIndex = 0;
      _quantity = 1;
      _isLoading = false;
      _error = null;

      update();
    } catch (e, stackTrace) {
      if (currentRequestId != _productRequestId) {
        return;
      }

      debugPrint('Product load error: $e');
      debugPrintStack(stackTrace: stackTrace);

      _product = null;
      _units = [];
      _related = [];
      _error = lang.t('product_load_error');
      _isLoading = false;

      update();
    }
  }

  // ===========================================================================
  // Set Existing Product
  // ===========================================================================

  /// يستخدم عندما يكون المنتج موجودًا مسبقًا في الذاكرة
  /// مع وحداته، لتجنب طلب API إضافي.
  void setProduct(ProductModel product) {
    ++_productRequestId;

    _product = product;
    _units = List<ProductUnitModel>.from(product.units);
    _related = [];
    _selectedUnitIndex = 0;
    _quantity = 1;
    _isLoading = false;
    _error = null;

    update();
  }
  // ===========================================================================
  // Unit Selection
  // ===========================================================================

  void selectUnit(int index) {
    if (index < 0 || index >= _units.length) {
      return;
    }

    if (_selectedUnitIndex == index) {
      return;
    }

    _selectedUnitIndex = index;

    // عند تغيير الوحدة نعيد الكمية الافتراضية.
    _quantity = 1;

    update();
  }

  // ===========================================================================
  // Quantity
  // ===========================================================================

  void increaseQuantity() {
    _quantity++;
    update();
  }

  void decreaseQuantity() {
    if (_quantity <= 1) {
      return;
    }

    _quantity--;
    update();
  }

  // ===========================================================================
  // Reset
  // ===========================================================================

  void reset() {
    ++_productRequestId;

    _product = null;
    _units = [];
    _related = [];

    _selectedUnitIndex = 0;
    _quantity = 1;

    _error = null;
    _isLoading = false;

    update();
  }

  // ===========================================================================
  // Category Products
  // ===========================================================================

  List<ProductModel> _products = [];
  final Set<String> _productIds = <String>{};

  PaginationMeta? _paginationMeta;

  bool _isFetchingMore = false;

  int _listRequestId = 0;

  String _currentCategoryId = '';

  List<ProductModel> get products => UnmodifiableListView(_products);

  PaginationMeta? get paginationMeta => _paginationMeta;

  bool get isFetchingMore => _isFetchingMore;

  bool get hasNextPage => _paginationMeta?.hasNext ?? false;

  // ===========================================================================
  // Load Category
  // ===========================================================================

  Future<void> loadCategory(
    String categoryId, {
    bool refresh = true,
  }) async {
    final requestId = ++_listRequestId;

    _currentCategoryId = categoryId;

    try {
      _isLoading = true;
      _isFetchingMore = false;
      _error = null;

      if (refresh || _products.isEmpty) {
        _products = [];
        _productIds.clear();
        _paginationMeta = null;
      }

      update();

      final response = await _repository.getProducts(
        categoryId: categoryId,
        page: 1,
      );

      if (requestId != _listRequestId) {
        return;
      }

      if (response.isSuccess && response.data != null) {
        _products = List<ProductModel>.from(response.data!.items);
        _productIds
          ..clear()
          ..addAll(_products.map((product) => product.id));

        _paginationMeta = response.data!.meta;
        _error = null;

        if (categoryId.isEmpty) {
          _applyOfferFilter();
          while (
              _products.isEmpty && hasNextPage && requestId == _listRequestId) {
            await _loadMoreForRequest(requestId);
          }
        }
      } else {
        if (refresh) {
          _products = [];
          _productIds.clear();
          _paginationMeta = null;
        }

        _error = response.message.isNotEmpty
            ? response.message
            : lang.t('products_load_error_title');
      }
    } catch (e, stackTrace) {
      if (requestId != _listRequestId) {
        return;
      }

      debugPrint('[ProductController] loadCategory error: $e');
      debugPrintStack(stackTrace: stackTrace);

      if (refresh) {
        _products = [];
        _productIds.clear();
        _paginationMeta = null;
      }

      _error = lang.t('products_load_error_title');
    } finally {
      if (requestId == _listRequestId) {
        _isLoading = false;
        update();
      }
    }
  }

  // ===========================================================================
  // Load More
  // ===========================================================================

  Future<void> loadMore() async {
    if (_isFetchingMore || _paginationMeta == null || !hasNextPage) {
      return;
    }

    final requestId = ++_listRequestId;
    await _loadMoreForRequest(requestId);
  }

  Future<void> _loadMoreForRequest(int requestId) async {
    if (_isFetchingMore || _paginationMeta == null || !hasNextPage) {
      return;
    }

    final nextPage = _paginationMeta!.currentPage + 1;
    _isFetchingMore = true;
    update();

    try {
      final response = await _repository.getProducts(
        categoryId: _currentCategoryId,
        page: nextPage,
      );

      if (requestId != _listRequestId) {
        return;
      }

      if (response.isSuccess && response.data != null) {
        for (final product in response.data!.items) {
          if (_productIds.add(product.id)) {
            _products.add(product);
          }
        }

        _paginationMeta = response.data!.meta;
        if (_currentCategoryId.isEmpty) {
          _applyOfferFilter();
        }
      }
    } catch (e, stackTrace) {
      if (requestId != _listRequestId) {
        return;
      }

      debugPrint('[ProductController] loadMore error: $e');
      debugPrintStack(stackTrace: stackTrace);
    } finally {
      if (requestId == _listRequestId) {
        _isFetchingMore = false;
        update();
      }
    }
  }

  void _applyOfferFilter() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    _products = _products
        .map((product) {
          final offerUnits = product.units
              .where((unit) =>
                  unit.offer != null &&
                  _isOfferActive(
                      unit.offer!.startDate, unit.offer!.endDate, today))
              .toList();
          return offerUnits.isEmpty
              ? null
              : product.copyWith(units: offerUnits);
        })
        .whereType<ProductModel>()
        .toList();
  }

  bool _isOfferActive(String? startDate, String? endDate, DateTime today) {
    final start = startDate == null ? null : DateTime.tryParse(startDate);
    final end = endDate == null ? null : DateTime.tryParse(endDate);
    if (start != null &&
        today.isBefore(DateTime(start.year, start.month, start.day))) {
      return false;
    }
    if (end != null && today.isAfter(DateTime(end.year, end.month, end.day))) {
      return false;
    }
    return true;
  }
}
