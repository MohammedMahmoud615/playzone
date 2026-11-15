import '../entities/notification_entity.dart';

abstract class NotificationRepository {
  /// جلب جميع إشعارات المستخدم.
  Future<List<NotificationEntity>> getNotifications();

  
  /// تحديد جميع الإشعارات كمقروءة.
  Future<void> markAllAsRead();
}