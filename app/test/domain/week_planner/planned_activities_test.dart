import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/cardio/cardio_modality.dart';
import 'package:soretoday/domain/profile/training_profile.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';
import 'package:soretoday/domain/week_planner/cardio_needs.dart';
import 'package:soretoday/domain/week_planner/activity_demand.dart';
import 'package:soretoday/domain/week_planner/week_actuals.dart';
import 'package:soretoday/domain/week_planner/week_planner.dart';
import 'package:soretoday/domain/week_planner/week_progress.dart';

import 'week_planner_test.dart' show easy, hard, monday;

PlannedSession mine(
  ActivityType type,
  int weekday, {
  double? km,
  Effort effort = Effort.moderate,
}) => PlannedSession.ofActivity(
  id: 'mine-$weekday',
  day: monday.addDays(weekday - 1),
  activity: ActivityPlan(type: type, distanceKm: km, effort: effort),
);

const upperLower = TrainingProfile(
  daysPerWeek: 4,
  split: SplitPreference.upperLower,
);

List<PlannedSession> plan(
  List<PlannedSession> fixed, {
  TrainingProfile profile = upperLower,
  CalendarDay? today,
  List<CardioNeed> cardio = const [],
}) => planWeek(
  WeekPlannerInput(
    today: today ?? monday,
    profile: profile,
    strength: smartCandidates(profile, doneSessions: 0),
    cardio: cardio,
    fixed: fixed,
  ),
);

void main() {
  group('the lifter\'s own activities', () {
    test('come out of planning as they went in', () {
      final run = mine(ActivityType.run, 4, km: 15, effort: Effort.hard);
      final week = plan([run]);
      final kept = week.singleWhere((s) => s.id == run.id);
      expect(kept.fixed, isTrue);
      expect(kept.day, run.day);
      expect(kept.activity!.distanceKm, 15);
      expect(kept.reason, PlanReason.yourPlan);
      // Planning again from what it gave keeps it once, where it was.
      final again = plan(week.where((s) => s.fixed).toList());
      expect(again.where((s) => s.id == run.id), hasLength(1));
      expect(again.singleWhere((s) => s.id == run.id).day, run.day);
    });

    test('heavy legs are never the day before or the day of a hard run', () {
      final run = mine(ActivityType.run, 4, km: 15, effort: Effort.hard);
      expect(demandOf(run).isHardOnLegs, isTrue);
      final week = plan([run]);
      final legDays = {
        for (final s in week)
          if (s.isLegHeavy && !s.fixed) s.day.weekday,
      };
      expect(legDays, isNotEmpty);
      expect(legDays.contains(3), isFalse);
      expect(legDays.contains(4), isFalse);
    });

    test('no generated cardio goes on a day with the lifter\'s own, and '
        'hard cardio not next to it', () {
      final run = mine(ActivityType.run, 3, km: 12, effort: Effort.hard);
      final week = plan(
        [run],
        profile: const TrainingProfile(daysPerWeek: 2),
        cardio: [hard(), easy()],
      );
      final cardioDays = [
        for (final s in week)
          if (s.kind == PlannedKind.cardio && !s.fixed) s.day.weekday,
      ];
      expect(cardioDays, isNot(contains(3)));
      final hardDay = week.singleWhere(
        (s) => !s.fixed && (s.cardio?.isHard ?? false),
      );
      expect((hardDay.day.weekday - 3).abs(), greaterThan(1));
    });

    test('a rest day the lifter keeps stays free', () {
      final rest = mine(ActivityType.rest, 2);
      final week = plan([rest]);
      final tuesday = week.where((s) => s.day.weekday == 2).toList();
      expect(tuesday, [rest]);
      expect(weekdaysWith(week, PlannedKind.strength), hasLength(4));
    });

    test('a day with only the lifter\'s activity gets no rest item', () {
      final ride = mine(ActivityType.ride, 7, km: 60);
      final sunday = plan([ride]).where((s) => s.day.weekday == 7).toList();
      expect(sunday.where((s) => s.isRest), isEmpty);
      expect(sunday, contains(ride));
    });

    test('keep what they are through storage', () {
      final run = mine(ActivityType.run, 4, km: 10, effort: Effort.hard);
      final back = PlannedSession.fromRow(
        id: run.id,
        day: run.day,
        kind: run.kind,
        order: run.order,
        document:
            jsonDecode(jsonEncode(run.toDocument())) as Map<String, Object?>,
      );
      expect(back.fixed, isTrue);
      expect(back.activity!.type, ActivityType.run);
      expect(back.activity!.distanceKm, 10);
      expect(back.activity!.effort, Effort.hard);
      expect(back.kind, PlannedKind.cardio);
      expect(back.isHard, isTrue);
    });
  });

  test('an activity planned through the API gets the session it starts '
      'as', () {
    final back = PlannedSession.fromRow(
      id: 'api',
      day: monday,
      kind: PlannedKind.cardio,
      order: 0,
      document: const {
        'fixed': true,
        'activity': {'type': 'run', 'distanceKm': 12},
      },
    );
    expect(back.cardio!.modality, CardioModality.outdoorRun);
    expect(back.cardio!.type.name, 'long');
    expect(back.activity!.effort, Effort.moderate);
  });

  group('fulfilling a planned activity', () {
    final run = mine(ActivityType.run, 1, km: 10);

    test('a run on the treadmill or outside is the run, a ride is not', () {
      expect(fulfils(ActivityType.run, {CardioModality.treadmill}), isTrue);
      expect(fulfils(ActivityType.run, {CardioModality.outdoorRun}), isTrue);
      expect(fulfils(ActivityType.run, {CardioModality.bike}), isFalse);
      expect(fulfils(ActivityType.sport, {CardioModality.other}), isTrue);
    });

    test('a matching activity of its day marks it done', () {
      final done = DayActual(
        day: monday,
        cardioSessions: 1,
        cardioModalities: const {CardioModality.outdoorRun},
      );
      final ride = DayActual(
        day: monday,
        cardioSessions: 1,
        cardioModalities: const {CardioModality.bike},
      );
      expect(statusOf(run, today: monday, actual: done), PlannedStatus.done);
      expect(statusOf(run, today: monday, actual: ride), PlannedStatus.today);
    });

    test('skipped is skipped', () {
      final skipped = run.copyWith(
        activity: run.activity!.copyWith(skipped: true),
      );
      expect(statusOf(skipped, today: monday), PlannedStatus.skipped);
      expect(demandOf(skipped), same(ActivityDemand.none));
    });
  });
}

List<int> weekdaysWith(List<PlannedSession> week, PlannedKind kind) => [
  for (final s in week)
    if (s.kind == kind) s.day.weekday,
];
