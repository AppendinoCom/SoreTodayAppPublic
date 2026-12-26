import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/cardio/cardio_modality.dart';
import 'package:soretoday/domain/cardio/cardio_segment.dart';
import 'package:soretoday/domain/cardio/cardio_session.dart';
import 'package:soretoday/domain/cardio/free_session.dart';
import 'package:soretoday/domain/cardio/session_goal.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/settings/distance_unit.dart';

void main() {
  group('SessionGoal', () {
    test('round-trips through JSON', () {
      for (final goal in const [
        SessionGoal.open(),
        SessionGoal.time(600),
        SessionGoal.distance(5000),
      ]) {
        expect(SessionGoal.fromJson(goal.toJson()), goal);
      }
    });

    test('reads a missing or non-positive value as no goal', () {
      expect(SessionGoal.fromJson({'kind': 'time'}), const SessionGoal.open());
      expect(
        SessionGoal.fromJson({'kind': 'distance', 'value': 0}),
        const SessionGoal.open(),
      );
      expect(SessionGoal.fromJson('time'), isNull);
    });

    test('is kept on a planned set through its cardio target', () {
      final set = PlannedSet(
        type: SetType.working,
        seconds: 600,
        cardio: const CardioTarget(
          kind: SegmentKind.steady,
          effort: 4,
          goal: SessionGoal.time(600),
        ),
      );
      final read = PlannedSet.fromJson(set.toJson());
      expect(read.cardio?.goal, const SessionGoal.time(600));
    });
  });

  group('goalProgress', () {
    test('a time goal counts the seconds and is reached at its time', () {
      const goal = SessionGoal.time(600);
      final half = goalProgress(goal, seconds: 300);
      expect(half.fraction, 0.5);
      expect(half.left, 300);
      expect(half.isReached, isFalse);
      expect(goalProgress(goal, seconds: 600).isReached, isTrue);
    });

    test('going beyond the goal keeps counting with nothing left', () {
      final beyond = goalProgress(const SessionGoal.time(600), seconds: 900);
      expect(beyond.fraction, 1.5);
      expect(beyond.left, 0);
      expect(beyond.isReached, isTrue);
    });

    test('a distance goal counts the metres measured', () {
      const goal = SessionGoal.distance(5000);
      final progress = goalProgress(goal, seconds: 1200, meters: 4000);
      expect(progress.fraction, 0.8);
      expect(progress.left, 1000);
      expect(goalProgress(goal, seconds: 1, meters: 5001).isReached, isTrue);
    });

    test('a distance nothing measures is never reached', () {
      final progress = goalProgress(
        const SessionGoal.distance(5000),
        seconds: 3600,
      );
      expect(progress.isReached, isFalse);
      expect(progress.left, isNull);
    });

    test('no goal is never reached', () {
      final progress = goalProgress(
        const SessionGoal.open(),
        seconds: 3600,
        meters: 10000,
      );
      expect(progress.isReached, isFalse);
      expect(progress.left, isNull);
    });
  });

  group('presets', () {
    test('time presets are the quick minutes', () {
      expect(timeGoalMinutes, [10, 20, 30, 45, 60]);
    });

    test('a run counts in the lifter unit', () {
      expect(distanceGoalPresets(CardioModality.outdoorRun, DistanceUnit.km), [
        3000,
        5000,
        10000,
        21100,
      ]);
      expect(
        distanceGoalPresets(CardioModality.outdoorRun, DistanceUnit.mi).first,
        1609,
      );
    });

    test('a rower counts in metres whatever the unit', () {
      expect(distanceGoalPresets(CardioModality.rowing, DistanceUnit.mi), [
        1000,
        2000,
        5000,
        10000,
      ]);
    });

    test('an activity without a distance has no distance goal', () {
      expect(
        distanceGoalPresets(CardioModality.stairClimber, DistanceUnit.km),
        isEmpty,
      );
      expect(
        allowsGoal(CardioModality.stairClimber, SessionGoalKind.distance),
        isFalse,
      );
      expect(
        allowsGoal(CardioModality.stairClimber, SessionGoalKind.time),
        isTrue,
      );
    });
  });

  group('freeCardioSession', () {
    test('is one easy steady segment carrying the goal', () {
      final session = freeCardioSession(
        CardioModality.treadmill,
        const SessionGoal.time(600),
      );
      expect(session.type, CardioSessionType.easy);
      final segment = session.segments.single;
      expect(segment.seconds, 600);
      expect(segment.meters, isNull);
      expect(segment.kind, SegmentKind.steady);
      expect(segment.target.goal, const SessionGoal.time(600));
    });

    test('an open session has neither a time nor a distance', () {
      final segment = freeCardioSession(
        CardioModality.treadmill,
        const SessionGoal.open(),
      ).segments.single;
      expect(segment.seconds, isNull);
      expect(segment.meters, isNull);
      expect(segment.target.goal, const SessionGoal.open());
    });

    test('a distance goal where there is none becomes no goal', () {
      final segment = freeCardioSession(
        CardioModality.stairClimber,
        const SessionGoal.distance(3000),
      ).segments.single;
      expect(segment.target.goal, const SessionGoal.open());
      expect(segment.meters, isNull);
    });

    test('freeGoalOf finds the goal of a one-set plan only', () {
      const target = CardioTarget(
        kind: SegmentKind.steady,
        effort: 4,
        goal: SessionGoal.distance(5000),
      );
      const set = PlannedSet(type: SetType.working, cardio: target);
      expect(freeGoalOf(const [set]), const SessionGoal.distance(5000));
      expect(freeGoalOf(const [set, set]), isNull);
      expect(
        freeGoalOf(const [
          PlannedSet(
            type: SetType.working,
            cardio: CardioTarget(kind: SegmentKind.steady, effort: 4),
          ),
        ]),
        isNull,
      );
    });
  });

  group('LastSessionGoals', () {
    test('remembers the last goal per activity', () {
      final goals = const LastSessionGoals()
          .withGoal(CardioModality.treadmill, const SessionGoal.time(1200))
          .withGoal(
            CardioModality.outdoorRun,
            const SessionGoal.distance(5000),
          );
      final read = LastSessionGoals.fromJson(goals.toJson());
      expect(read.of(CardioModality.treadmill), const SessionGoal.time(1200));
      expect(
        read.of(CardioModality.outdoorRun),
        const SessionGoal.distance(5000),
      );
      expect(read.of(CardioModality.rowing), const SessionGoal.open());
    });

    test('ignores unknown activities and bad values', () {
      final read = LastSessionGoals.fromJson({
        'pogo': {'kind': 'time', 'value': 60},
        'run': 'fast',
      });
      expect(read.goals, isEmpty);
    });

    test('a stored distance goal that no longer fits offers no goal', () {
      const goals = LastSessionGoals({
        CardioModality.stairClimber: SessionGoal.distance(1000),
      });
      expect(goals.of(CardioModality.stairClimber), const SessionGoal.open());
    });
  });
}
