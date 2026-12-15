import '../../../../core/network/api_response.dart';
import '../../domain/repositories/points_repository.dart';
import '../../models/points_models.dart';

/// LOCAL, offline stand-in for the future points API (development only).
///
/// Used only when `AppFeatures.pointsUseMockData` is true (debug builds).
/// Numbers are invented; never show them to real customers.
class MockPointsRepository implements PointsRepository {
  const MockPointsRepository();

  static const Duration _latency = Duration(milliseconds: 450);

  @override
  Future<ApiResponse<PointsSummary>> getSummary() async {
    await Future<void>.delayed(_latency);
    final now = DateTime.now();
    return ApiResponse.success(
      PointsSummary(
        balance: 1250,
        redeemableValue: 125,
        lifetimeEarned: 1830,
        tierId: 'silver',
        nextTierId: 'gold',
        pointsToNextTier: 670,
        tierProgress: 1830 / 2500,
        expiringPoints: 150,
        expiringAt: now.add(const Duration(days: 20)),
      ),
    );
  }

  @override
  Future<ApiResponse<List<PointsTransaction>>> getTransactions({
    int page = 1,
  }) async {
    await Future<void>.delayed(_latency);
    if (page > 1) return ApiResponse.success(const <PointsTransaction>[]);

    final now = DateTime.now();
    return ApiResponse.success(<PointsTransaction>[
      PointsTransaction(
        id: 't7',
        type: PointsTransactionType.earn,
        points: 85,
        createdAt: now.subtract(const Duration(days: 2)),
        orderNumber: '2041',
      ),
      PointsTransaction(
        id: 't6',
        type: PointsTransactionType.redeem,
        points: -300,
        createdAt: now.subtract(const Duration(days: 5)),
        orderNumber: '2033',
      ),
      PointsTransaction(
        id: 't5',
        type: PointsTransactionType.bonus,
        points: 100,
        createdAt: now.subtract(const Duration(days: 9)),
      ),
      PointsTransaction(
        id: 't4',
        type: PointsTransactionType.earn,
        points: 120,
        createdAt: now.subtract(const Duration(days: 14)),
        orderNumber: '2018',
      ),
      PointsTransaction(
        id: 't3',
        type: PointsTransactionType.expire,
        points: -40,
        createdAt: now.subtract(const Duration(days: 25)),
      ),
      PointsTransaction(
        id: 't2',
        type: PointsTransactionType.refund,
        points: 30,
        createdAt: now.subtract(const Duration(days: 31)),
        orderNumber: '2009',
      ),
      PointsTransaction(
        id: 't1',
        type: PointsTransactionType.adjustment,
        points: 50,
        createdAt: now.subtract(const Duration(days: 40)),
      ),
    ]);
  }
}
