import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter/foundation.dart';

class MessagingService {
  static final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  static final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  static Future<void> init() async {
    // Запрос разрешений
    NotificationSettings settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    // Получение и вывод токена FCM (всегда, независимо от разрешений)
    try {
      final token = await _messaging.getToken();
      debugPrint('═══════════════════════════════════════');
      debugPrint('🔑 FCM TOKEN:');
      debugPrint('═══════════════════════════════════════');
      debugPrint(token ?? 'null');
      debugPrint('═══════════════════════════════════════');
    } catch (e) {
      debugPrint('❌ Ошибка получения FCM токена: $e');
    }

    // Подписка на обновления токена
    _messaging.onTokenRefresh.listen((newToken) {
      debugPrint('═══════════════════════════════════════');
      debugPrint('🔄 FCM TOKEN ОБНОВЛЕН:');
      debugPrint('═══════════════════════════════════════');
      debugPrint(newToken);
      debugPrint('═══════════════════════════════════════');
    });

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      // Инициализация локальных уведомлений
      const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
      const iosSettings = DarwinInitializationSettings();
      const initSettings = InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      );

      await _notifications.initialize(
        initSettings,
        onDidReceiveNotificationResponse: _onNotificationTap,
      );

      // Обработка сообщений в foreground
      FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

      // Обработка сообщений при нажатии (когда приложение в фоне или закрыто)
      FirebaseMessaging.onMessageOpenedApp.listen(_handleBackgroundMessage);
    }
  }

  static void _handleForegroundMessage(RemoteMessage message) {
    _showNotification(message);
  }

  static void _handleBackgroundMessage(RemoteMessage message) {
    _showNotification(message);
  }

  static Future<void> _showNotification(RemoteMessage message) async {
    const androidDetails = AndroidNotificationDetails(
      'channel_id',
      'channel_name',
      channelDescription: 'Канал для уведомлений',
      importance: Importance.high,
      priority: Priority.high,
    );

    const iosDetails = DarwinNotificationDetails();
    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _notifications.show(
      message.hashCode,
      message.notification?.title ?? 'Уведомление',
      message.notification?.body ?? '',
      details,
    );
  }

  static void _onNotificationTap(NotificationResponse response) {
    // Обработка нажатия на уведомление
  }

  static Future<String?> getToken() async {
    return await _messaging.getToken();
  }
}

