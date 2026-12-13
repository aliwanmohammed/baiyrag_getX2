import '../../../../core/network/api_response.dart';
import '../../models/notification_model.dart';
import '../../domain/repositories/notification_repository.dart';
import '../datasources/notification_remote_datasource.dart';

class NotificationRepositoryImpl implements NotificationRepository {
  NotificationRepositoryImpl(this.remote);

  final NotificationRemoteDataSource remote;

  @override
  Future<ApiResponse<List<NotificationModel>>> getNotifications({
    bool? isRead,
    int perPage = 10,
  }) {
    return remote.fetchNotifications(
      isRead: isRead,
      perPage: perPage,
    );
  }

  @override
  Future<ApiResponse<NotificationModel>> getNotification(String id) {
    return remote.fetchNotification(id);
  }

  @override
  Future<ApiResponse<void>> markAsRead(String id) {
    return remote.markAsRead(id);
  }

  @override
  Future<ApiResponse<void>> markAllAsRead() {
    return remote.markAllAsRead();
  }

  @override
  Future<ApiResponse<void>> deleteNotification(String id) {
    return remote.deleteNotification(id);
  }
}
