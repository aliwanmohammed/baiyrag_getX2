import 'dart:collection';
import 'package:kafo_hypermarket/app/localization/lang.dart';
import 'package:get/get.dart';
import 'dart:convert';
import 'package:kafo_hypermarket/features/favorites/domain/repositories/favorites_repository.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/models/product_model.dart';
import '../../products/domain/repositories/product_repository.dart';
import '../../auth/controllers/auth_controller.dart';
import '../../../core/services/session_events.dart';

class FavoritesController extends GetxController {
  final FavoritesRepository _repository;
  final ProductRepository _productRepository;
  final AuthController _auth;

  FavoritesController(this._repository, this._productRepository, this._auth);

  @override
  void onInit() {
    super.onInit();
    SessionEvents.addUserDataClearedListener(clearUserData);
    _loadFavorites();
  }

  @override
  void onClose() {
    SessionEvents.removeUserDataClearedListener(clearUserData);
    super.onClose();
  }

  /// Drops the signed-out user's favorites (memory + local cache).
  void clearUserData() {
    _ids.clear();
    _idsSet.clear();
    _cache.clear();
    _favoriteIds.clear();
    _busy = false;
    _isLoading = false;
    _error = null;
    update();
    _removeLocalFavorites();
  }

  Future<void> _removeLocalFavorites() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('favorite_ids');
      await prefs.remove('favorite_cache');
    } catch (e, stackTrace) {
      debugPrint('[FavoritesController] local clear error: $e');
      debugPrintStack(stackTrace: stackTrace);
    }
  }

  bool _busy = false;
  final List<String> _ids = [];
  // O(1) lookup mirror of _ids — kept in sync in every mutation site.
  final RxSet<String> _idsSet = <String>{}.obs;
  final Map<String, ProductModel> _cache = {};

  final Map<String, String> _favoriteIds = {};

  bool _isLoading = false;
  String? _error;

  bool get isLoading => _isLoading;
  String? get error => _error;

  List<String> get ids => UnmodifiableListView(_ids);
  List<ProductModel> get products =>
      _ids.map((id) => _cache[id]).whereType<ProductModel>().toList();

  bool isFavorite(String id) => _idsSet.contains(id); // O(1)

  Future<void> _loadFavorites() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      final ids = prefs.getStringList('favorite_ids');

      final cache = prefs.getString('favorite_cache');

      if (ids != null) {
        _ids
          ..clear()
          ..addAll(ids);
        _idsSet
          ..clear()
          ..addAll(ids);
      }

      if (cache != null) {
        final decoded = jsonDecode(cache);

        _cache.clear();

        (decoded as Map<String, dynamic>).forEach((key, value) {
          _cache[key] = ProductModel.fromJson(value);
        });
      }
    } catch (e, s) {
      debugPrint(e.toString());
      debugPrint(s.toString());
    }

    update();

    // لا نطلب من السيرفر في الـ constructor — خففنا request عند فتح التطبيق.
    // سيتم استدعاء loadFromServer() عند فتح شاشة المفضلة أو عند تفعيل toggle.
  }

  Future<void> _saveFavorites() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList('favorite_ids', _ids);
      final cacheMap = _cache.map(
        (key, value) => MapEntry(key, value.toJson()),
      );
      await prefs.setString('favorite_cache', jsonEncode(cacheMap));
    } catch (e) {
      debugPrint('Error saving favorites: $e');
    }
  }

  Future<void> loadFromServer() async {
    if (!_auth.isLoggedIn || _isLoading) {
      return;
    }

    _isLoading = true;
    _error = null;
    update();

    try {
      final response = await _repository.getFavorites();

      if (!response.isSuccess || response.data == null) {
        _error = response.message.isNotEmpty
            ? response.message
            : lang.t('favorites_load_error');
        return;
      }

      _ids.clear();
      _idsSet.clear();
      _cache.clear();
      _favoriteIds.clear();

      // The favorites endpoint may return a lightweight product without
      // unit prices. Since price belongs to the unit, hydrate such products
      // from the canonical product endpoint before exposing them to the UI.
      final products = response.data!;
      // Hydrate lightweight favorites in bounded batches instead of firing
      // one request per product concurrently. This keeps server/client load
      // predictable while preserving the original product order.
      final hydrated = <ProductModel>[];
      const batchSize = 6;

      for (var start = 0; start < products.length; start += batchSize) {
        final end = (start + batchSize).clamp(0, products.length);
        final batch = products.sublist(start, end);

        final hydratedBatch = await Future.wait(
          batch.map((product) async {
            final hasUsableUnitPrice = product.units.any(
              (unit) => unit.price > 0 || unit.finalPrice > 0,
            );

            if (product.units.isNotEmpty && hasUsableUnitPrice) {
              return product;
            }

            final detail = await _productRepository.getProductById(product.id);
            if (detail.isSuccess && detail.data != null) {
              return detail.data!.copyWith(favoriteId: product.favoriteId);
            }

            return product;
          }),
        );

        hydrated.addAll(hydratedBatch);
      }

      // The user may have logged out while favorites were being hydrated.
      if (!_auth.isLoggedIn) {
        return;
      }

      for (final product in hydrated) {
        _ids.add(product.id);
        _idsSet.add(product.id);
        _cache[product.id] = product;

        if (product.favoriteId != null) {
          _favoriteIds[product.id] = product.favoriteId!;
        }
      }

      await _saveFavorites();
    } catch (e, stackTrace) {
      _error = lang.t('favorites_load_error_retry');
      debugPrint('[FavoritesController] sync error: $e');
      debugPrintStack(stackTrace: stackTrace);
    } finally {
      _isLoading = false;
      update();
    }
  }

  Future<void> toggle(String productId) async {
    if (!_auth.isLoggedIn) {
      return;
    }
    if (_busy) return;

    _busy = true;
    try {
      // ===== حذف من المفضلة =====
      if (_idsSet.contains(productId)) {
        final favoriteId = _favoriteIds[productId];

        _ids.remove(productId);
        _idsSet.remove(productId);
        _cache.remove(productId);

        update();
        await _saveFavorites();

        if (favoriteId != null) {
          final response = await _repository.removeFavorite(
            favoriteId: favoriteId,
          );

          if (response.isSuccess) {
            await loadFromServer();
          } else {
            _ids.add(productId);
            _idsSet.add(productId);
            await _saveFavorites();
            update();
          }
        }
        return;
      }

      // ===== إضافة للمفضلة =====
      _ids.add(productId);
      _idsSet.add(productId);
      update();

      await _loadProduct(productId);

      final response = await _repository.addFavorite(productId: productId);

      // Server remains the source of truth after either outcome.
      await loadFromServer();
      if (!response.isSuccess) {
        // loadFromServer above restores the persisted/server state.
      }
    } finally {
      _busy = false;
    }
  }

  Future<void> _loadProduct(String id) async {
    final response = await _productRepository.getProductById(id);

    if (response.isSuccess && response.data != null) {
      _cache[id] = response.data!;

      await _saveFavorites();

      update();
    }
  }
}
