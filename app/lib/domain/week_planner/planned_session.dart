import '../generator/workout_focus.dart';
import '../model/week_kind.dart';
import '../week_plan/calendar_day.dart';
import 'activity_plan.dart';
import 'cardio_item.dart';
import 'plan_reason.dart';

export 'activity_plan.dart';
export 'cardio_item.dart';
export 'plan_reason.dart';

/// What a planned item of the week is.
enum PlannedKind {
  strength,
  cardio,

  /// A rest day the plan keeps free on purpose.
  rest;

  static PlannedKind? ofName(String? name) =>
      values.where((kind) => kind.name == name).firstOrNull;
}

/// Where a planned strength session comes from.
enum StrengthSource {
  /// A day of the program the lifter follows.
  program,

  /// One of the lifter's routines.
  routine,

  /// A Smart workout made on the day for [StrengthPlan.focus].
  smart;

  static StrengthSource? ofName(String? name) =>
      values.where((source) => source.name == name).firstOrNull;
}

/// The strength side of a planned session.
class StrengthPlan {
  const StrengthPlan({
    required this.source,
    this.programId,
    this.weekNumber,
    this.dayId,
    this.routineId,
    this.focus,
    this.easyWeek,
    this.legHeavy = false,
  });

  factory StrengthPlan.fromJson(Map<String, Object?> json) => StrengthPlan(
    source:
        StrengthSource.ofName(json['source'] as String?) ??
        StrengthSource.smart,
    programId: json['programId'] as String?,
    weekNumber: (json['weekNumber'] as num?)?.toInt(),
    dayId: json['dayId'] as String?,
    routineId: json['routineId'] as String?,
    focus: _named(WorkoutFocus.values, json['focus']),
    easyWeek: switch (json['easyWeek']) {
      'intro' => WeekKind.intro,
      'deload' => WeekKind.deload,
      _ => null,
    },
    legHeavy: json['legHeavy'] as bool? ?? false,
  );

  final StrengthSource source;
  final String? programId;
  final int? weekNumber;
  final String? dayId;
  final String? routineId;

  /// What a Smart session trains; for the others what the plan reads
  /// them as.
  final WorkoutFocus? focus;

  /// An intro or deload week of the program: a lighter session.
  final WeekKind? easyWeek;

  /// Whether the legs carry much of it: no hard cardio the day before.
  final bool legHeavy;

  Map<String, Object?> toJson() => {
    'source': source.name,
    'programId': ?programId,
    'weekNumber': ?weekNumber,
    'dayId': ?dayId,
    'routineId': ?routineId,
    'focus': ?focus?.name,
    'easyWeek': ?easyWeek?.name,
    if (legHeavy) 'legHeavy': true,
  };
}

/// One item of a planned week: a strength session, a cardio session or a
/// rest day on a [day], with why it is there. Stored as a synced row
/// (`planned_sessions`); everything but the day, kind and order is in its
/// [toDocument].
class PlannedSession {
  const PlannedSession({
    required this.id,
    required this.day,
    required this.kind,
    this.order = 0,
    this.title,
    this.minutes,
    this.reason,
    this.strength,
    this.cardio,
    this.workoutId,
    this.fixed = false,
    this.activity,
    this.seriesId,
    this.generated = false,
  });

  /// An activity the lifter planned: [kind] follows its type, and one
  /// done as cardio carries the session it starts as ([activityCardio]).
  /// [title] names a sport or the routine of [strength], which says
  /// what lifting of their own starts as (a free workout without one).
  /// [cardio] is the session they built from blocks, in place of the one
  /// the activity comes to.
  factory PlannedSession.ofActivity({
    required String id,
    required CalendarDay day,
    required ActivityPlan activity,
    int? minutes,
    int order = 0,
    String? title,
    String? seriesId,
    StrengthPlan? strength,
    CardioItem? cardio,
  }) => PlannedSession(
    id: id,
    day: day,
    kind: switch (activity.type) {
      ActivityType.strength => PlannedKind.strength,
      ActivityType.rest => PlannedKind.rest,
      _ => PlannedKind.cardio,
    },
    order: order,
    title: title,
    minutes: minutes,
    reason: PlanReason.yourPlan,
    strength: activity.type == ActivityType.strength ? strength : null,
    cardio: cardio ?? activityCardio(activity, minutes),
    fixed: true,
    activity: activity,
    seriesId: seriesId,
  );

