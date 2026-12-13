import 'package:kafo_hypermarket/app/localization/lang.dart';
import 'package:get/get.dart';
import 'package:kafo_hypermarket/core/services/secure_storage_service.dart';
import 'package:kafo_hypermarket/core/services/session_events.dart';

import '../domain/repositories/address_repository.dart';
import '../models/address_model.dart';

class AddressController extends GetxController {
  AddressController(this._repository);

  final AddressRepository _repository;

  List<AddressModel> _addresses = [];

  /// Incremented on logout so a response that arrives afterwards is ignored.
  int _epoch = 0;

  bool _loading = false;

  bool _actionLoading = false;
  String? _selectedAddressId;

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

  /// Drops the signed-out user's addresses and selection.
  void clearUserData() {
    _epoch++;
    _addresses = [];
    _selectedAddressId = null;
    _loading = false;
    _actionLoading = false;
    update();
  }

  bool get loading => _loading;
  bool get actionLoading => _actionLoading;

  List<AddressModel> get addresses => _addresses;

  AddressModel? get selectedAddress {
    if (_addresses.isEmpty) return null;

    if (_selectedAddressId != null) {
      for (final address in _addresses) {
        if (address.id == _selectedAddressId) return address;
      }
    }

    for (final address in _addresses) {
      if (address.isDefault) return address;
    }

    return _addresses.first;
  }

  void selectAddress(String id) {
    if (!_addresses.any((address) => address.id == id)) return;
    if (_selectedAddressId == id) return;
    _selectedAddressId = id;
    update();
  }

  Future<void> loadAddresses() async {
    final token = await SecureStorageService.instance.readToken();

    if (token == null || token.isEmpty) {
      return;
    }

    if (_loading) return;

    final epoch = _epoch;
    _loading = true;
    update();

    try {
      final response = await _repository.getLocations();

      // Logged out while the request was in flight.
      if (epoch != _epoch) return;

      if (response.isSuccess && response.data != null) {
        _addresses = response.data!;
        if (_selectedAddressId != null &&
            !_addresses.any((address) => address.id == _selectedAddressId)) {
          _selectedAddressId = null;
        }
      }
    } finally {
      _loading = false;
      update();
    }
  }

  Future<String?> addAddress({
    required String title,
    required String address,
    double? latitude,
    double? longitude,
    bool isDefault = false,
  }) async {
    if (_actionLoading) return null;
    _actionLoading = true;
    update();

    try {
      final response = await _repository.createLocation(
        title: title,
        address: address,
        latitude: latitude,
        longitude: longitude,
        isDefault: isDefault,
      );

      if (!response.isSuccess) {
        return response.message.isNotEmpty
            ? response.message
            : lang.t('add_address_error');
      }

      await loadAddresses();
      return null;
    } finally {
      _actionLoading = false;
      update();
    }
  }

  Future<String?> editAddress({
    required String id,
    required String title,
    required String address,
    double? latitude,
    double? longitude,
    bool isDefault = false,
  }) async {
    if (_actionLoading) return null;
    _actionLoading = true;
    update();

    try {
      final response = await _repository.updateLocation(
        id: id,
        title: title,
        address: address,
        latitude: latitude,
        longitude: longitude,
        isDefault: isDefault,
      );

      if (!response.isSuccess) {
        return response.message.isNotEmpty
            ? response.message
            : lang.t('edit_address_error');
      }

      await loadAddresses();
      return null;
    } finally {
      _actionLoading = false;
      update();
    }
  }

  Future<bool> deleteAddress(String id) async {
    if (_actionLoading) return false;
    _actionLoading = true;
    update();

    try {
      final response = await _repository.deleteLocation(id);

      if (!response.isSuccess) {
        return false;
      }

      await loadAddresses();
      return true;
    } finally {
      _actionLoading = false;
      update();
    }
  }

  Future<bool> setDefault(String id) async {
    if (_actionLoading) return false;

    AddressModel? address;
    for (final item in _addresses) {
      if (item.id == id) {
        address = item;
        break;
      }
    }

    if (address == null) return false;

    _actionLoading = true;
    update();

    try {
      final response = await _repository.updateLocation(
        id: id,
        title: address.title,
        address: address.address,
        latitude: address.latitude,
        longitude: address.longitude,
        isDefault: true,
      );

      if (!response.isSuccess) {
        return false;
      }

      await loadAddresses();
      return true;
    } finally {
      _actionLoading = false;
      update();
    }
  }
}
