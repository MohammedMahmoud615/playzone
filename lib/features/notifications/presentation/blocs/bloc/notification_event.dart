abstract class NotificationEvent {}

/// جلب الإشعارات.
class LoadNotifications extends NotificationEvent {}

/// تحديد إشعار واحد كمقروء.
class MarkNotificationAsRead extends NotificationEvent {

  MarkNotificationAsRead();
}

/// تحديد الكل كمقروء.
class MarkAllNotificationsAsRead extends NotificationEvent {}