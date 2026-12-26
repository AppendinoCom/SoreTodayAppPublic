import 'dart:convert';

import '../model/planned_set.dart';
import '../model/workout.dart';
import 'watch_cardio.dart';
import 'watch_detail.dart';
import 'watch_event.dart';

/// Everything the watch shows, sent by the phone whenever it changes
/// (docs/watch/protocol.md, message `state`). The latest one wins.
class WatchState {
  const WatchState({
    required this.sentAt,
    this.workout,
    this.today,
    this.preview,
    this.finishedId,
    this.revision,
    this.language,
  });

  final DateTime sentAt;

  /// The language the app is shown in (`de`); the watch and the lock
  /// screen follow it.
  final String? language;

  /// The id of the workout finished last in the open window, so the watch
  /// can tell a workout finished on the phone (summary, saved to Health)
  /// from one thrown away (dropped); `null` when none was.
  final String? finishedId;

  /// Grows with every state the phone sends, across app restarts: the
  /// watch drops a state older than one it already has
  /// (docs/watch/protocol.md, "Reconciling"). Set just before sending.
  final int? revision;

  /// The workout in progress; `null` when none is.
  final WatchWorkout? workout;

  /// What the watch's Start offers when no workout is in progress.
  final WatchToday? today;

  /// Today's program day as it would start now, whole, with `id` empty:
  /// what the watch starts on its own with no phone in reach (W15).
  final WatchWorkout? preview;

  Map<String, Object?> toJson() => {
    'v': watchProtocolVersion,
    'type': 'state',
    'sentAt': sentAt.toUtc().toIso8601String(),
    'workout': workout?.toJson(),
    'today': today?.toJson(),
    'preview': ?preview?.toJson(),
    'finishedId': finishedId,
    'rev': ?revision,
    'language': ?language,
  };

  /// This state as sent under [revision].
  WatchState withRevision(int revision) => WatchState(
    sentAt: sentAt,
    workout: workout,
    today: today,
    preview: preview,
    finishedId: finishedId,
    revision: revision,
    language: language,
  );

  /// What the state says, without when it was sent: two states with the
  /// same key need not both be sent.
  String get contentKey {
    final json = toJson()
      ..remove('sentAt')
      ..remove('rev');
    return jsonEncode(json);
  }
}

/// The program day the phone's Today screen would start.
class WatchToday {
  const WatchToday({
    required this.name,
    required this.exerciseCount,
    this.weekNumber,
  });

  final String name;
  final int exerciseCount;

  /// The program week; `null` outside a program.
  final int? weekNumber;

  Map<String, Object?> toJson() => {
    'name': name,
    'exerciseCount': exerciseCount,
    'week': ?weekNumber,
  };
}

/// How the weights of a workout are shown. Values travel in kilograms; the
/// watch shows `kg × perKg`, rounded to one decimal.
class WatchUnit {
  const WatchUnit({required this.name, required this.perKg});

  final String name;
  final double perKg;
}

/// The workout in progress, resolved by the phone: the watch computes
/// nothing of its own.
class WatchWorkout {
  const WatchWorkout({
    required this.id,
    required this.name,
    required this.startedAt,
    required this.unit,
    required this.exercises,
    this.weekNumber,
    this.isFinished = false,
    this.current,
    this.zones,
    this.zoneAlerts = true,
    this.phaseHaptics = true,
    this.phaseCues = true,
    this.prefersWatchHeart = false,
    this.day,
    this.aliases = const [],
    this.restEndsAt,
    this.pausedSeconds = 0,
    this.pausedAt,
  });

  final String id;
  final String name;
  final int? weekNumber;
  final DateTime startedAt;
  final bool isFinished;
  final WatchUnit unit;
  final List<WatchExercise> exercises;

  /// The set the phone would do next; `null` when everything is done.
  final WatchSetRef? current;

  /// The lowest bpm of heart-rate zones 2 to 5; `null` without zones.
  final List<int>? zones;

  /// Whether the watch warns when out of a segment's target zone (W12·a).
  final bool zoneAlerts;

  /// Whether a change of phase plays its pattern on the wrist, and shows
  /// as the full-screen card there.
  final bool phaseHaptics;
  final bool phaseCues;

  /// Whether the watch's own sensor comes before a strap the phone
  /// forwards (the strap then stands in while the sensor is silent).
  final bool prefersWatchHeart;

  /// The program day it is made from; set on the preview, so a workout
  /// the watch starts alone can be made from the same day.
  final ProgramPosition? day;

  /// Workout ids the watch made on its own that were merged into this one.
  final List<String> aliases;

  /// When the rest running on the phone ends, however it was started (a
  /// set logged, the Rest button) and moved since; `null` while none runs.
  /// The watch shows the same rest (docs/watch/protocol.md, "rest").
  final DateTime? restEndsAt;

