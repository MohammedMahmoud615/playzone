import 'package:playzone/features/notifications/domain/entities/notification_entity.dart';


enum NotificationStatus {
  initial,
  loading,
  success,
  failure,
}

class NotificationState {
  final NotificationStatus status;
  final List<NotificationEntity> notifications;
  final String? errorMessage;

  const NotificationState({
    this.status = NotificationStatus.initial,
    this.notifications = const [],
    this.errorMessage,
  });

  int get unreadCount {
    return notifications.where((item) => !item.isRead).length;
  }
}