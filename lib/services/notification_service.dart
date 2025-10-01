
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import '../data/models/task_model.dart';

class NotificationService {
  // A singleton pattern to ensure we only have one instance of this service
  static final NotificationService _notificationService = NotificationService._internal();

  factory NotificationService() {
    return _notificationService;
  }

  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin =
  FlutterLocalNotificationsPlugin();

  // This method initializes the notification service.
  // It should be called once when the application starts.
  Future<void> init() async {
    // 1. Initialize time zone database
    tz.initializeTimeZones();
    // Get the local time zone
    final String timeZoneName = tz.local.name;
    tz.setLocalLocation(tz.getLocation(timeZoneName));

    // 2. Define settings for Android and iOS
    const AndroidInitializationSettings androidInitializationSettings =
    AndroidInitializationSettings('@mipmap/ic_launcher'); // Uses the default app icon

    const DarwinInitializationSettings iosInitializationSettings =
    DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const InitializationSettings initializationSettings = InitializationSettings(
      android: androidInitializationSettings,
      iOS: iosInitializationSettings,
    );

    // 3. Initialize the plugin with the settings
    await _flutterLocalNotificationsPlugin.initialize(initializationSettings);
  }

  // This method schedules a notification for a specific task.
  Future<void> scheduleNotification(Task task) async {
    // Guard clause: Do not schedule if there is no due date or if the date is in the past.
    if (task.dueDate == null || task.dueDate!.isBefore(DateTime.now())) {
      return;
    }

    // Define the details of the notification for each platform
    const AndroidNotificationDetails androidNotificationDetails =
    AndroidNotificationDetails(
      'task_reminders_id', // A unique ID for the channel
      'Task Reminders',   // A user-visible name for the channel
      channelDescription: 'Notifications for upcoming task deadlines.', // A user-visible description
      importance: Importance.max,
      priority: Priority.high,
      showWhen: false,
    );

    const DarwinNotificationDetails iosNotificationDetails =
    DarwinNotificationDetails();

    const NotificationDetails notificationDetails = NotificationDetails(
      android: androidNotificationDetails,
      iOS: iosNotificationDetails,
    );

    // The unique ID for the notification. We use the task's string ID's hashCode.
    // This is a simple way to get a unique integer from a unique string.
    final int notificationId = task.id.hashCode;

    // Schedule the notification using the zonedSchedule method
    await _flutterLocalNotificationsPlugin.zonedSchedule(
      notificationId,
      task.title, // The title of the notification
      'Reminder: Your task is due now!', // The body of the notification
      tz.TZDateTime.from(task.dueDate!, tz.local), // The time to show the notification
      notificationDetails,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
      UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  // This method cancels a previously scheduled notification.
  Future<void> cancelNotification(String taskId) async {
    final int notificationId = taskId.hashCode;
    await _flutterLocalNotificationsPlugin.cancel(notificationId);
  }
}