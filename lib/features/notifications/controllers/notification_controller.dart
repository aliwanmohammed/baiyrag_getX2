import 'package:get/get.dart';

import '../../../app/localization/lang.dart';
import '../../../core/design_system/components/feedback/app_error_message.dart';
import '../../../core/services/session_events.dart';
import '../domain/repositories/notification_repository.dart';
import '../models/notification_model.dart';

class NotificationController extends GetxController {
  NotificationController(this._repository);

  final NotificationRepository _repository;

  final List<NotificationModel> _notifications = [];

  List<NotificationModel> get notifications =>
      List<NotificationModel>.unmodifiable(_notifications);

  bool _loading = false;
  bool get loading => _loading;

  bool _actionInProgress = false;
  bool get actionInProgress => _actionInProgress;

  String? _error;
  String? get error => _error;

  /// Incremented on logout so a late response is ignored.
  int _epoch = 0;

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

  /// Drops the signed-out user's notifications.
  void clearUserData() {
    _epoch++;
    _notifications.clear();
    _loading = false;
    _actionInProgress = false;
    _error = null;
    update();
  }

  int get unreadCount =>
      _notifications.where((notification) => !notification.isRead).length;

  Future<void> load({bool showLoading = true}) async {
    if (_loading) return;

    final epoch = _epoch;
    _loading = showLoading;
    _error = null;
    if (showLoading) update();

    try {
      final response = await _repository.getNotifications(
        perPage: 10,
      );

      // Logged out while the request was in flight.
      if (epoch != _epoch) return;

      if (response.isSuccess) {
        _notifications
          ..clear()
          ..addAll(response.data ?? const []);
        _error = null;
      } else {
        _error = AppErrorMessage.from(
          message: response.message,
          statusCode: response.statusCode,
          fallback: lang.t('notifications_load_error'),
        );
      }
    } catch (_) {
      _error = lang.t('notifications_load_error');
    } finally {
      _loading = false;
      update();
    }
  }

  Future<bool> markAsRead(NotificationModel notification) async {
    if (notification.isRead || _actionInProgress) return true;

    _actionInProgress = true;
    update();

    try {
      final response = await _repository.markAsRead(notification.id);
      if (!response.isSuccess) return false;

      final index = _notifications.indexWhere((item) => item.id == notification.id);
      if (index >= 0) {
        _notifications[index] = _notifications[index].copyWith(
          isRead: true,
          readAt: DateTime.now(),
        );
      }
      return true;
    } finally {
      _actionInProgress = false;
      update();
    }
  }

  Future<bool> markAllAsRead() async {
    if (unreadCount == 0 || _actionInProgress) return true;

    _actionInProgress = true;
    update();

    try {
      final response = await _repository.markAllAsRead();
      if (!response.isSuccess) return false;

      for (var i = 0; i < _notifications.length; i++) {
        if (!_notifications[i].isRead) {
          _notifications[i] = _notifications[i].copyWith(
            isRead: true,
            readAt: DateTime.now(),
          );
        }
      }
      return true;
    } finally {
      _actionInProgress = false;
      update();
    }
  }

  Future<bool> delete(NotificationModel notification) async {
    if (_actionInProgress) return false;

    _actionInProgress = true;
    update();

    try {
      final response = await _repository.deleteNotification(notification.id);
      if (!response.isSuccess) return false;

      _notifications.removeWhere((item) => item.id == notification.id);
      return true;
    } finally {
      _actionInProgress = false;
      update();
    }
  }
}
