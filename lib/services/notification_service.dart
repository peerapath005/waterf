import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();
  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();

  Future<void> initialize() async {
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const settings = InitializationSettings(android: android);
    await _plugin.initialize(settings);
  }

  Future<void> requestPermission() async {
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    await android?.requestNotificationsPermission();
  }

  Future<void> enableHourlyReminder() async {
    await requestPermission();
    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'hydroflow_reminders',
        'การเตือนดื่มน้ำ',
        channelDescription: 'แจ้งเตือนให้ดื่มน้ำเป็นระยะ',
        importance: Importance.defaultImportance,
        priority: Priority.defaultPriority,
      ),
    );
    await _plugin.periodicallyShow(
      100,
      'HydroFlow 💧',
      'ถึงเวลาดื่มน้ำสักแก้วแล้ว',
      RepeatInterval.hourly,
      details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  Future<void> disableReminder() => _plugin.cancel(100);

  Future<void> showTestReminder() async {
    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'hydroflow_reminders',
        'การเตือนดื่มน้ำ',
        importance: Importance.high,
        priority: Priority.high,
      ),
    );
    await _plugin.show(101, 'HydroFlow 💧', 'อย่าลืมดื่มน้ำระหว่างวัน', details);
  }
}
