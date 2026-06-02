import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/medicine.dart';

class NotificationService {
  static final _localNotif = FlutterLocalNotificationsPlugin();
  static final _fcm        = FirebaseMessaging.instance;

  static const _doseChannelId    = 'dose_reminders';
  static const _stockChannelId   = 'stock_alerts';
  static const _caregiverChannel = 'caregiver_alerts';

  static Future<void> initialize() async {
    tz_data.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Asia/Karachi'));

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: androidInit);

    await _localNotif.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    await _createChannels();

    await _fcm.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    final token = await _fcm.getToken();
    if (token != null) await _saveFCMToken(token);
    _fcm.onTokenRefresh.listen(_saveFCMToken);
    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);
    FirebaseMessaging.onMessageOpenedApp.listen(_handleMessageOpenedApp);
  }

  static Future<void> scheduleDoseReminders(Medicine med) async {
    await cancelMedicineReminders(med.id);

    final prefs  = await SharedPreferences.getInstance();
    final langEn = (prefs.getString('language') ?? 'en') == 'en';
    final now    = DateTime.now();
    int notifId  = med.id.hashCode.abs() % 100000;

    for (final time in med.times) {
      for (int day = 0; day < 30; day++) {
        final scheduled = DateTime(
          now.year, now.month, now.day + day,
          time.hour, time.minute,
        );
        if (scheduled.isBefore(now)) continue;

        final title = langEn
            ? '💊 Time for ${med.name}'
            : '💊 دوائی کا وقت: ${med.name}';
        final body = langEn
            ? 'Take ${med.dosage} now. Tap to confirm.'
            : '${med.dosage} ابھی لیں۔';

        await _localNotif.zonedSchedule(
          notifId++,
          title,
          body,
          tz.TZDateTime.from(scheduled, tz.local),
          // ✅ FIXED: removed payload parameter (not supported in newer versions)
          NotificationDetails(
            android: AndroidNotificationDetails(
              _doseChannelId,
              'Dose Reminders',
              channelDescription: 'Medication dose reminders',
              importance: Importance.max,
              priority: Priority.high,
              fullScreenIntent: true,
              actions: [
                const AndroidNotificationAction('TAKE',  '✅ Taken'),
                const AndroidNotificationAction('SKIP',  '❌ Skip'),
                const AndroidNotificationAction('SNOOZE','⏰ Snooze 15min'),
              ],
            ),
          ),
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
          uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
        );
      }
    }
  }

  static Future<void> showLowStockAlert(Medicine med) async {
    final prefs  = await SharedPreferences.getInstance();
    final langEn = (prefs.getString('language') ?? 'en') == 'en';

    await _localNotif.show(
      med.id.hashCode.abs() % 100000 + 50000,
      langEn
          ? '⚠️ Low Stock: ${med.name}'
          : '⚠️ کم اسٹاک: ${med.name}',
      langEn
          ? '${med.currentStock} pills left — ${med.daysRemaining} days supply.'
          : '${med.currentStock} گولیاں باقی — ${med.daysRemaining} دن کی سپلائی۔',
      const NotificationDetails(
        android: AndroidNotificationDetails(
          _stockChannelId,
          'Stock Alerts',
          channelDescription: 'Low stock and restock reminders',
          importance: Importance.high,
          priority: Priority.high,
          color: Color(0xFFE53935),
        ),
      ),
    );
  }

  static Future<void> scheduleRestockAlert(Medicine med) async {
    final runOutDate = med.estimatedRunOut;
    final alertDate  = runOutDate.subtract(const Duration(days: 3));
    if (alertDate.isBefore(DateTime.now())) return;

    await _localNotif.zonedSchedule(
      med.id.hashCode.abs() % 100000 + 60000,
      '📦 Restock ${med.name} Soon',
      'You have ${med.daysRemaining} days of ${med.name} left.',
      tz.TZDateTime.from(alertDate, tz.local),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          _stockChannelId,
          'Stock Alerts',
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
      UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  static Future<void> sendCaregiverMissedAlert({
    required String patientName,
    required String medicineName,
  }) async {
    await _localNotif.show(
      DateTime.now().millisecondsSinceEpoch % 100000,
      '🔔 Missed Dose Alert',
      '$patientName missed $medicineName.',
      const NotificationDetails(
        android: AndroidNotificationDetails(
          _caregiverChannel,
          'Caregiver Alerts',
          importance: Importance.max,
          priority: Priority.high,
        ),
      ),
    );
  }

  static Future<void> cancelMedicineReminders(String medicineId) async {
    final base = medicineId.hashCode.abs() % 100000;
    for (int i = base; i < base + 200; i++) {
      await _localNotif.cancel(i);
    }
  }

  static Future<bool> sendSMS({
    required String phoneNumber,
    required String medicineName,
    required bool langEn,
  }) async {
    final message = langEn
        ? 'PillPing Reminder: Please take your $medicineName now.'
        : 'PillPing یاد دہانی: براہ کرم ابھی $medicineName لیں۔';
    try {
      final response = await http.post(
        Uri.parse('https://api.your-sms-gateway.pk/send'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer YOUR_SMS_API_KEY',
        },
        body: jsonEncode({
          'to': phoneNumber,
          'message': message,
          'from': 'PillPing',
        }),
      );
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  static Future<void> _createChannels() async {
    const doseChannel = AndroidNotificationChannel(
      _doseChannelId,
      'Dose Reminders',
      description: 'Medication dose reminders',
      importance: Importance.max,
    );
    const stockChannel = AndroidNotificationChannel(
      _stockChannelId,
      'Stock Alerts',
      description: 'Low stock and restock reminders',
      importance: Importance.high,
    );
    const caregiverChannel = AndroidNotificationChannel(
      _caregiverChannel,
      'Caregiver Alerts',
      description: 'Missed dose alerts for caregivers',
      importance: Importance.max,
    );
    final plugin = _localNotif
        .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    await plugin?.createNotificationChannel(doseChannel);
    await plugin?.createNotificationChannel(stockChannel);
    await plugin?.createNotificationChannel(caregiverChannel);
  }

  static void _onNotificationTapped(NotificationResponse response) {
    debugPrint('Notification tapped: ${response.actionId}');
  }

  static void _handleForegroundMessage(RemoteMessage message) {
    final notification = message.notification;
    if (notification == null) return;
    _localNotif.show(
      message.hashCode,
      notification.title,
      notification.body,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          _doseChannelId,
          'Dose Reminders',
          importance: Importance.max,
          priority: Priority.high,
        ),
      ),
    );
  }

  static void _handleMessageOpenedApp(RemoteMessage message) {
    debugPrint('App opened from notification: ${message.data}');
  }

  static Future<void> _saveFCMToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('fcm_token', token);
  }
}

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  debugPrint('Background FCM message: ${message.messageId}');
}
