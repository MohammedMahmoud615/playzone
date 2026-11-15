import 'package:playzone/features/notifications/data/data_sources/notification_remote_data_source.dart';

import '../../domain/entities/notification_entity.dart';
import '../../domain/repositories/notification_repository.dart';

class NotificationRepositoryImpl
    implements NotificationRepository {
  final NotificationRemoteDataSource remoteDataSource;

  NotificationRepositoryImpl({
    required this.remoteDataSource,
  });

  @override
  Future<List<NotificationEntity>> getNotifications() {
    return remoteDataSource.getNotifications();
  }


  @override
  Future<void> markAllAsRead() {
    return remoteDataSource.markAllAsRead();
  }
}