  /// Seconds of pauses that ended, and the start of the pause going on
  /// (`null` while it runs): the watch's clock leaves them out and stands
  /// still while paused (docs/adr/0006-workout-pause.md).
  final int pausedSeconds;
  final DateTime? pausedAt;

  /// This workout with [restEndsAt] as the rest running now.
  WatchWorkout withRest(DateTime? restEndsAt) => WatchWorkout(
    id: id,
    name: name,
    startedAt: startedAt,
    unit: unit,
    exercises: exercises,
    weekNumber: weekNumber,
    isFinished: isFinished,
    current: current,
    zones: zones,
    zoneAlerts: zoneAlerts,
    phaseHaptics: phaseHaptics,
    phaseCues: phaseCues,
    prefersWatchHeart: prefersWatchHeart,
    day: day,
    aliases: aliases,
    restEndsAt: restEndsAt,
    pausedSeconds: pausedSeconds,
    pausedAt: pausedAt,
  );

  /// Whether the lifter did anything in it: a set logged, an exercise
  /// skipped or completed. The rule of the Live Activity
  /// (`LiveActivityRules.hasWork`) and of the watch (`WorkoutView.hasWork`).
  bool get hasWork => exercises.any(
    (e) => e.isSkipped || e.isCompleted || e.sets.any((s) => s.logged != null),
  );

  /// How long after its start a workout opened on the iPhone goes to the
  /// watch untouched (W16): long enough for a watch that was out of reach
  /// a moment, short enough that an old open workout (the phone app
  /// started again mid-workout) does not take over the watch.
  static const freshStart = Duration(minutes: 5);

  /// Whether the watch takes it up by itself at [now]: while it is fresh
  /// ([freshStart]), so pressing Start on the iPhone puts the watch on the
  /// first set, and later once it has work or when it opens on cardio.
  /// The watch's own rule (`WorkoutView.goesToWatch`) is the same.
  bool goesToWatch(DateTime now) =>
      opensByItself || now.difference(startedAt) < freshStart;

  /// Whether the watch takes it up by itself at any age: once it has
  /// work, or at once when it opens on cardio, which the watch runs as its
  /// own session.
  bool get opensByItself {
    if (hasWork) return true;
    final key = current?.exerciseKey;
    final first =
        exercises.where((e) => e.key == key).firstOrNull ??
        exercises.where((e) => !e.isSkipped && !e.isCompleted).firstOrNull;
    return first?.cardio != null;
  }

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'week': ?weekNumber,
    'startedAt': startedAt.toUtc().toIso8601String(),
    'finished': isFinished,
    'unit': unit.name,
    'perKg': unit.perKg,
    'exercises': [for (final exercise in exercises) exercise.toJson()],
    'current': current?.toJson(),
    'zones': ?zones,
    if (!zoneAlerts) 'zoneAlerts': false,
    if (!phaseHaptics) 'phaseHaptics': false,
    if (!phaseCues) 'phaseCues': false,
    if (prefersWatchHeart) 'heartPrimary': 'watch',
    'day': ?(day == null ? null : watchDayJson(day!)),
    if (aliases.isNotEmpty) 'aliases': aliases,
    'restEndsAt': ?restEndsAt?.toUtc().toIso8601String(),
    if (pausedSeconds > 0) 'pausedSeconds': pausedSeconds,
    'pausedAt': ?pausedAt?.toUtc().toIso8601String(),
    'stats': watchStatsOf(exercises).toJson(),
  };
}

/// One exercise of the workout with its sets.
class WatchExercise {
  const WatchExercise({
    required this.key,
    required this.name,
    required this.sets,
    this.isSkipped = false,
    this.isCompleted = false,
    this.crownWeights = const [],
    this.start,
    this.supersetGroup,
    this.note,
    this.ownNote,
    this.plan,
    this.choices = const [],
    this.substitutes = const [],
    this.cardio,
  });

  /// `ExerciseSheet.key`; events name the exercise by it.
  final String key;
  final String name;
  final bool isSkipped;

  /// Completed early (on the phone or the watch): its open sets are not
  /// done and the watch passes over them, as over a skipped exercise's.
  final bool isCompleted;
  final List<WatchSet> sets;

  /// The weights the watch's weight wheel (and an older watch's Crown)
  /// offers, in kilograms, lightest first: the grid of the phone's tips
  /// around the weights the sets start from (`wheelWeights`). Empty when
  /// the weight cannot be changed on the watch: no wheel.
  final List<double> crownWeights;

  /// What the sets start from, where the lifter picked it on the watch;
  /// `null`: the watch's default (the suggestion, else last time).
  final StartSource? start;

  /// The plan's superset this exercise belongs to (`A`, `B`…), if any.
  final String? supersetGroup;

