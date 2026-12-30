import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  // ============================================
  // Initialize Notifications
  // ============================================
  static Future<void> init() async {
    // Initialize timezone database
    tz_data.initializeTimeZones();

    // Set local timezone
    try {
      final timezoneInfo = await FlutterTimezone.getLocalTimezone();

      final String timeZoneName = timezoneInfo.identifier;

      tz.setLocalLocation(tz.getLocation(timeZoneName));
    } catch (e) {
      // Fallback timezone
      tz.setLocalLocation(tz.getLocation('Asia/Kolkata'));
    }

    // Android initialization
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initializationSettings =
        InitializationSettings(android: androidSettings);

    await _notificationsPlugin.initialize(settings: initializationSettings);

    // Android 13+ permission
    await _notificationsPlugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();
  }

  // ============================================
  // Generate Safe Notification ID
  // ============================================
  static int _getSafeId(String id) {
    int hash = 0;

    for (int i = 0; i < id.length; i++) {
      hash = (31 * hash + id.codeUnitAt(i)) & 0x7FFFFFFF;
    }

    return hash;
  }

  // ============================================
  // Show Instant Notification
  // ============================================
  static Future<void> showNotification({
    required String id,
    required String title,
    required String body,
    String? payload,
  }) async {
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
          'vedx_channel_id',
          'VEDX Notifications',
          channelDescription: 'VEDX app notifications',
          importance: Importance.max,
          priority: Priority.high,
        );

    const NotificationDetails details = NotificationDetails(
      android: androidDetails,
    );

    await _notificationsPlugin.show(
      id: _getSafeId(id),
      title: title,
      body: body,
      notificationDetails: details,
      payload: payload,
    );
  }

  // ============================================
  // Schedule Notification
  // ============================================
  static Future<void> scheduleNotification({
    required String id,
    required String title,
    required String body,
    required DateTime scheduledDate,
    String? payload,
  }) async {
    // Prevent scheduling past notifications
    if (scheduledDate.isBefore(DateTime.now())) {
      return;
    }

    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
          'vedx_reminders_channel',
          'VEDX Reminders',
          channelDescription: 'VEDX task reminders',
          importance: Importance.max,
          priority: Priority.high,
        );

    const NotificationDetails details = NotificationDetails(
      android: androidDetails,
    );

    await _notificationsPlugin.zonedSchedule(
      id: _getSafeId(id),
      title: title,
      body: body,
      scheduledDate: tz.TZDateTime.from(scheduledDate, tz.local),
      notificationDetails: details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      payload: payload,
    );
  }

  // ============================================
  // Cancel Notification
  // ============================================
  static Future<void> cancelNotification(String id) async {
    await _notificationsPlugin.cancel(id: _getSafeId(id));
  }

  // ============================================
  // Cancel All Notifications
  // ============================================
  static Future<void> cancelAllNotifications() async {
    await _notificationsPlugin.cancelAll();
  }
}
