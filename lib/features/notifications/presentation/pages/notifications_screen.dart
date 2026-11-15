
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:playzone/features/notifications/presentation/blocs/bloc/notification_bloc.dart';
import 'package:playzone/features/notifications/presentation/blocs/bloc/notification_event.dart';
import 'package:playzone/features/notifications/presentation/blocs/bloc/notification_state.dart';

import '../widgets/notification_item.dart';

class NotificationsScreen extends StatelessWidget {
  final Future<void> Function(String bookingId)? onOpenBooking;

  const NotificationsScreen({
    super.key,
    this.onOpenBooking,
  });

  @override
  Widget build(BuildContext context) {
    // نستخدم NotificationBloc الذي تم تمريره من HomePage.
    // لا ننشئ نسخة جديدة هنا.
    return _NotificationsView(
      onOpenBooking: onOpenBooking,
    );
  }
}

class _NotificationsView extends StatefulWidget {
  final Future<void> Function(String bookingId)? onOpenBooking;

  const _NotificationsView({
    required this.onOpenBooking,
  });

  @override
  State<_NotificationsView> createState() =>
      _NotificationsViewState();
}

class _NotificationsViewState extends State<_NotificationsView> {
  bool _markAllSent = false;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<NotificationBloc, NotificationState>(
      listener: (context, state) {
        // بعد تحميل الإشعارات، نحدد جميع غير المقروءة كمقروءة.
        if (!_markAllSent &&
            state.status == NotificationStatus.success &&
            state.unreadCount > 0) {
          _markAllSent = true;

          context.read<NotificationBloc>().add(
                MarkAllNotificationsAsRead(),
              );
        }

        // إظهار رسالة عند حدوث خطأ.
        if (state.status == NotificationStatus.failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage ?? 'حدث خطأ'),
            ),
          );
        }
      },
      builder: (context, state) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            appBar: AppBar(
              title: Text(
                state.unreadCount > 0
                    ? 'الإشعارات (${state.unreadCount})'
                    : 'الإشعارات',
              ),
            ),
            body: _buildBody(context, state),
          ),
        );
      },
    );
  }

  Widget _buildBody(
    BuildContext context,
    NotificationState state,
  ) {
    // حالة تحميل الإشعارات.
    if (state.status == NotificationStatus.loading &&
        state.notifications.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    // حالة حدوث خطأ.
    if (state.status == NotificationStatus.failure &&
        state.notifications.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline,
                size: 48,
              ),
              const SizedBox(height: 12),
              const Text('تعذر تحميل الإشعارات'),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () {
                  context.read<NotificationBloc>().add(
                        LoadNotifications(),
                      );
                },
                child: const Text('إعادة المحاولة'),
              ),
            ],
          ),
        ),
      );
    }

    // حالة عدم وجود إشعارات.
    if (state.notifications.isEmpty) {
      return RefreshIndicator(
        onRefresh: () async {
          context.read<NotificationBloc>().add(
                LoadNotifications(),
              );

          await Future<void>.delayed(
            const Duration(milliseconds: 500),
          );
        },
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: const [
            SizedBox(height: 130),
            Icon(
              Icons.notifications_none,
              size: 75,
              color: Colors.grey,
            ),
            SizedBox(height: 15),
            Center(
              child: Text('لا توجد إشعارات حتى الآن'),
            ),
          ],
        ),
      );
    }

    // عرض قائمة الإشعارات.
    return RefreshIndicator(
      onRefresh: () async {
        context.read<NotificationBloc>().add(
              LoadNotifications(),
            );

        await Future<void>.delayed(
          const Duration(milliseconds: 500),
        );
      },
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: ListView.builder(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(vertical: 8),
          itemCount: state.notifications.length,
          itemBuilder: (context, index) {
            final notification = state.notifications[index];
        
            return NotificationItem(
              notification: notification,
            );
          },
        ),
      ),
    );
  }
}
