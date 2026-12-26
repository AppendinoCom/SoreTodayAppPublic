import 'package:soretoday/data/notification_permission.dart';

/// The system's notification permission, as a test sets it.
class FakeNotificationPermission implements NotificationPermission {
  FakeNotificationPermission({this.granted = true});

  bool granted;

  /// What asking gives.
  bool answer = true;

  /// How many times the system's question was shown.
  int requests = 0;

  @override
  Future<bool> isGranted() async => granted;

  @override
  Future<bool> request() async {
    requests++;
    return granted = answer;
  }
}
