import 'package:kafo_hypermarket/core/network/api_response.dart';
import 'package:kafo_hypermarket/features/auth/controllers/auth_controller.dart';
import 'package:kafo_hypermarket/features/auth/domain/repositories/auth_repository.dart';
import 'package:kafo_hypermarket/features/auth/models/user_model.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeAuthRepository implements AuthRepository {
  _FakeAuthRepository({this.restoreError = false, this.logoutError = false});

  final bool restoreError;
  final bool logoutError;

  @override
  Future<UserModel?> loadStoredUser() async {
    if (restoreError) throw StateError('restore failed');
    return null;
  }

  @override
  Future<ApiResponse<UserModel>> login({
    required String email,
    required String password,
  }) async =>
      ApiResponse.failure('not implemented');

  @override
  Future<ApiResponse<UserModel>> register({
    required String name,
    required String phone,
    required String email,
    required String password,
    required String passwordConfirmation,
    String role = 'customer',
  }) async =>
      ApiResponse.failure('not implemented');

  @override
  Future<ApiResponse<void>> logout() async {
    if (logoutError) throw StateError('logout failed');
    return ApiResponse.success(null);
  }
}

void main() {
  test('session restore completes for a guest', () async {
    final controller = AuthController(_FakeAuthRepository());

    await controller.initSession();

    expect(controller.sessionInitialized, isTrue);
    expect(controller.isLoggedIn, isFalse);

    controller.onClose();
  });

  test('logout clears local auth state even when the server request fails',
      () async {
    final controller = AuthController(_FakeAuthRepository(logoutError: true));

    await controller.logout();

    expect(controller.isLoggedIn, isFalse);

    controller.onClose();
  });

  test('session restore failure does not leave splash waiting forever',
      () async {
    final controller = AuthController(
      _FakeAuthRepository(restoreError: true),
    );

    await controller.initSession();

    expect(controller.sessionInitialized, isTrue);
    expect(controller.isLoggedIn, isFalse);

    controller.onClose();
  });
}
