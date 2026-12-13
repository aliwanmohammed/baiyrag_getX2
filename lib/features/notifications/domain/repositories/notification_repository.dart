import '../../../../core/network/api_response.dart';
import '../../models/notification_model.dart';

abstract class NotificationRepository {
  Future<ApiResponse<List<NotificationModel>>> getNotifications({
    bool? isRead,
    int perPage = 10,
  });

  Future<ApiResponse<NotificationModel>> getNotification(String id);

  Future<ApiResponse<void>> markAsRead(String id);

  Future<ApiResponse<void>> markAllAsRead();

  Future<ApiResponse<void>> deleteNotification(String id);
}
