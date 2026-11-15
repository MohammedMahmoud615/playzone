import 'package:flutter/material.dart';
import '../../domain/entities/notification_entity.dart';

class NotificationItem extends StatelessWidget {
  final NotificationEntity notification;

  const NotificationItem({
    super.key,
    required this.notification,
  });

  // دالة لاختيار الأيقونة المناسبة لباقي الأنواع
  IconData _getIcon() {
    switch (notification.type) {
      case 'booking_reminder_24h':
      case 'booking_reminder_1h':
        return Icons.sports_soccer;

      case 'return_after_7_days':
        return Icons.waving_hand_outlined;

      default:
        return Icons.notifications_active_outlined;
    }
  }

  String _formatDate(DateTime date) {
    final local = date.toLocal();
    final day = local.day.toString().padLeft(2, '0');
    final month = local.month.toString().padLeft(2, '0');
    final year = local.year;
    return '$day/$month/$year';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isUnread = !notification.isRead;
    
    // استخدام الصورة بدلاً من أيقونة البوق (owner_announcement)
    final bool useImageForAnnouncement = notification.type == 'owner_announcement';

    return Material(
      color: isUnread
          ? theme.colorScheme.primaryContainer.withValues(alpha: 0.12)
          : theme.colorScheme.surface,
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Card(
              elevation: 1,
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // الأيقونة أو الصورة بناءً على نوع الإشعار
                Container(
                  padding: EdgeInsets.all(1),
                      decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: Colors.green,
              width: 2,
            ),
                      ),
                  child: CircleAvatar(
                    radius: 22,
                    backgroundColor: isUnread
                        ? theme.colorScheme.primary.withValues(alpha: 0.2)
                        : theme.colorScheme.surfaceContainerHighest,
                    child: useImageForAnnouncement
                        ? ClipOval(
                            child: Image.asset(
                              'assets/images/images.png',
                              width: 44,
                              height: 44,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Icon(
                                  Icons.campaign_outlined,
                                  color: theme.colorScheme.onSurfaceVariant,
                                  size: 20,
                                );
                              },
                            ),
                          )
                        : Icon(
                            _getIcon(),
                            color: isUnread
                                ? theme.colorScheme.primary
                                : theme.colorScheme.onSurfaceVariant,
                            size: 20,
                          ),
                  ),
                ),
                const SizedBox(width: 14),
                      
                // النصوص والتفاصيل
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              notification.title,
                              style: theme.textTheme.bodyLarge
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            _formatDate(notification.createdAt),
                            style: theme.textTheme.labelSmall
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        notification.body,
                        style: theme.textTheme.bodyMedium
                      ),
                    ],
                  ),
                ),
                      
                // مؤشر غير المقروء (نقطة)
                if (isUnread) ...[
                  const SizedBox(width: 12),
                  Center(
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}