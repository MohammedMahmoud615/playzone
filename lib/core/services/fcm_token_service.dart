
import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:playzone/firebase_options.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// خدمة الإشعارات المحلية.
final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();

/// معرف قناة الإشعارات.
const AndroidNotificationChannel playzoneChannel =
    AndroidNotificationChannel(
  'playzone_channel',
  'إشعارات Playzone',
  description: 'إشعارات الحجوزات والتذكيرات',
  importance: Importance.max,
  playSound: true,
  enableVibration: true,
);

/// استقبال رسائل Firebase في الخلفية.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(
  RemoteMessage message,
) async {
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

}

class FcmService {
  final SupabaseClient _supabase;

  StreamSubscription<String>? _tokenSubscription;
  StreamSubscription? _authSubscription;
  StreamSubscription<RemoteMessage>? _messageSubscription;

  FcmService({
    required SupabaseClient supabase,
  }) : _supabase = supabase;

  /// تهيئة الإشعارات.
  Future<void> initialize() async {
    // تسجيل معالج الخلفية.
    FirebaseMessaging.onBackgroundMessage(
      firebaseMessagingBackgroundHandler,
    );

    // تهيئة الإشعارات المحلية.
    await _initializeLocalNotifications();

  
    await FirebaseMessaging.instance
        .setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );

    _messageSubscription =
        FirebaseMessaging.onMessage.listen(
      (RemoteMessage message) async {

        // منع تكرار الإشعار إذا كانت الرسالة تحتوي
        // على notification؛ لأن Android يعرضها تلقائياً
        // مع إعدادات foreground presentation.
        if (message.notification == null) {
          await _showLocalNotification(message);
        }
      },
      onError: (error) {
      },
    );

    // مراقبة تغير FCM Token.
    _tokenSubscription =
        FirebaseMessaging.instance.onTokenRefresh.listen(
      (newToken) {
        _saveTokenSafely(newToken);
      },
      onError: (error) {
      },
    );

    // مراقبة تسجيل دخول المستخدم.
    _authSubscription =
        _supabase.auth.onAuthStateChange.listen(
      (authState) {
        if (authState.event == AuthChangeEvent.signedIn) {
          _saveTokenSafely();
        }
      },
    );

    // حفظ الرمز إذا كان المستخدم مسجل الدخول.
    await _saveTokenSafely();
  }

  /// تهيئة الإشعارات المحلية.
  Future<void> _initializeLocalNotifications() async {
    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const initializationSettings = InitializationSettings(
      android: androidSettings,
    );

await flutterLocalNotificationsPlugin.initialize(
  settings: initializationSettings,
);

    final androidPlugin =
        flutterLocalNotificationsPlugin
            .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin>();

    await androidPlugin?.createNotificationChannel(
      playzoneChannel,
    );

    // طلب إذن الإشعارات على Android 13 وما بعده.
    await androidPlugin?.requestNotificationsPermission();
  }

  /// عرض إشعار محلي.
  Future<void> _showLocalNotification(
    RemoteMessage message,
  ) async {
    final notification = message.notification;

    final title =
        notification?.title ??
        message.data['title']?.toString() ??
        'Playzone';

    final body =
        notification?.body ??
        message.data['body']?.toString() ??
        'لديك إشعار جديد';

  const AndroidNotificationDetails androidDetails =
    AndroidNotificationDetails(
  'playzone_channel',
  'إشعارات Playzone',
  channelDescription: 'إشعارات الحجوزات والتذكيرات',
  importance: Importance.max,
  priority: Priority.max,
  playSound: true,
  enableVibration: true,
);

    const notificationDetails = NotificationDetails(
      android: androidDetails,
    );

  await flutterLocalNotificationsPlugin.show(
  id: message.messageId?.hashCode ??
      DateTime.now().millisecondsSinceEpoch.remainder(100000),
  title: title,
  body: body,
  notificationDetails: notificationDetails,
);
  }

  /// الحصول على الرمز وحفظه في Supabase.
  Future<void> _saveTokenSafely([String? newToken]) async {
    try {
      final user = _supabase.auth.currentUser;

      if (user == null) {
      
        return;
      }

      final token =
          newToken ?? await FirebaseMessaging.instance.getToken();

      if (token == null || token.isEmpty) {
        return;
      }

      final result = await _supabase
          .from('profiles')
          .update({
            'fcm_token': token,
          })
          .eq('id', user.id)
          .select('id')
          .maybeSingle();

      if (result == null) {
      
        return;
      }

    
    } catch (e) {
    }
  }

  /// إلغاء الاشتراكات.
  void dispose() {
    _tokenSubscription?.cancel();
    _authSubscription?.cancel();
    _messageSubscription?.cancel();
  }
}
