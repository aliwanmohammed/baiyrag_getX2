import '../../../../core/api/api_endpoints.dart';
import '../../../../core/datasource/base_remote_datasource.dart';
import '../../../../core/network/api_response.dart';
import '../../../../core/utils/json_parser.dart';
import '../../models/notification_model.dart';

class NotificationRemoteDataSource extends BaseRemoteDataSource {
  NotificationRemoteDataSource(super.dio);

  Future<ApiResponse<List<NotificationModel>>> fetchNotifications({
    bool? isRead,
    int perPage = 10,
  }) {
    return getPaginated<List<NotificationModel>>(
      ApiEndpoints.notifications,
      query: {
        'paginate': false,
        'per_page': perPage,
        if (isRead != null) 'is_read': isRead,
      },
      parser: (json) => JsonParser.list(
        json,
        (item) => NotificationModel.fromJson(
          JsonParser.map(item),
        ),
      ),
    );
  }

  Future<ApiResponse<NotificationModel>> fetchNotification(String id) {
    return getEnvelope<NotificationModel>(
      ApiEndpoints.notification(id),
      parser: (json) => NotificationModel.fromJson(
        JsonParser.map(json),
      ),
    );
  }

  Future<ApiResponse<void>> markAsRead(String id) {
    return patchVoid(ApiEndpoints.markNotificationRead(id));
  }

  Future<ApiResponse<void>> markAllAsRead() {
    return patchVoid(ApiEndpoints.markAllNotificationsRead);
  }

  Future<ApiResponse<void>> deleteNotification(String id) {
    return deleteEnvelope(ApiEndpoints.notification(id));
  }
}
