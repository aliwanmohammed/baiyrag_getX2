import 'package:get/get.dart';

import '../../../app/localization/lang.dart';

import '../../../core/network/api_response.dart';
import '../../../core/services/session_events.dart';

import '../domain/repositories/coupon_repository.dart';
import '../models/coupon_model.dart';

class CouponController extends GetxController {
  CouponController(this._repository);

  final CouponRepository _repository;

  List<CouponModel> _coupons = [];
  CouponModel? _selectedCoupon;

  bool _loading = false;
  bool _saving = false;
  bool _checking = false;
  int _detailRequestId = 0;
  String? _error;

  List<CouponModel> get coupons => _coupons;
  CouponModel? get selectedCoupon => _selectedCoupon;

  bool get loading => _loading;
  bool get saving => _saving;
  String? get error => _error;

  bool get isEmpty => !_loading && _coupons.isEmpty && _error == null;

  @override
  void onInit() {
    super.onInit();
    SessionEvents.addUserDataClearedListener(clearUserData);
  }

  @override
  void onClose() {
    SessionEvents.removeUserDataClearedListener(clearUserData);
    super.onClose();
  }

  /// Drops cached coupon data of the signed-out user (admin lists, selection).
  void clearUserData() {
    _detailRequestId++;
    _coupons = [];
    _selectedCoupon = null;
    _loading = false;
    _saving = false;
    _checking = false;
    _error = null;
    update();
  }

  // ─────────────────────────────────────────────────────────────
  // Load coupons
  // ─────────────────────────────────────────────────────────────

  Future<void> loadCoupons() async {
    if (_loading) return;

    _loading = true;
    _error = null;
    update();

    try {
      final response = await _repository.getCoupons();

      if (response.isSuccess) {
        _coupons = response.data ?? [];
      } else {
        _coupons = [];
        _error = response.message;
      }
    } catch (_) {
      _coupons = [];
      _error = 'Failed to load coupons';
    } finally {
      _loading = false;
      update();
    }
  }

  Future<void> reload() => loadCoupons();

  // ─────────────────────────────────────────────────────────────
  // Load single coupon
  // ─────────────────────────────────────────────────────────────

  Future<void> loadCoupon(String id) async {
    final requestId = ++_detailRequestId;
    _selectedCoupon = null;
    _error = null;
    update();

    try {
      final response = await _repository.getCoupon(id);

      if (requestId != _detailRequestId) return;

      if (response.isSuccess) {
        _selectedCoupon = response.data;
      } else {
        _error = response.message;
      }
    } catch (_) {
      _error = 'Failed to load coupon';
    } finally {
      update();
    }
  }

  // ─────────────────────────────────────────────────────────────
  // Create
  // ─────────────────────────────────────────────────────────────

  Future<String?> createCoupon({
    required String code,
    required String type,
    required double value,
    double? minOrderAmount,
    int? usageLimit,
    DateTime? startsAt,
    DateTime? expiresAt,
    bool isActive = true,
  }) async {
    if (_saving) return lang.t('action_in_progress');

    _saving = true;
    _error = null;
    update();

    late final ApiResponse response;
    try {
      response = await _repository.createCoupon(
        code: code,
        type: type,
        value: value,
        minOrderAmount: minOrderAmount,
        usageLimit: usageLimit,
        startsAt: startsAt,
        expiresAt: expiresAt,
        isActive: isActive,
      );
    } catch (_) {
      _saving = false;
      _error = 'Failed to create coupon';
      update();
      return _error;
    }

    _saving = false;

    if (!response.isSuccess) {
      _error = response.message;
      update();
      return response.message;
    }

    await loadCoupons();

    return null;
  }

  // ─────────────────────────────────────────────────────────────
  // Update
  // ─────────────────────────────────────────────────────────────

