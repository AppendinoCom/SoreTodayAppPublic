import '../cardio/cardio_modality.dart';
import '../week_plan/calendar_day.dart';

/// What the lifter plans to do on a day of their own: an activity of the
/// week plan they fixed, not a workout of their history.
enum ActivityType {
  run,
  ride,
  swim,
  hike,
  sport,

  /// A strength session of their own (a routine, a class).
  strength,

  /// A hard day of anything else: a match, a long shift on their feet.
  hardDay,
  rest;

  static ActivityType? ofName(String? name) =>
      values.where((type) => type.name == name).firstOrNull;

  /// The cardio it is done as; `null` for lifting, a hard day of
  /// anything and a rest day.
  CardioModality? get cardioModality => switch (this) {
    run => CardioModality.outdoorRun,
    ride => CardioModality.outdoorCycle,
    swim => CardioModality.swim,
    hike => CardioModality.hike,
    sport => CardioModality.other,
    strength || hardDay || rest => null,
  };
}

/// How hard the lifter expects it to be.
enum Effort {
  easy,
  moderate,
  hard;

  static Effort? ofName(String? name) =>
      values.where((effort) => effort.name == name).firstOrNull;

  /// The heart-rate zone it stands for: easy 2, moderate 3, hard 4.
  int get zone => switch (this) {
    easy => 2,
    moderate => 3,
    hard => 4,
  };
}

/// How much an activity matters to the lifter, and so how much the plan
/// around it gives way.
enum ActivityImportance {
  /// Part of the week: it only nudges the plan.
  routine,

  /// It matters: the 48 hours before it stay free of heavy work for the
  /// part it loads.
  key,

  /// A race: as [key], and the lifting of the two weeks before it gets
  /// lighter (`taperOf`).
  race;

  static ActivityImportance? ofName(String? name) =>
      values.where((value) => value.name == name).firstOrNull;

  /// [key] or [race].
  bool get protects => this != routine;
}

/// How a planned activity repeats: every week on its weekday, from the
/// day it is planned on, up to [until] when it ends.
class ActivityRepeat {
  const ActivityRepeat({this.until});

  static ActivityRepeat? fromJson(Object? json) {
    if (json is! Map<String, Object?> || json['every'] != 'week') return null;
    final until = json['until'];
    return ActivityRepeat(
      until: until is String ? CalendarDay.tryParse(until) : null,
    );
  }

  /// The last day an occurrence may fall on; `null` repeats on.
  final CalendarDay? until;

  Map<String, Object?> toJson() => {'every': 'week', 'until': ?until?.toIso()};
}

/// A planned activity: its type, optionally how far or how long, how
/// hard, how much it matters and whether it repeats. Whether it was done
/// or skipped is the lifter's word on the day.
class ActivityPlan {
  const ActivityPlan({
    required this.type,
    this.modality,
    this.distanceKm,
    this.effort = Effort.moderate,
    this.importance = ActivityImportance.routine,
    this.repeat,
    this.skipped = false,
    this.done = false,
    this.answers = const {},
  });

  static ActivityPlan? fromJson(Map<String, Object?> json) {
    final type = ActivityType.ofName(json['type'] as String?);
    if (type == null) return null;
    return ActivityPlan(
      type: type,
      modality: _modalityOf(type, json['modality']),
      distanceKm: (json['distanceKm'] as num?)?.toDouble(),
      effort: Effort.ofName(json['effort'] as String?) ?? Effort.moderate,
      importance:
          ActivityImportance.ofName(json['importance'] as String?) ??
          ActivityImportance.routine,
      repeat: ActivityRepeat.fromJson(json['repeat']),
      skipped: json['skipped'] as bool? ?? false,
      done: json['done'] as bool? ?? false,
      answers: switch (json['proposals']) {
        final Map<String, Object?> map => {
          for (final MapEntry(:key, :value) in map.entries)
            key: ?ProposalAnswer.ofName(value as String?),
        },
        _ => const {},
      },
    );
  }

  final ActivityType type;

  /// The cardio it is done as when more exact than its [type] says (a
  /// rower, a treadmill, a spin bike); `null` takes the type's own
  /// ([ActivityType.cardioModality]).
  final CardioModality? modality;
  final double? distanceKm;

  /// The cardio it is done as: its [modality], else its type's; `null`
  /// for lifting, a hard day of anything and a rest day.
  CardioModality? get cardioModality => modality ?? type.cardioModality;
  final Effort effort;
  final ActivityImportance importance;

  /// Set on the template of a series (`activity_series.dart`); its
  /// occurrences carry none.
  final ActivityRepeat? repeat;
  final bool skipped;

  /// The lifter said they did it, where nothing logged says so.
  final bool done;

  /// The lifter's answers to the proposals this activity raised, by the
  /// proposal's key (`ProgramProposal.key`): a declined one is not offered
  /// again.
  final Map<String, ProposalAnswer> answers;

  ActivityPlan copyWith({
    bool? skipped,
    bool? done,
    ActivityRepeat? repeat,
    bool noRepeat = false,
    Map<String, ProposalAnswer>? answers,
  }) => ActivityPlan(
    type: type,
    modality: modality,
    distanceKm: distanceKm,
    effort: effort,
    importance: importance,
    repeat: noRepeat ? null : repeat ?? this.repeat,
    skipped: skipped ?? this.skipped,
    done: done ?? this.done,
    answers: answers ?? this.answers,
  );

  /// This plan with [answer] to the proposal [key]; `null` forgets it.
  ActivityPlan answered(String key, ProposalAnswer? answer) => copyWith(
    answers: {
      for (final entry in answers.entries)
        if (entry.key != key) entry.key: entry.value,
      key: ?answer,
    },
  );

  Map<String, Object?> toJson() => {
    'type': type.name,
    if (modality case final m? when m != type.cardioModality) 'modality': m.id,
    'distanceKm': ?distanceKm,
    'effort': effort.name,
    if (importance != ActivityImportance.routine) 'importance': importance.name,
    'repeat': ?repeat?.toJson(),
    if (skipped) 'skipped': true,
    if (done) 'done': true,
    if (answers.isNotEmpty)
      'proposals': {for (final e in answers.entries) e.key: e.value.name},
  };
}

/// What the lifter answered to a proposal.
enum ProposalAnswer {
  /// Taken: the program day moved for this week.
  swapped,

  /// Taken: the program day is made lighter when it is started.
  lighter,

  /// Taken and done: the started workout of the day was made lighter.
  applied,

  /// Not wanted: not offered again.
  declined;

  static ProposalAnswer? ofName(String? name) =>
      values.where((value) => value.name == name).firstOrNull;
}

/// A stored modality, kept only where it is cardio of an activity that is
/// cardio: lifting, a hard day and a rest day have none.
CardioModality? _modalityOf(ActivityType type, Object? id) {
  if (type.cardioModality == null) return null;
  final modality = CardioModality.ofId(id is String ? id : null);
  return modality == CardioModality.other ? null : modality;
}
