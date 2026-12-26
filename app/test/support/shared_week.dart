import 'package:soretoday/domain/cardio/cardio_equipment.dart';
import 'package:soretoday/domain/cardio/cardio_log.dart';
import 'package:soretoday/domain/cardio/cardio_modality.dart';
import 'package:soretoday/domain/cardio/cardio_prefs.dart';
import 'package:soretoday/domain/generator/workout_focus.dart';
import 'package:soretoday/domain/library/muscles.dart';
import 'package:soretoday/domain/model/week_kind.dart';
import 'package:soretoday/domain/profile/training_profile.dart';
import 'package:soretoday/domain/recovery/muscle_load.dart';
import 'package:soretoday/domain/recovery/recovery.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';
import 'package:soretoday/domain/week_planner/cardio_needs.dart';
import 'package:soretoday/domain/week_planner/strength_load.dart';
import 'package:soretoday/domain/week_planner/week_edits.dart';
import 'package:soretoday/domain/week_planner/week_planner.dart';

import '../domain/cardio/shared_cases.dart';

/// Reading the shared cases of the week planner
/// (`fixtures/week-planner.json`, `fixtures/week-progress.json`).

PlannedSession sharedItem(Json json) => PlannedSession.fromRow(
  id: json['id']! as String,
  day: CalendarDay.parse(json['day']! as String),
  kind: PlannedKind.ofName(json['kind']! as String)!,
  order: json['sort_order']! as int,
  document: json['document']! as Json,
);

/// An item as the cases write it; one of the lifter's own without its
/// document, which is theirs and never changed.
Json itemJson(PlannedSession item) => {
  'id': item.id,
  'day': item.day.toIso(),
  'kind': item.kind.name,
  'sort_order': item.order,
  if (!item.fixed) 'document': item.toDocument(),
};

Json loadJson(StrengthLoad load) => {
  'regions': [
    for (final region in MuscleRegion.values)
      if (load.regions.contains(region)) region.name,
  ],
  'leg_heavy': load.legHeavy,
};

DateTime _at(Object? local) => DateTime.parse(local! as String);

/// Whole but for the [regions] named, each of their muscles alike.
RecoveryState _state(Json regions) => RecoveryState(DateTime(2026, 12, 7), {
  for (final muscle in recoveryMuscles)
    muscle: MuscleRecovery(
      muscle: muscle,
      freshness: switch (regions[muscleRegionOf(muscle).name]) {
        final num fresh => fresh.toDouble(),
        _ => 1,
      },
    ),
});

List<CardioActivity> _history(Json json) => [
  for (final (index, done) in casesOf(json, 'history').indexed)
    CardioActivity(
      workoutId: 'before-$index',
      exerciseId: 'before',
      at: _at(done['at']),
      modality: CardioModality.ofId(done['modality']! as String)!,
      seconds: (done['minutes']! as int) * 60,
      meters: 0,
      isHard: done['hard']! as bool,
    ),
];

StrengthCandidate _candidate(Json json) {
  final focus = WorkoutFocus.values.byName(json['focus']! as String);
  final load = loadOfFocus(focus);
  return StrengthCandidate(
    plan: StrengthPlan(
      source: StrengthSource.program,
      focus: focus,
      legHeavy: load.legHeavy,
      easyWeek: json['easy'] == null
          ? null
          : WeekKind.values.byName(json['easy']! as String),
    ),
    load: load,
    minutes: json['minutes']! as int,
    reason: PlanReason.ofName(json['reason']! as String)!,
    title: json['title'] as String?,
    weekday: json['weekday'] as int?,
  );
}

DoneDay _done(Json json) => DoneDay(
  day: CalendarDay.parse(json['day']! as String),
  strength: json['focus'] == null
      ? null
      : loadOfFocus(WorkoutFocus.values.byName(json['focus']! as String)),
  cardioCount: json['cardio']! as int,
  hardCardio: json['hard']! as bool,
);

/// The proposal for a case of `plans`.
List<Json> plannedWeekOf(Json json) {
  final today = CalendarDay.parse(json['today']! as String);
  final profile = TrainingProfile.fromJson(json['profile']);
  final done = casesOf(json, 'done').map(_done).toList();
  final prefs = CardioPrefs.fromJson(json['cardio'], goal: profile.goal);
  final weekKind = WeekKind.values.byName(json['week_kind']! as String);
  final gym = (json['gym'] as List<Object?>?)?.cast<String>().toSet();
  final week = planWeek(
    WeekPlannerInput(
      today: today,
      profile: profile,
      settings: PlannerSettings(minRestDays: json['rest_days']! as int),
      strength: json['strength'] == 'smart'
          ? smartCandidates(
              profile,
              doneSessions: done.where((day) => day.strength != null).length,
            )
          : casesOf(json, 'strength').map(_candidate).toList(),
      cardioBudget: cardioBudget(
        prefs: prefs,
        history: _history(json),
        now: today.at(12, 0),
        available: prefs.doneOf(availableModalities(gym)),
        weekKind: weekKind,
      ),
      done: done,
      recovery: _state(json['fresh']! as Json),
      weekKind: weekKind,
      fixed: casesOf(json, 'own').map(sharedItem).toList(),
      forecast: {
        for (final MapEntry(key: day, :value)
            in (json['forecast']! as Json).entries)
          CalendarDay.parse(day): _state(value! as Json),
      },
    ),
  );
  return week.map(itemJson).toList();
}

/// The week of a case of `edits` after its change.
List<Json> editedWeekOf(Json shared, Json json) {
  final today = CalendarDay.parse(json['today']! as String);
  final week = casesOf(
    shared['weeks']! as Json,
    json['week']! as String,
  ).map(sharedItem).toList();
  final change = json['change']! as Json;
  final changed = switch (change) {
    {'move': final String id, 'to': final String to} => moveSession(
      week,
      id,
      CalendarDay.parse(to),
      today,
    ),
    {'swap': [final String a, final String b]} => swapDays(
      week,
      CalendarDay.parse(a),
      CalendarDay.parse(b),
      today,
    ),
    {'remove': final String id} => removeSession(week, id),
    {'add': final Json item} => addSession(week, sharedItem(item)),
    _ => throw ArgumentError.value(change),
  };
  final edited = withRestDays(
    changed,
    today: today,
    busy: {
      for (final day in json['busy']! as List<Object?>)
        CalendarDay.parse(day! as String),
    },
    restOn: (day) => PlannedSession(
      id: 'rest-${day.toIso()}',
      day: day,
      kind: PlannedKind.rest,
      reason: PlanReason.restDay,
    ),
  );
  return edited.map(itemJson).toList();
}
