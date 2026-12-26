import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/live_activity/live_activity_link.dart';
import 'package:soretoday/domain/model/workout.dart';

void main() {
  test('reads the workout of a Live Activity link', () {
    expect(
      workoutIdOfLink(Uri.parse('com.techcloud.soretoday://workout/abc-1')),
      'abc-1',
    );
  });

  test('other links of the scheme are not the activity', () {
    expect(
      workoutIdOfLink(Uri.parse('com.techcloud.soretoday://login-callback')),
      isNull,
    );
    expect(workoutIdOfLink(Uri.parse('https://workout/abc')), isNull);
    expect(
      workoutIdOfLink(Uri.parse('com.techcloud.soretoday://workout/')),
      isNull,
    );
  });

  test('an open workout opens; a gone or finished one does not', () {
    final start = DateTime.utc(2026, 12, 9);
    final open = Workout(id: 'w', startedAt: start);
    final done = Workout(id: 'w', startedAt: start, completedAt: start);
    LinkTarget target(Workout? w, String at) =>
        linkTargetOf(w, currentPath: at, workoutPath: '/workout/w');
    expect(target(open, '/'), LinkTarget.workout);
    expect(target(open, '/workout/w'), LinkTarget.stay);
    expect(target(null, '/'), LinkTarget.home);
    expect(target(done, '/'), LinkTarget.home);
  });
}
