import 'package:flutter_test/flutter_test.dart';
import 'package:kafo_hypermarket/core/network/api_response.dart';
import 'package:kafo_hypermarket/core/services/session_events.dart';
import 'package:kafo_hypermarket/features/auth/controllers/auth_controller.dart';
import 'package:kafo_hypermarket/features/auth/domain/repositories/auth_repository.dart';
import 'package:kafo_hypermarket/features/auth/models/user_model.dart';
import 'package:kafo_hypermarket/features/points/controllers/points_controller.dart';
import 'package:kafo_hypermarket/features/points/data/repositories/mock_points_repository.dart';
import 'package:kafo_hypermarket/features/points/models/points_models.dart';

class _FakeAuthRepository implements AuthRepository {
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
  Future<ApiResponse<void>> logout() async => ApiResponse.success(null);
}

void main() {
  test('guest does not load points', () async {
    final auth = AuthController(_FakeAuthRepository());
    final controller = PointsController(
      const MockPointsRepository(),
      auth,
      previewWithoutLogin: false,
    );

    await controller.load();

    expect(controller.hasData, isFalse);
    expect(controller.isLoading, isFalse);
  });

  test('debug preview loads mock data without a login', () async {
    final auth = AuthController(_FakeAuthRepository());
    final controller = PointsController(
      const MockPointsRepository(),
      auth,
      previewWithoutLogin: true,
    );

    await controller.load();

    expect(controller.hasData, isTrue);
    expect(controller.summary!.balance, greaterThan(0));
    expect(controller.transactions, isNotEmpty);
  });

  test('mock repository returns a consistent summary and ledger', () async {
    const repository = MockPointsRepository();

    final summary = (await repository.getSummary()).data!;
    final ledger = (await repository.getTransactions()).data!;

    expect(summary.balance, greaterThan(0));
    expect(summary.tierProgress, inInclusiveRange(0, 1));
    expect(summary.isTopTier, isFalse);
    expect(ledger, isNotEmpty);
    // Newest first.
    for (var i = 1; i < ledger.length; i++) {
      expect(
        ledger[i - 1].createdAt.isAfter(ledger[i].createdAt),
        isTrue,
      );
    }
    expect(
      ledger.where((t) => t.type == PointsTransactionType.redeem).every(
            (t) => !t.isCredit,
          ),
      isTrue,
    );
  });

  test('clearUserData drops wallet data and notifies via SessionEvents', () {
    final auth = AuthController(_FakeAuthRepository());
    final controller = PointsController(
      const MockPointsRepository(),
      auth,
      previewWithoutLogin: true,
    );
    controller.onInit();

    SessionEvents.notifyUserDataCleared();

    expect(controller.hasData, isFalse);
    expect(controller.transactions, isEmpty);

    controller.onClose();
  });
}