  /// The item stored as [document]. An activity of the lifter's without
  /// a cardio session of its own (one an assistant planned through the
  /// API) gets the one it starts as ([activityCardio]).
  factory PlannedSession.fromRow({
    required String id,
    required CalendarDay day,
    required PlannedKind kind,
    required int order,
    required Map<String, Object?> document,
  }) {
    final minutes = (document['minutes'] as num?)?.toInt();
    final activity = switch (document['activity']) {
      final Map<String, Object?> json => ActivityPlan.fromJson(json),
      _ => null,
    };
    final cardio = switch (document['cardio']) {
      final Map<String, Object?> json => CardioItem.fromJson(json),
      _ => null,
    };
    return PlannedSession(
      id: id,
      day: day,
      kind: kind,
      order: order,
      title: document['title'] as String?,
      minutes: minutes,
      reason: PlanReason.ofName(document['reason'] as String?),
      strength: switch (document['strength']) {
        final Map<String, Object?> json => StrengthPlan.fromJson(json),
        _ => null,
      },
      cardio:
          cardio ??
          (activity == null ? null : activityCardio(activity, minutes)),
      workoutId: document['workoutId'] as String?,
      fixed: document['fixed'] as bool? ?? false,
      activity: activity,
      seriesId: document['seriesId'] as String?,
    );
  }

  final String id;
  final CalendarDay day;
  final PlannedKind kind;

  /// Place among the items of its day, from 0.
  final int order;

  /// The routine's or the program day's name; the app words the others.
  final String? title;
  final int? minutes;
  final PlanReason? reason;
  final StrengthPlan? strength;
  final CardioItem? cardio;

  /// The workout started from it.
  final String? workoutId;

  /// The lifter put it there: the planner plans around it and never
  /// moves or removes it.
  final bool fixed;

  /// What the lifter planned, for an item of their own.
  final ActivityPlan? activity;

  /// The series template (`activity_series.dart`) this item is a week of.
  final String? seriesId;

  /// A week of a series as its template has it, with no row of its own
  /// yet: nothing to store until the lifter changes it.
  final bool generated;

  /// The template of a series: never shown itself, its weeks are.
  bool get isSeries => activity?.repeat != null;

  /// How much it matters; routine for anything but the lifter's own.
  ActivityImportance get importance =>
      activity?.importance ?? ActivityImportance.routine;

  bool get isRest => kind == PlannedKind.rest;

  /// The lifter said they will not do it.
  bool get isSkipped => activity?.skipped ?? false;

  /// The lifter ticked it off or skipped it: nothing of it is still to do.
  bool get isSettled => isSkipped || (activity?.done ?? false);

  /// Takes real effort: hard cardio, or lifting outside an easy week.
  bool get isHard => switch (kind) {
    _ when activity != null => activity!.effort == Effort.hard,
    PlannedKind.cardio => cardio?.isHard ?? false,
    PlannedKind.strength => strength?.easyWeek == null,
    PlannedKind.rest => false,
  };

  bool get isLegHeavy => strength?.legHeavy ?? false;

  /// A block after the lifting of its day ([CardioItem.afterLifting]).
  bool get isAfterLifting => cardio?.afterLifting ?? false;

  /// A copy with the fields given. A changed week of a series is one the
  /// lifter changed: it gets a row of its own ([generated] false).
  PlannedSession copyWith({
    String? id,
    CalendarDay? day,
    int? order,
    int? minutes,
    String? workoutId,
    ActivityPlan? activity,
    String? seriesId,
    bool? generated,
  }) => PlannedSession(
    id: id ?? this.id,
    day: day ?? this.day,
    kind: kind,
    order: order ?? this.order,
    title: title,
    minutes: minutes ?? this.minutes,
    reason: reason,
    strength: strength,
    cardio: cardio,
    workoutId: workoutId ?? this.workoutId,
    fixed: fixed,
    activity: activity ?? this.activity,
    seriesId: seriesId ?? this.seriesId,
    generated: generated ?? false,
  );

  Map<String, Object?> toDocument() => {
    'title': ?title,
    'minutes': ?minutes,
    'reason': ?reason?.name,
    'strength': ?strength?.toJson(),
    'cardio': ?cardio?.toJson(),
    'workoutId': ?workoutId,
    if (fixed) 'fixed': true,
    'activity': ?activity?.toJson(),
    'seriesId': ?seriesId,
  };
}

/// The minutes of the blocks after lifting among [day] (the items of
/// one day) when the day has lifting they belong to; `null` otherwise.
/// What Today, the week strip and the week show as "+ 12 min cardio".
int? blockMinutesOf(Iterable<PlannedSession> day) {
  if (!day.any((s) => s.kind == PlannedKind.strength)) return null;
  final blocks = day.where((s) => s.isAfterLifting && !s.isSkipped);
  if (blocks.isEmpty) return null;
  return blocks.fold<int>(0, (sum, s) => sum + (s.minutes ?? 0));
}

/// [day] without the blocks after lifting that go with its lifting
/// ([blockMinutesOf]); every item when the day has no lifting.
List<PlannedSession> withoutBlocks(Iterable<PlannedSession> day) {
  final lifting = day.any((s) => s.kind == PlannedKind.strength);
  return [
    for (final s in day)
      if (!lifting || !s.isAfterLifting) s,
  ];
}

T? _named<T extends Enum>(List<T> values, Object? name) =>
    values.where((value) => value.name == name).firstOrNull;
