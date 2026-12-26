import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/program.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/run/program_run.dart';
import 'package:soretoday/domain/run/run_calendar.dart';
import 'package:soretoday/domain/run/run_progress.dart';
import 'package:soretoday/domain/run/skipped_day.dart';
import 'package:soretoday/domain/today/upcoming_sources.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';
import 'package:soretoday/domain/week_plan/week_plan.dart';
import 'package:soretoday/domain/week_planner/program_week.dart';
import 'package:soretoday/domain/week_planner/strength_sources.dart';

import '../cardio/shared_cases.dart';

(int, String) _at(Object? written) {
  final [week, day] = (written! as String).split('/');
  return (int.parse(week), day);
}

String _said(ProgramPosition position) =>
    '${position.weekNumber}/${position.dayId}';

RunProgress _progressOf(Json shared, Json json) {
  final programs = shared['programs']! as Json;
  final program = Program.fromJson(programs[json['program']]! as Json);
  final run = ProgramRun(
    program: program,
    cycle: 1,
    skipped: [
      for (final (week, day) in (json['skipped']! as List<Object?>).map(_at))
        SkippedDay(
          cycle: 1,
          weekNumber: week,
          dayId: day,
          skippedAt: DateTime(2026, 12, 7, 6),
        ),
    ],
  );
  return RunProgress(run, [
    for (final (index, done) in casesOf(json, 'done').indexed)
      if ((_at(done['at']), CalendarDay.parse(done['on']! as String)) case (
        (final week, final dayId),
        final day,
      ))
        Workout(
          id: 'done-$index',
          startedAt: day.at(17, 0),
          completedAt: done['open'] == true ? null : day.at(18, 0),
          position: run.position(week, dayId),
        ),
  ]);
}

/// The days still to train in the week of [today], as Today and its strip
/// of the week show them.
Map<CalendarDay, ProgramPosition> _aheadOf(
  RunProgress progress,
  CalendarDay today,
  List<DayMove> moves, {
  required bool trainedToday,
}) {
  final calendar = RunCalendar(progress, today, trainedToday: trainedToday);
  if (progress.next == null) return const {};
  final moved = programDaysOfWeek(progress, moves, today);
  if (moves.isNotEmpty && moved.isNotEmpty) {
    final view = movedProgramView(
      progress,
      today,
      moved,
      trainedToday: trainedToday,
      trainedYesterday: true,
    );
    return {
      for (final item in [...view.today, ...view.upcoming])
        item.day ?? today: ?item.position,
    };
  }
  return {
    today: ?calendar.todays,
    for (final (day, position) in calendar.after(days: 6))
      if (day.isSameWeek(today)) day: ?position,
  };
}

Json _calendarOf(Json shared, Json json) {
  final progress = _progressOf(shared, json);
  final today = CalendarDay.parse(json['today']! as String);
  final moves = casesOf(json, 'moves').map(DayMove.fromJson).toList();
  final trainedToday = json['trained_today']! as bool;
  final ahead = _aheadOf(progress, today, moves, trainedToday: trainedToday);
  return {
    'week': RunCalendar(progress, today).weekOf(today),
    'scheduled': {
      for (final MapEntry(key: day, value: dayId) in programDaysOfWeek(
        progress,
        moves,
        today,
      ).entries)
        day.toIso(): dayId,
    },
    'ahead': {
      for (final MapEntry(key: day, value: position) in ahead.entries)
        day.toIso(): _said(position),
    },
    'candidates': [
      for (final each in programCandidates(
        progress,
        const {},
        moves: moves,
        today: today,
      ))
        {
          'day': '${each.plan.weekNumber}/${each.plan.dayId}',
          'weekday': each.weekday,
        },
    ],
  };
}

/// The cases the API reads too (`fixtures/run-calendar.json`): the app is
/// the reference. With `WRITE_SHARED_CASES` set the expected side of the
/// file is written anew instead.
void main() {
  final shared = sharedFile('run-calendar');
  final isWriting = Platform.environment.containsKey('WRITE_SHARED_CASES');

  for (final json in casesOf(shared, 'cases')) {
    test(json['name']! as String, () {
      final actual = asJson(_calendarOf(shared, json));
      if (isWriting) {
        json['expected'] = actual;
      } else {
        expect(actual, json['expected']);
      }
    });
  }

  tearDownAll(() {
    if (!isWriting) return;
    File('../fixtures/run-calendar.json').writeAsStringSync(
      '${const JsonEncoder.withIndent('  ').convert(shared)}\n',
    );
  });
}
