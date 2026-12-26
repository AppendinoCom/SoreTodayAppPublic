import '../model/workout.dart';

/// The link a tap on the lock screen's Live Activity opens:
/// `com.techcloud.soretoday://workout/<workout id>` (see
/// ios/LiveActivity/WorkoutActivityAttributes.swift).
const liveActivityScheme = 'com.techcloud.soretoday';

/// The workout [uri] names; `null` when it is no Live Activity link (the
/// sign-in callback shares the scheme).
String? workoutIdOfLink(Uri uri) {
  if (uri.scheme != liveActivityScheme || uri.host != 'workout') return null;
  final segments = uri.pathSegments.where((s) => s.isNotEmpty).toList();
  return segments.length == 1 ? segments.single : null;
}

/// Where a tap on the activity leads.
enum LinkTarget {
  /// The workout's screen.
  workout,

  /// The app as it opens: the workout is gone or finished, and its
  /// activity ends with the next state the phone publishes.
  home,

  /// The workout's screen is already in front.
  stay,
}

/// Where the link to [workout] leads while [currentPath] is shown, with
/// [workoutPath] the path of the workout's screen.
LinkTarget linkTargetOf(
  Workout? workout, {
  required String currentPath,
  required String workoutPath,
}) {
  if (workout == null || workout.completedAt != null) return LinkTarget.home;
  return currentPath == workoutPath ? LinkTarget.stay : LinkTarget.workout;
}
