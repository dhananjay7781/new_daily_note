import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;

class NotificationService {
  static final NotificationService instance = NotificationService._init();
  NotificationService._init();

  final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  Future<void> initialize() async {
    if (kIsWeb) return; // Notifications not supported on web

    // Initialize timezone
    tz.initializeTimeZones();

    final String timeZoneName = DateTime.now().timeZoneName;
    tz.setLocalLocation(tz.getLocation(timeZoneName));

    try{
      tz.setLocalLocation(tz.getLocation('Asia/Kolkata'));
    }catch(e){
      tz.setLocalLocation(tz.getLocation('UTC'));
    }

    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings initializationSettingsIOS =
        DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const InitializationSettings initializationSettings =
        InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsIOS,
    );

    await _flutterLocalNotificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    await _requestPermissions();
    await _scheduleDailyReminder();
  }

  Future<void> _requestPermissions() async {
    if (defaultTargetPlatform == TargetPlatform.android) {
      await Permission.notification.request();
    } else if (defaultTargetPlatform == TargetPlatform.iOS) {
      await _flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin>()
          ?.requestPermissions(
            alert: true,
            badge: true,
            sound: true,
          );
    }
  }

  Future<void> _scheduleDailyReminder() async {
    // Schedule 4 daily notifications at different times
    await _scheduleNotification(
      id: 10,
      hour: 8,
      minute: 0,
      title: 'Good Morning! ☀️',
      body: 'Start your day right! Track your activities and add notes to stay organized.',
      channelId: 'morning_reminder',
      channelName: 'Morning Reminder',
      channelDescription: 'Morning reminder to start tracking your day',
    );

    await _scheduleNotification(
      id: 11,
      hour: 14,
      minute: 0,
      title: 'Afternoon Check-in! 📝',
      body: 'Time to analyze and track your progress. How\'s your day going?',
      channelId: 'afternoon_reminder',
      channelName: 'Afternoon Reminder',
      channelDescription: 'Afternoon reminder to analyze and track progress',
    );

    await _scheduleNotification(
      id: 12,
      hour: 18,
      minute: 0,
      title: 'Evening Review! 📊',
      body: 'Take a moment to analyze and review your data. Reflect on your achievements!',
      channelId: 'evening_reminder',
      channelName: 'Evening Reminder',
      channelDescription: 'Evening reminder to review data and achievements',
    );

    await _scheduleNotification(
      id: 13,
      hour: 21,
      minute: 0,
      title: 'End of Day! 🌙',
      body: 'Have you completed all your tasks? Review your goals before bedtime.',
      channelId: 'night_reminder',
      channelName: 'Night Reminder',
      channelDescription: 'Night reminder to check task completion',
    );
  }

  Future<void> _scheduleNotification({
    required int id,
    required int hour,
    required int minute,
    required String title,
    required String body,
    required String channelId,
    required String channelName,
    required String channelDescription,
  }) async {
    final AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails(
      channelId,
      channelName,
      channelDescription: channelDescription,
      importance: Importance.high,
      priority: Priority.high,
    );

    const DarwinNotificationDetails iOSPlatformChannelSpecifics =
        DarwinNotificationDetails();

    final NotificationDetails platformChannelSpecifics = NotificationDetails(
      android: androidPlatformChannelSpecifics,
      iOS: iOSPlatformChannelSpecifics,
    );

    await _flutterLocalNotificationsPlugin.zonedSchedule(
      id,
      title,
      body,
      _nextInstanceOfTime(hour, minute),
      platformChannelSpecifics,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  tz.TZDateTime _nextInstanceOfTime(int hour, int minute) {
    final now = tz.TZDateTime.now(tz.local);
    var scheduledDate = tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
    
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }
    
    return scheduledDate;
  }

  Future<void> showDailySummaryNotification({
    required int completedTasks,
    required int totalTasks,
    required double completionRate,
  }) async {
    if (kIsWeb) return;

    String title = 'Daily Summary 📈';
    String body = 'You completed $completedTasks out of $totalTasks tasks today (${completionRate.round()}%)';

    const AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails(
      'daily_summary',
      'Daily Summary',
      channelDescription: 'Daily summary of completed tasks and goals',
      importance: Importance.high,
      priority: Priority.high,
      styleInformation: BigTextStyleInformation(''),
    );

    const DarwinNotificationDetails iOSPlatformChannelSpecifics =
        DarwinNotificationDetails();

    const NotificationDetails platformChannelSpecifics = NotificationDetails(
      android: androidPlatformChannelSpecifics,
      iOS: iOSPlatformChannelSpecifics,
    );

    await _flutterLocalNotificationsPlugin.show(
      1,
      title,
      body,
      platformChannelSpecifics,
    );
  }

  Future<void> showStreakNotification(int streak) async {
    if (kIsWeb) return;

    String title = '🔥 Streak Update!';
    String body = streak > 0 
        ? 'Amazing! You\'re on a $streak-day streak! Keep it up!' 
        : 'Start your streak today! Every journey begins with a single step.';

    const AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails(
      'streak_notification',
      'Streak Notifications',
      channelDescription: 'Notifications about your daily streak',
      importance: Importance.high,
      priority: Priority.high,
    );

    const DarwinNotificationDetails iOSPlatformChannelSpecifics =
        DarwinNotificationDetails();

    const NotificationDetails platformChannelSpecifics = NotificationDetails(
      android: androidPlatformChannelSpecifics,
      iOS: iOSPlatformChannelSpecifics,
    );

    await _flutterLocalNotificationsPlugin.show(
      2,
      title,
      body,
      platformChannelSpecifics,
    );
  }

  Future<void> showFocusSessionCompleteNotification({
    required int durationMinutes,
    required String sessionType,
  }) async {
    if (kIsWeb) return;

    String title = '🎯 Focus Session Complete!';
    String body = 'Great job! You completed a $durationMinutes-minute $sessionType session.';

    const AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails(
      'focus_complete',
      'Focus Session Complete',
      channelDescription: 'Notifications when focus sessions are completed',
      importance: Importance.high,
      priority: Priority.high,
    );

    const DarwinNotificationDetails iOSPlatformChannelSpecifics =
        DarwinNotificationDetails();

    const NotificationDetails platformChannelSpecifics = NotificationDetails(
      android: androidPlatformChannelSpecifics,
      iOS: iOSPlatformChannelSpecifics,
    );

    await _flutterLocalNotificationsPlugin.show(
      3,
      title,
      body,
      platformChannelSpecifics,
    );
  }

  Future<void> showGoalProgressNotification({
    required String goalTitle,
    required double progressPercentage,
  }) async {
    if (kIsWeb) return;

    String title = '🎯 Goal Progress Update!';
    String body = 'Your goal "$goalTitle" is ${progressPercentage.round()}% complete!';

    const AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails(
      'goal_progress',
      'Goal Progress',
      channelDescription: 'Notifications about goal progress updates',
      importance: Importance.defaultImportance,
      priority: Priority.defaultPriority,
    );

    const DarwinNotificationDetails iOSPlatformChannelSpecifics =
        DarwinNotificationDetails();

    const NotificationDetails platformChannelSpecifics = NotificationDetails(
      android: androidPlatformChannelSpecifics,
      iOS: iOSPlatformChannelSpecifics,
    );

    await _flutterLocalNotificationsPlugin.show(
      4,
      title,
      body,
      platformChannelSpecifics,
    );
  }

  Future<void> cancelAllNotifications() async {
    if (kIsWeb) return;
    await _flutterLocalNotificationsPlugin.cancelAll();
  }

  Future<void> cancelNotification(int id) async {
    if (kIsWeb) return;
    await _flutterLocalNotificationsPlugin.cancel(id);
  }

  void _onNotificationTapped(NotificationResponse notificationResponse) {
    // Handle notification tap
    // You can navigate to specific screens based on notification type
    print('Notification tapped: ${notificationResponse.payload}');
  }

  Future<bool> areNotificationsEnabled() async {
    if (kIsWeb) return false;
    
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('notifications_enabled') ?? true;
  }

  Future<void> setNotificationsEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notifications_enabled', enabled);
    
    if (!enabled) {
      await cancelAllNotifications();
    } else {
      await _scheduleDailyReminder();
    }
  }
}