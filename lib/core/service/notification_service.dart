import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notifications = FlutterLocalNotificationsPlugin();

  static Future<void> init() async {
    const AndroidInitializationSettings android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const DarwinInitializationSettings ios = DarwinInitializationSettings();
    await _notifications.initialize(InitializationSettings(android: android, iOS: ios));
  }

  static Future<void> showBudgetAlert(String category, double spent, double limit) async {
    await _notifications.show(0, 'Budget Alert', '$category: $spent/$limit exceeded!', const NotificationDetails(
      android: AndroidNotificationDetails('budget', 'Budget Alerts'),
      iOS: DarwinNotificationDetails(),
    ));
  }

// Reminders for recurring/bills
}