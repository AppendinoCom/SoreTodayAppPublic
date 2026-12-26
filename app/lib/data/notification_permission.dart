import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Whether the system lets the app show notifications, and the question
/// that asks for it.
abstract class NotificationPermission {
  /// `true` when the app may notify, or when that cannot be told (no need
  /// to ask then).
  Future<bool> isGranted();

  /// Shows the system's question; `true` when the app may notify.
  Future<bool> request();
}

final notificationPermissionProvider = Provider<NotificationPermission>(
  (ref) => DeviceNotificationPermission(),
);

/// The real thing, on flutter_local_notifications.
class DeviceNotificationPermission implements NotificationPermission {
  final _notifications = FlutterLocalNotificationsPlugin();

  IOSFlutterLocalNotificationsPlugin? get _ios => _notifications
      .resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin
      >();

  AndroidFlutterLocalNotificationsPlugin? get _android => _notifications
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  @override
  Future<bool> isGranted() async {
    try {
      final ios = _ios;
      if (ios != null) return (await ios.checkPermissions())?.isEnabled ?? true;
      return await _android?.areNotificationsEnabled() ?? true;
    } on Object {
      return true;
    }
  }

  @override
  Future<bool> request() async {
    try {
      return await _ios?.requestPermissions(alert: true, sound: true) ??
          await _android?.requestNotificationsPermission() ??
          false;
    } on Object {
      return false;
    }
  }
}