  /// The plan's note for the exercise, read-only on the watch.
  final String? note;

  /// The lifter's own note the phone's card shows (the newest one).
  final String? ownNote;

  /// The plan's working sets at a glance (the watch's detail page).
  final WatchPlan? plan;

  /// For a load picked from a list (bands, levels): the list in order,
  /// easier to harder. Empty otherwise.
  final List<WatchChoice> choices;

  /// What can stand in for the exercise in this workout, best first.
  final List<WatchSubstitute> substitutes;

  /// Set for a cardio exercise: the watch runs it as a session (W12).
  final WatchCardio? cardio;

  Map<String, Object?> toJson() => {
    'key': key,
    'name': name,
    'skipped': isSkipped,
    if (isCompleted) 'completed': true,
    'sets': [for (final set in sets) set.toJson()],
    'crownWeights': crownWeights,
    'start': ?start?.name,
    'superset': ?supersetGroup,
    'note': ?note,
    'ownNote': ?ownNote,
    'plan': ?plan?.toJson(),
    if (choices.isNotEmpty)
      'choices': [for (final choice in choices) choice.toJson()],
    if (substitutes.isNotEmpty)
      'substitutes': [for (final s in substitutes) s.toJson()],
    'cardio': ?cardio?.toJson(),
  };
}

/// One value of a load list: its label and `#RRGGBB` colour.
class WatchChoice {
  const WatchChoice({required this.label, this.color});

  final String label;
  final String? color;

  Map<String, Object?> toJson() => {'label': label, 'color': ?color};
}

/// An exercise the watch offers as a swap (W10), with why in a few words.
class WatchSubstitute {
  const WatchSubstitute({
    required this.exerciseId,
    required this.name,
    required this.reason,
  });

  final String exerciseId;
  final String name;
  final String reason;

  Map<String, Object?> toJson() => {
    'id': exerciseId,
    'name': name,
    'reason': reason,
  };
}

/// How a set is entered, as far as the watch is concerned.
enum WatchSetKind {
  /// Weight (or body weight) × reps: the watch can change both.
  weight,

  /// A load named in free text: shown, not changed.
  text,

  /// A load picked from the exercise's list (`WatchExercise.choices`):
  /// the Crown walks the list.
  choice,

  /// A set by time (a hold, a plank): Start, count up, Done.
  time,

  /// A set by distance (a carry): logged as suggested.
  distance,

  /// Anything else: shown and logged as suggested.
  other,
}

/// One set as the watch shows it.
class WatchSet {
  const WatchSet({
    required this.type,
    required this.index,
    required this.kind,
    required this.suggested,
    this.last,
    this.logged,
    this.entered,
    this.repsMin,
    this.repsMax,
    this.rir,
    this.restSeconds,
    this.segment,
  });

  final SetType type;
  final int index;
  final WatchSetKind kind;

  /// What Done logs by default.
  final WatchSetValues suggested;

  /// What was done in this set last time, when there is one.
  final WatchSetValues? last;

  /// What is logged already, on either device.
  final WatchSetValues? logged;

  /// What the lifter typed into the phone's row of this set and has not
  /// ticked yet (only the fields typed). The watch starts the set from it
  /// (docs/watch/protocol.md, `entered`); `null` once logged or cleared.
  final WatchSetValues? entered;

  /// The plan's rep range, when it gives one.
  final int? repsMin;
  final int? repsMax;

  /// The plan's target reps in reserve; only where the plan asks for it,
  /// never on a warm-up.
  final num? rir;

  /// Rest after the set, in seconds.
  final int? restSeconds;

  /// The cardio target of the set as a segment of a session.
  final WatchSegment? segment;

  Map<String, Object?> toJson() => {
    'type': type.name,
    'index': index,
    'kind': kind.name,
    'suggested': suggested.toJson(),
    'last': last?.toJson(),
    'logged': logged?.toJson(),
    'entered': ?entered?.toJson(),
    'repsMin': ?repsMin,
    'repsMax': ?repsMax,
    'rir': ?rir,
    'rest': ?restSeconds,
    'segment': ?segment?.toJson(),
  };
}

/// A program day as the watch carries it: `{program, cycle, week, day}`.
Map<String, Object?> watchDayJson(ProgramPosition day) => {
  'program': day.programId,
  'cycle': day.cycle,
  'week': day.weekNumber,
  'day': day.dayId,
};

/// The day [json] names; `null` when it names none.
ProgramPosition? watchDayOf(Object? json) {
  if (json is! Map) return null;
  final program = json['program'];
  final cycle = json['cycle'];
  final week = json['week'];
  final day = json['day'];
  if (program is! String || cycle is! int || week is! int || day is! String) {
    return null;
  }
  return ProgramPosition(
    programId: program,
    cycle: cycle,
    weekNumber: week,
    dayId: day,
  );
}
