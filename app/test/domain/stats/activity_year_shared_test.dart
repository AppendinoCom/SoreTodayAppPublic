import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/stats/activity.dart';
import 'package:soretoday/domain/stats/activity_year.dart';

import '../cardio/shared_cases.dart';
import 'progress_cases.dart';

/// The cases the API's progress test reads too
/// (`fixtures/activity-year.json`): the app is the reference.
void main() {
  for (final json in casesOf(sharedFile('activity-year'), 'cases')) {
    test(json['name']! as String, () {
      final log = ActivityLog.of(workoutsOf(json));
      final now = DateTime.parse('${json['today']! as String} 12:00');
      final firstWeekday = json['firstWeekday']! as int;
      final year = activityYearOf(
        log,
        year: json['year']! as int,
        now: now,
        firstWeekday: firstWeekday,
      );
      expect({
        'year': year.year,
        'workouts': year.workouts,
        'trainingDays': year.trainingDays,
        'longestRun': year.longestRun,
        'averagePerWeek': year.averagePerWeek,
        'weeks': year.weekStarts.length,
        'firstWeek': _day(year.weekStarts.first),
        'lastWeek': _day(year.weekStarts.last),
        'years': activityYears(log, now),
        'currentRun': currentWeekRun(log, now: now, firstWeekday: firstWeekday),
        'levels': {
          for (final day in log.days.keys) _day(day): log.levelOf(day),
        },
      }, json['expected']);
    });
  }
}

String _day(DateTime day) => day.toIso8601String().substring(0, 10);
