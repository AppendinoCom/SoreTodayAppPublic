import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/cardio/cardio_clock_sync.dart';
import 'package:soretoday/domain/cardio/cardio_metrics.dart';
import 'package:soretoday/domain/cardio/cardio_modality.dart';
import 'package:soretoday/domain/cardio/cardio_plan.dart';
import 'package:soretoday/domain/cardio/free_session.dart';
import 'package:soretoday/domain/cardio/segment_clock.dart';
import 'package:soretoday/domain/cardio/session_goal.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/settings/weight_unit.dart';
import 'package:soretoday/domain/watch/watch_commands.dart';
import 'package:soretoday/domain/watch/watch_event.dart';
import 'package:soretoday/domain/watch/watch_set_entry.dart';
import 'package:soretoday/domain/watch/watch_view_builder.dart';
import 'package:soretoday/domain/workout_sheet.dart';

import 'watch_fixtures.dart';

/// Phone and watch on one cardio session: the clock in the state, the
/// watch's `cardioControl`, and the watch's log over the phone's.
void main() {
  final workout = Workout(id: 'w2', startedAt: watchStart);
  List<ExerciseSheet> treadmill() => buildWorkoutSheets(
    plan: Routine(
      id: 'f1',
      name: 'Treadmill',
      slots: [
        cardioSlot(
          freeCardioSession(
            CardioModality.treadmill,
            const SessionGoal.time(1800),
          ),
          id: 'f1.tm',
          exerciseId: 'tm',
        ),
      ],
    ),
    workout: workout,
    previous: const {},
  );

  group('the clock goes to the watch', () {
    test('once started, with the cardio exercise', () {
      // The bug: the watch had no way to know the phone had started.
      final sheets = treadmill();
      final key = sheets.single.key;
      final segments = timedSegmentsOf([
        for (final line in sheets.single.lines) line.planned,
      ])!;
      Map<String, Object?>? clockOf(SegmentClock clock) =>
          buildWatchWorkout(
                workout: workout,
                name: 'Treadmill',
                sheets: sheets,
                exerciseNames: const {},
                modalities: {key: CardioModality.treadmill},
                clocks: {key: clock},
                unit: WeightUnit.kg,
              ).exercises.single.cardio!.toJson()['clock']
              as Map<String, Object?>?;

      expect(clockOf(SegmentClock(segments)), isNull);
      final started = clockOf(SegmentClock(segments).start(watchStart));
      expect(started?['startedAt'], '2026-12-09T17:00:00.000Z');
      expect(started?['segments'], 1);
    });
  });

  group('cardioControl', () {
    CardioControl control(
      CardioAction action, {
      String workoutId = 'w2',
      String key = 'f1.tm/tm',
    }) => CardioControl(
      id: 'c1',
      at: watchStart.add(const Duration(minutes: 5)),
      workoutId: workoutId,
      exerciseKey: key,
      action: action,
      segment: 0,
    );

    test('reads and writes the wire shape', () {
      final json = control(CardioAction.pause).toJson();
      expect(json['kind'], 'cardioControl');
      expect(json['action'], 'pause');
      final back = WatchEvent.fromJson(json)! as CardioControl;
      expect(back.action, CardioAction.pause);
      expect(back.segment, 0);
      expect(
        WatchEvent.fromJson({...json, 'action': 'jump'}),
        isNull,
        reason: 'an unknown action is not read',
      );
    });

    test('becomes a clock command for the exercise', () {
      final sheets = treadmill();
      final command =
          commandOf(
                control(CardioAction.end, key: sheets.single.key),
                workoutId: 'w2',
                sheets: sheets,
              )!
              as CardioClockCommand;
      expect(command.action, CardioAction.end);
      expect(command.at, watchStart.add(const Duration(minutes: 5)));
      expect(command.segment, 0);
    });

    test('nothing for another workout, a finished one or no exercise', () {
      final sheets = treadmill();
      final key = sheets.single.key;
      expect(
        commandOf(
          control(CardioAction.end, workoutId: 'x', key: key),
          workoutId: 'w2',
          sheets: sheets,
        ),
        isNull,
      );
      expect(
        commandOf(
          control(CardioAction.end, key: key),
          workoutId: 'w2',
          sheets: sheets,
          finishedAt: watchStart,
        ),
        isNull,
      );
      expect(
        commandOf(
          control(CardioAction.end, key: 'nope'),
          workoutId: 'w2',
          sheets: sheets,
        ),
        isNull,
      );
    });
  });

  group('watchEntryOf', () {
    test('a segment the phone logged keeps its distance and details', () {
      final phone = LoggedSet(
        type: SetType.working,
        index: 0,
        loggedAt: watchStart,
        seconds: 1800,
        meters: 5120,
        cardio: const CardioMetrics(elevation: 12, incline: 1),
      );
      final entry = watchEntryOf(
        const WatchSetValues(
          seconds: 1801,
          meters: 4900,
          heartRate: 141,
          maxHeartRate: 168,
          zoneSeconds: [0, 1200, 600, 0, 0],
        ),
        logged: phone,
      );
      expect(entry.meters, 5120);
      expect(entry.seconds, 1801);
      expect(entry.cardio?.elevation, 12);
      expect(entry.cardio?.incline, 1);
      expect(entry.cardio?.heartRate, 141);
      expect(entry.cardio?.zoneSeconds, [0, 1200, 600, 0, 0]);
    });

    test('a set new to the phone takes the watch values as they are', () {
      final entry = watchEntryOf(
        const WatchSetValues(seconds: 600, meters: 1500, heartRate: 130),
      );
      expect(entry.meters, 1500);
      expect(entry.cardio?.heartRate, 130);
      final lift = watchEntryOf(const WatchSetValues(weight: 40, reps: 8));
      expect((lift.weight, lift.reps, lift.cardio), (40, 8, null));
    });
  });
}
