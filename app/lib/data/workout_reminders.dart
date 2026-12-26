import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/timezone.dart' as tz;

import '../domain/week_plan/workout_reminder.dart';

/// The system notifications that remind the lifter of a planned workout.
abstract class WorkoutReminders {
  /// Asks the system to let the app notify; `true` when it may.
  Future<bool> requestPermission();

  /// Replaces every reminder set before with one at each of [times].
  Future<void> schedule(
    List<DateTime> times, {
    required String title,
    required String body,
  });

  /// Takes every reminder back.
  Future<void> cancelAll();
}

final workoutRemindersProvider = Provider<WorkoutReminders>(
  (ref) => DeviceWorkoutReminders(),
);

/// The real thing, on flutter_local_notifications. Failures are swallowed:
/// a reminder that cannot be set must never get in the lifter's way. The
/// check-in reminder is another one of these, with its own ids and
/// channel, so neither ever takes the other's back.
class DeviceWorkoutReminders implements WorkoutReminders {
  DeviceWorkoutReminders({
    this.firstId = 5100,
    this.channelId = 'workout_reminder',
  });

  /// Reminders take the ids from here on, one per day ahead.
  final int firstId;
  final String channelId;

  final _notifications = FlutterLocalNotificationsPlugin();
  Future<void>? _ready;

  @override
  Future<bool> requestPermission() async {
    try {
      await (_ready ??= _initialize());
      final ios = _notifications
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >();
      final android = _notifications
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      return await ios?.requestPermissions(alert: true, sound: true) ??
          await android?.requestNotificationsPermission() ??
          false;
    } on Object {
      return false;
    }
  }

  @override
  Future<void> schedule(
    List<DateTime> times, {
    required String title,
    required String body,
  }) => _quietly(() async {
    await cancelAll();
    for (final (index, at) in times.take(reminderDaysAhead).indexed) {
      await _notifications.zonedSchedule(
        id: firstId + index,
        title: title,
        body: body,
        scheduledDate: tz.TZDateTime.from(at, tz.UTC),
        notificationDetails: NotificationDetails(
          iOS: const DarwinNotificationDetails(),
          android: AndroidNotificationDetails(
            channelId,
            title,
            importance: Importance.defaultImportance,
            category: AndroidNotificationCategory.reminder,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    }
  });

  @override
  Future<void> cancelAll() => _quietly(() async {
    await (_ready ??= _initialize());
    for (var index = 0; index < reminderDaysAhead; index++) {
      await _notifications.cancel(id: firstId + index);
    }
  });

  /// Sets the plugin up without asking for anything: the question comes
  /// when the lifter turns the reminder on.
  Future<void> _initialize() async {
    await _notifications.initialize(
      settings: const InitializationSettings(
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
        android: AndroidInitializationSettings('@drawable/ic_notification'),
      ),
    );
  }

  Future<void> _quietly(Future<void> Function() act) async {
    try {
      await act();
    } on Object {
      // A reminder is a nicety.
    }
  }
}
