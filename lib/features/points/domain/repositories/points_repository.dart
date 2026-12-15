import '../../../../core/network/api_response.dart';
import '../../models/points_models.dart';

/// Contract between the points UI and its data source.
///
/// Today: [MockPointsRepository]. Tomorrow: an API implementation. The UI and
/// controller do not change when the source changes.
abstract class PointsRepository {
  Future<ApiResponse<PointsSummary>> getSummary();

  /// Ledger entries, newest first.
  Future<ApiResponse<List<PointsTransaction>>> getTransactions({int page = 1});
}
