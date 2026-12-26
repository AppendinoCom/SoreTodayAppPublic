import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/program.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/run/day_status.dart';
import 'package:soretoday/domain/run/leftover_behavior.dart';
import 'package:soretoday/domain/run/program_run.dart';
import 'package:soretoday/domain/run/run_progress.dart';
import 'package:soretoday/domain/run/skipped_day.dart';
import 'package:soretoday/domain/run/week_leftover.dart';

/// The cases the API reads too (`fixtures/program-skip.json`).
void main() {
  final shared = jsonDecode(
    File('../fixtures/program-skip.json').readAsStringSync(),
  ) as Map<String, Object?>;
  final programJson = shared['program']! as Map<String, Object?>;

  (int, String) at(String position) {
    final [week, day] = position.split('/');
    return (int.parse(week), day);
  }

  String name(ProgramPosition position) =>
      '${position.weekNumber}/${position.dayId}';

  const statusNames = {
    DayStatus.rest: 'rest',
    DayStatus.planned: 'planned',
    DayStatus.upNext: 'up_next',
    DayStatus.inProgress: 'in_progress',
    DayStatus.done: 'done',
    DayStatus.skipped: 'skipped',
  };

  group('skipping days and the leftover of a week', () {
    for (final raw in shared['cases']! as List<Object?>) {
      final c = raw! as Map<String, Object?>;
      test(c['name']! as String, () {
        final weeks = c['weeks'] as int?;
        final base = c['program'] as Map<String, Object?>? ?? programJson;
        final program = Program.fromJson({
          ...base,
          if (weeks != null)
            'weeks': (base['weeks']! as List).take(weeks).toList(),
        });
        final run = ProgramRun(
          program: program,
          cycle: 1,
          skipped: [
            for (final entry
                in (c['skipped']! as List).cast<Map<String, Object?>>())
              SkippedDay(
                cycle: entry['cycle'] as int,
                weekNumber: at(entry['day'] as String).$1,
                dayId: at(entry['day'] as String).$2,
                skippedAt: DateTime.utc(2026, 12, 21),
              ),
          ],
        );
        final workouts = [
          for (final (index, entry) in (c['workouts']! as List).indexed)
            Workout(
              id: 'w$index',
              startedAt: DateTime.parse((entry as Map)['at'] as String),
              completedAt: entry['done'] == false
                  ? null
                  : DateTime.parse(entry['at'] as String),
              position: ProgramPosition(
                programId: 'p',
                cycle: 1,
                weekNumber: at(entry['day'] as String).$1,
                dayId: at(entry['day'] as String).$2,
              ),
            ),
        ];
        final progress = RunProgress(run, workouts);
        final next = progress.next;
        expect(next == null ? null : name(next), c['next']);
        for (final MapEntry(:key, :value)
            in (c['status']! as Map<String, Object?>).entries) {
          final (week, day) = at(key);
          expect(statusNames[progress.statusOf(week, day)], value, reason: key);
        }
        final leftover = weekLeftoverOf(
          progress,
          now: DateTime.parse(c['now']! as String),
          utcOffsetMinutes: c['utcOffsetMinutes']! as int,
          firstWeekday: c['firstWeekday']! as int,
        );
        final nextWeekDay = leftover?.nextWeekDay;
        expect(
          leftover == null
              ? null
              : {
                  'week': leftover.weekNumber,
                  'days': [for (final day in leftover.days) name(day)],
                  'nextWeekDay': nextWeekDay == null ? null : name(nextWeekDay),
                },
          c['leftover'],
        );
      });
    }
  });

  group('what Today does about a leftover', () {
    const promptNames = {
      LeftoverPrompt.none: 'none',
      LeftoverPrompt.ask: 'ask',
      LeftoverPrompt.carriedOn: 'carried_on',
      LeftoverPrompt.skipRest: 'skip_rest',
    };
    final prompts = shared['prompts']! as Map<String, Object?>;
    for (final raw in prompts['cases']! as List<Object?>) {
      final c = raw! as Map<String, Object?>;
      test('${c['behavior']} ${jsonEncode(c['answer'])} → ${c['prompt']}', () {
        const leftover = WeekLeftover(
          weekNumber: 1,
          days: [
            ProgramPosition(
              programId: 'p',
              cycle: 1,
              weekNumber: 1,
              dayId: 'd4',
            ),
          ],
          nextWeekDay: null,
        );
        final prompt = leftoverPromptOf(
          c['leftover'] == true ? leftover : null,
          key: leftover.keyOf('p', 1),
          behavior: LeftoverBehavior.of(c['behavior']),
          answer: LeftoverAnswer.of(c['answer']),
          today: '2026-12-21',
        );
        expect(promptNames[prompt], c['prompt']);
      });
    }
  });
}
