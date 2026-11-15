import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:playzone/features/notifications/domain/repositories/notification_repository.dart';

import 'notification_event.dart';
import 'notification_state.dart';

class NotificationBloc
    extends Bloc<NotificationEvent, NotificationState> {
  final NotificationRepository repository;

  NotificationBloc({
    required this.repository,
  }) : super(const NotificationState()) {
    on<LoadNotifications>(_onLoadNotifications);
    on<MarkAllNotificationsAsRead>(_onMarkAllAsRead);
  }

  /// جلب الإشعارات.
  Future<void> _onLoadNotifications(
    LoadNotifications event,
    Emitter<NotificationState> emit,
  ) async {
    emit(
      NotificationState(
        status: NotificationStatus.loading,
        notifications: state.notifications,
      ),
    );

    try {
      final notifications =
          await repository.getNotifications();

      emit(
        NotificationState(
          status: NotificationStatus.success,
          notifications: notifications,
        ),
      );
    } catch (e) {
      emit(
        NotificationState(
          status: NotificationStatus.failure,
          notifications: state.notifications,
          errorMessage: e.toString(),
        ),
      );
    }
  }


  /// تحديد جميع الإشعارات كمقروءة.
  Future<void> _onMarkAllAsRead(
  MarkAllNotificationsAsRead event,
  Emitter<NotificationState> emit,
) async {
  try {
    await repository.markAllAsRead();

    final notifications = await repository.getNotifications();

    emit(
      NotificationState(
        status: NotificationStatus.success,
        notifications: notifications,
      ),
    );
  } catch (e) {
    emit(
      NotificationState(
        status: NotificationStatus.failure,
        notifications: state.notifications,
        errorMessage: e.toString(),
      ),
    );
  }
}
}