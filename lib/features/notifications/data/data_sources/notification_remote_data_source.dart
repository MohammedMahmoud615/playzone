import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/notification_model.dart';

class NotificationRemoteDataSource {
  final SupabaseClient supabase;

  NotificationRemoteDataSource({
    required this.supabase,
  });

  /// جلب إشعارات المستخدم الحالي.
  Future<List<NotificationModel>> getNotifications() async {
    final user = supabase.auth.currentUser;

    if (user == null) {
      throw Exception('يجب تسجيل الدخول أولاً');
    }

    final response = await supabase
        .from('notifications')
        .select(
          'id,user_id,title,body,type,data,is_read,created_at',
        )
        .eq('user_id', user.id)
        .order('created_at', ascending: false);

    return response.map<NotificationModel>((json) {
      return NotificationModel.fromJson(
        Map<String, dynamic>.from(json),
      );
    }).toList();
  }


  Future<void> markAllAsRead() async {
    final user = supabase.auth.currentUser;

    if (user == null) {
      throw Exception('يجب تسجيل الدخول أولاً');
    }

    await supabase
        .from('notifications')
        .update({
          'is_read': true,
        })
        .eq('user_id', user.id)
        .eq('is_read', false);
  }
}