  Future<String?> updateCoupon({
    required String id,
    required String code,
    required String type,
    required double value,
    double? minOrderAmount,
    int? usageLimit,
    DateTime? startsAt,
    DateTime? expiresAt,
    bool isActive = true,
  }) async {
    if (_saving) return lang.t('action_in_progress');

    _saving = true;
    _error = null;
    update();

    late final ApiResponse response;
    try {
      response = await _repository.updateCoupon(
        id: id,
        code: code,
        type: type,
        value: value,
        minOrderAmount: minOrderAmount,
        usageLimit: usageLimit,
        startsAt: startsAt,
        expiresAt: expiresAt,
        isActive: isActive,
      );
    } catch (_) {
      _saving = false;
      _error = 'Failed to update coupon';
      update();
      return _error;
    }

    _saving = false;

    if (!response.isSuccess) {
      _error = response.message;
      update();
      return response.message;
    }

    await loadCoupons();

    return null;
  }

  // ─────────────────────────────────────────────────────────────
  // Delete
  // ─────────────────────────────────────────────────────────────

  Future<String?> deleteCoupon(String id) async {
    if (_saving) return lang.t('action_in_progress');

    _saving = true;
    _error = null;
    update();

    late final ApiResponse response;
    try {
      response = await _repository.deleteCoupon(id);
    } catch (_) {
      _saving = false;
      _error = 'Failed to delete coupon';
      update();
      return _error;
    }

    _saving = false;

    if (!response.isSuccess) {
      _error = response.message;
      update();
      return response.message;
    }

    _coupons.removeWhere((coupon) => coupon.id == id);

    if (_selectedCoupon?.id == id) {
      _selectedCoupon = null;
    }

    update();

    return null;
  }

  // ─────────────────────────────────────────────────────────────
  // Toggle active
  // ─────────────────────────────────────────────────────────────

  Future<String?> toggleCoupon({
    required String id,
    required bool isActive,
  }) async {
    if (_saving) return lang.t('action_in_progress');

    _saving = true;
    _error = null;
    update();

    late final ApiResponse response;
    try {
      response = await _repository.toggleCoupon(id: id, isActive: isActive);
    } catch (_) {
      _saving = false;
      _error = 'Failed to update coupon status';
      update();
      return _error;
    }

    _saving = false;

    if (!response.isSuccess) {
      _error = response.message;
      update();
      return response.message;
    }

    final index = _coupons.indexWhere((coupon) => coupon.id == id);

    if (index != -1) {
      final updated = response.data;

      if (updated != null) {
        _coupons[index] = updated;
      }
    }

    if (_selectedCoupon?.id == id && response.data != null) {
      _selectedCoupon = response.data;
    }

    update();

    return null;
  }

  // ─────────────────────────────────────────────────────────────
  // Check coupon — Checkout
  // ─────────────────────────────────────────────────────────────

  Future<ApiCouponCheckResult?> checkCoupon({
    required String code,
    required double orderAmount,
  }) async {
    if (_checking) return null;

    _checking = true;
    _error = null;
    update();

    try {
      final response = await _repository.checkCoupon(
        code: code,
        orderAmount: orderAmount,
      );

      if (!response.isSuccess || response.data == null) {
        _error = response.message;
        update();
        return null;
      }

      return ApiCouponCheckResult.fromJson(response.data!);
    } finally {
      _checking = false;
      update();
    }
  }

  void clearError() {
    _error = null;
    update();
  }
}

// ─────────────────────────────────────────────────────────────
// Coupon check result
// ─────────────────────────────────────────────────────────────

class ApiCouponCheckResult {
  final bool valid;
  final double discountAmount;
  final String? message;

  const ApiCouponCheckResult({
    required this.valid,
    required this.discountAmount,
    this.message,
  });


  factory ApiCouponCheckResult.fromJson(Map<String, dynamic> json) {
    final rawDiscount = json['discount_amount'];

    double discount = 0;

    if (rawDiscount is num) {
      discount = rawDiscount.toDouble();
    } else if (rawDiscount != null) {
      discount = double.tryParse(rawDiscount.toString()) ?? 0;
    }

    final code = json['code']?.toString();

    return ApiCouponCheckResult(
      valid: code != null && code.isNotEmpty,
      discountAmount: discount,
      message: json['message']?.toString(),
    );
  }
}
