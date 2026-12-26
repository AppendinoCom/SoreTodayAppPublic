import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/cardio/cardio_modality.dart';
import 'package:soretoday/domain/gym/equipment_catalogue.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';
import 'package:soretoday/domain/week_planner/activity_picks.dart';
import 'package:soretoday/domain/week_planner/planned_session.dart';

final _now = DateTime(2026, 12, 12, 10);

const _lifting = ActivityPick.of(ActivityType.strength);
const _rowing = ActivityPick.cardio(CardioModality.rowing);
const _run = ActivityPick.cardio(CardioModality.outdoorRun);
const _rest = ActivityPick.of(ActivityType.rest);

void main() {
  group('why rowing was missing', () {
    test('a planned activity had only eight types, none of them a rower', () {
      // The old "What" grid offered ActivityType.values; no type is done
      // as a rower, so a lifter with a rower could never plan a row.
      expect(
        ActivityType.values.map((t) => t.cardioModality),
        isNot(contains(CardioModality.rowing)),
      );
    });

    test('a plan now carries the rower and keeps it when stored', () {
      final pick = _rowing;
      final plan = ActivityPlan(
        type: pick.plannedType,
        modality: pick.plannedModality,
        distanceKm: 5,
      );
      expect(plan.type, ActivityType.sport);
      expect(plan.cardioModality, CardioModality.rowing);
      final read = ActivityPlan.fromJson(plan.toJson())!;
      expect(read.cardioModality, CardioModality.rowing);
      expect(ActivityPick.ofPlan(read), _rowing);
      final session = PlannedSession.ofActivity(
        id: 'a',
        day: CalendarDay(2026, 12, 14),
        minutes: 20,
        activity: read,
      );
      expect(session.cardio?.modality, CardioModality.rowing);
    });

    test('a run keeps no modality of its own; a treadmill does', () {
      expect(_run.plannedType, ActivityType.run);
      expect(_run.plannedModality, isNull);
      const treadmill = ActivityPick.cardio(CardioModality.treadmill);
      expect(treadmill.plannedType, ActivityType.run);
      expect(treadmill.plannedModality, CardioModality.treadmill);
      final plan = ActivityPlan(type: ActivityType.run);
      expect(plan.toJson().containsKey('modality'), isFalse);
      expect(ActivityPick.ofPlan(plan), _run);
    });

    test('a modality stored on a rest day or lifting is dropped', () {
      final plan = ActivityPlan.fromJson({
        'type': 'rest',
        'modality': 'rowing',
      })!;
      expect(plan.cardioModality, isNull);
    });
  });

  group('the first choices', () {
    test('a rower at the gym and ticked in cardio settings leads', () {
      final choices = activityChoices(
        PickSignals(
          now: _now,
          gymItems: {GymItem.rowingMachine, 'barbell'},
          skipped: {
            for (final m in CardioModality.values)
              if (m != CardioModality.rowing && m != CardioModality.outdoorRun)
                m,
          },
        ),
      );
      expect(choices.top.take(2), [_rowing, _lifting]);
      expect(choices.top, contains(_run));
      expect(choices.more, isNot(contains(_rowing)));
    });

    test('the favourite of cardio settings comes first among cardio', () {
      final choices = activityChoices(
        PickSignals(now: _now, favourite: CardioModality.rowing),
      );
      expect(choices.top.first, _rowing);
    });

    test('what was logged lately ranks by how often and how recently', () {
      final choices = activityChoices(
        PickSignals(
          now: _now,
          loggedCardio: [
            for (var i = 1; i <= 4; i++)
              (_now.subtract(Duration(days: i * 2)), CardioModality.outdoorRun),
            (_now.subtract(const Duration(days: 40)), CardioModality.swim),
            (_now.subtract(const Duration(days: 90)), CardioModality.hike),
          ],
        ),
      );
      expect(choices.top.first, _run);
      expect(
        choices.top,
        contains(const ActivityPick.cardio(CardioModality.swim)),
      );
      // A hike three months ago no longer counts.
      expect(
        choices.top,
        isNot(contains(const ActivityPick.cardio(CardioModality.hike))),
      );
    });

    test('lifting counts what was lifted', () {
      final choices = activityChoices(
        PickSignals(
          now: _now,
          liftedAt: [
            for (var i = 1; i <= 3; i++) _now.subtract(Duration(days: i)),
          ],
          loggedCardio: [
            (_now.subtract(const Duration(days: 1)), CardioModality.bike),
          ],
        ),
      );
      expect(choices.top.first, _lifting);
    });

    test('what the lifter planned before counts, a sport too', () {
      final choices = activityChoices(
        PickSignals(
          now: _now,
          planned: [
            for (var i = 0; i < 4; i++) ActivityPlan(type: ActivityType.sport),
          ],
        ),
      );
      expect(choices.top, contains(const ActivityPick.of(ActivityType.sport)));
    });

    test('unticked under Activities I do never leads, but stays reachable', () {
      final choices = activityChoices(
        PickSignals(
          now: _now,
          gymItems: {GymItem.rowingMachine},
          skipped: {CardioModality.rowing},
          loggedCardio: [
            (_now.subtract(const Duration(days: 1)), CardioModality.rowing),
          ],
        ),
      );
      expect(choices.top, isNot(contains(_rowing)));
      expect(choices.more, contains(_rowing));
    });

    test('a new lifter gets lifting, a run and a walk; the rest is more', () {
      final choices = activityChoices(PickSignals(now: _now));
      expect(choices.top, [
        _lifting,
        _run,
        const ActivityPick.cardio(CardioModality.walk),
      ]);
      expect(choices.more, contains(_rest));
      expect(choices.top.length + choices.more.length, allActivityPicks.length);
    });

    test('at most five lead; a big gym does not crowd out the rest', () {
      final choices = activityChoices(
        PickSignals(
          now: _now,
          gymItems: {
            GymItem.treadmill,
            GymItem.rowingMachine,
            GymItem.spinBike,
            GymItem.airBike,
            GymItem.elliptical,
            GymItem.stairClimber,
            GymItem.skiErg,
          },
        ),
      );
      expect(choices.top.length, topPickCount);
      expect(choices.top.first, _lifting);
    });

    test('the activity being changed is always shown', () {
      final choices = activityChoices(PickSignals(now: _now), current: _rest);
      expect(choices.top.last, _rest);
      expect(choices.more, isNot(contains(_rest)));
    });
  });
}
