import 'package:flutter_test/flutter_test.dart';
import 'package:kafo_hypermarket/core/network/api_response.dart';
import 'package:kafo_hypermarket/core/services/session_events.dart';
import 'package:kafo_hypermarket/features/auth/controllers/auth_controller.dart';
import 'package:kafo_hypermarket/features/auth/domain/repositories/auth_repository.dart';
import 'package:kafo_hypermarket/features/auth/models/user_model.dart';

class _FakeAuthRepository implements AuthRepository {
  _FakeAuthRepository({this.logoutError = false});

  final bool logoutError;

  @override
  Future<UserModel?> loadStoredUser() async => null;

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
  tearDown(() {
    SessionEvents.onSessionExpired = null;
  });

  test('logout notifies user-scoped listeners, even if the server call fails',
      () async {
    var cleared = 0;
    void listener() => cleared++;
    SessionEvents.addUserDataClearedListener(listener);

    final controller = AuthController(_FakeAuthRepository(logoutError: true));
    await controller.logout();

    expect(cleared, 1);
    expect(controller.isLoggedIn, isFalse);

    SessionEvents.removeUserDataClearedListener(listener);
    controller.onClose();
  });

  test('network-layer session expiry reaches AuthController and listeners', () {
    var cleared = 0;
    void listener() => cleared++;
    SessionEvents.addUserDataClearedListener(listener);

    final controller = AuthController(_FakeAuthRepository());
    controller.onInit(); // registers SessionEvents.onSessionExpired

    SessionEvents.notifySessionExpired();

    expect(cleared, 1);
    expect(controller.isLoggedIn, isFalse);
    expect(controller.pendingRedirect, isNull);

    SessionEvents.removeUserDataClearedListener(listener);
    controller.onClose();
    expect(SessionEvents.onSessionExpired, isNull);
  });

  test('a listener is registered once and can be removed', () {
    var cleared = 0;
    void listener() => cleared++;

    SessionEvents.addUserDataClearedListener(listener);
    SessionEvents.addUserDataClearedListener(listener);
    SessionEvents.notifyUserDataCleared();
    expect(cleared, 1);

    SessionEvents.removeUserDataClearedListener(listener);
    SessionEvents.notifyUserDataCleared();
    expect(cleared, 1);
  });

  test('a throwing listener does not stop the others', () {
    var reached = false;
    void bad() => throw StateError('boom');
    void good() => reached = true;

    SessionEvents.addUserDataClearedListener(bad);
    SessionEvents.addUserDataClearedListener(good);
    SessionEvents.notifyUserDataCleared();

    expect(reached, isTrue);

    SessionEvents.removeUserDataClearedListener(bad);
    SessionEvents.removeUserDataClearedListener(good);
  });
}
