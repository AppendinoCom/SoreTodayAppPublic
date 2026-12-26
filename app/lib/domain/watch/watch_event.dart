import '../cardio/cardio_clock_sync.dart';
import '../model/planned_set.dart';
import '../model/workout.dart';
import 'watch_start.dart';
import 'watch_view.dart';

export 'watch_start.dart' show StartSource;

/// The version of the watch protocol this app speaks (docs/watch/protocol.md).
/// A message of a newer major version is not understood and is dropped.
const watchProtocolVersion = 1;

/// Something that happened on the Apple Watch, sent to the phone to apply.
/// Events are append-only: each carries its own id and the watch's time.
sealed class WatchEvent {
  const WatchEvent({required this.id, required this.at});

  /// Unique per event (a UUID made on the watch); a repeat is the same event.
  final String id;

  /// When it happened on the watch.
  final DateTime at;

  String get kind;

  Map<String, Object?> get _fields;

  Map<String, Object?> toJson() => {
    'v': watchProtocolVersion,
    'id': id,
    'at': at.toUtc().toIso8601String(),
    'kind': kind,
    ..._fields,
  };

  /// The event in [json]; `null` for one this app cannot read: another
  /// major version, an unknown kind or a missing field.
  static WatchEvent? fromJson(Map<String, Object?> json) {
    try {
      if (json['v'] != watchProtocolVersion) return null;
      final id = json['id']! as String;
      final at = DateTime.parse(json['at']! as String);
      return switch (json['kind']) {
        'sessionStarted' => SessionStarted(
          id: id,
          at: at,
          workoutId: json['workoutId']! as String,
        ),
        'setLogged' || 'setEdited' => _setEvent(json, id, at),
        'setSkipped' => SetSkipped(
          id: id,
          at: at,
          workoutId: json['workoutId']! as String,
          set: WatchSetRef.fromJson(json),
        ),
        'exerciseSkipped' => ExerciseSkipped(
          id: id,
          at: at,
          workoutId: json['workoutId']! as String,
          exerciseKey: json['exerciseKey']! as String,
        ),
        'exerciseOpened' => ExerciseOpened(
          id: id,
          at: at,
          workoutId: json['workoutId']! as String,
          exerciseKey: json['exerciseKey']! as String,
        ),
        'startChosen' => _startChosen(json, id, at),
        'exerciseCompleted' => ExerciseCompleted(
          id: id,
          at: at,
          workoutId: json['workoutId']! as String,
          exerciseKey: json['exerciseKey']! as String,
        ),
        'setAdded' => SetAdded(
          id: id,
          at: at,
          workoutId: json['workoutId']! as String,
          exerciseKey: json['exerciseKey']! as String,
          type: SetType.values.byName(json['setType']! as String),
        ),
        'exerciseSwapped' => ExerciseSwapped(
          id: id,
          at: at,
          workoutId: json['workoutId']! as String,
          exerciseKey: json['exerciseKey']! as String,
          exerciseId: json['exerciseId']! as String,
        ),
        'workoutFinished' => WorkoutFinished(
          id: id,
          at: at,
          workoutId: json['workoutId']! as String,
          healthSaved: json['healthSaved'] as bool? ?? false,
        ),
        'workoutDiscarded' => WorkoutDiscarded(
          id: id,
          at: at,
          workoutId: json['workoutId']! as String,
        ),
        'startRequested' => StartRequested(id: id, at: at),
        'cardioControl' => CardioControl(
          id: id,
          at: at,
          workoutId: json['workoutId']! as String,
          exerciseKey: json['exerciseKey']! as String,
          action: CardioAction.ofName(json['action'] as String?)!,
          segment: (json['segment'] as num?)?.round(),
        ),
        'restChanged' => RestChanged(
          id: id,
          at: at,
          workoutId: json['workoutId']! as String,
          endsAt: switch (json['endsAt']) {
            final String text => DateTime.parse(text),
            _ => null,
          },
        ),
        'workoutStarted' => WorkoutStarted(
          id: id,
          at: at,
          workoutId: json['workoutId']! as String,
          day: watchDayOf(json['day']),
        ),
        _ => null,
      };
    } on Object {
      return null;
    }
  }

  static WatchEvent _setEvent(
    Map<String, Object?> json,
    String id,
    DateTime at,
  ) {
    final set = WatchSetRef.fromJson(json);
    final values = WatchSetValues.fromJson(json);
    final workoutId = json['workoutId']! as String;
    return json['kind'] == 'setLogged'
        ? SetLogged(
            id: id,
            at: at,
            workoutId: workoutId,
            set: set,
            values: values,
          )
        : SetEdited(
            id: id,
            at: at,
            workoutId: workoutId,
            set: set,
            values: values,
          );
  }
}

/// Which set of which exercise an event is about: the exercise's sheet key
/// (`ExerciseSheet.key`), the kind of set and its position among its kind.
class WatchSetRef {
  const WatchSetRef({
    required this.exerciseKey,
    required this.type,
    required this.index,
  });

  factory WatchSetRef.fromJson(Map<String, Object?> json) => WatchSetRef(
    exerciseKey: json['exerciseKey']! as String,
    type: SetType.values.byName(json['setType']! as String),
    index: json['index']! as int,
  );

  final String exerciseKey;
  final SetType type;
  final int index;

  Map<String, Object?> toJson() => {
    'exerciseKey': exerciseKey,
    'setType': type.name,
    'index': index,
  };
}

/// What a set on the watch was logged with. Weights in kilograms.
class WatchSetValues {
  const WatchSetValues({
    this.weight,
    this.weightText,
    this.reps,
    this.seconds,
    this.meters,
    this.rir,
    this.heartRate,
    this.maxHeartRate,
    this.zoneSeconds,
    this.effort,
  });

  factory WatchSetValues.fromJson(Map<String, Object?> json) => WatchSetValues(
    weight: json['weight'] as num?,
    weightText: json['weightText'] as String?,
    reps: (json['reps'] as num?)?.toInt(),
    seconds: (json['seconds'] as num?)?.toInt(),
    meters: json['meters'] as num?,
    rir: json['rir'] as num?,
    heartRate: (json['hr'] as num?)?.round(),
    maxHeartRate: (json['hrMax'] as num?)?.round(),
    zoneSeconds: switch (json['zones']) {
      final List<Object?> list when list.length == 5 => [
        for (final v in list) v is num ? v.round() : 0,
      ],
      _ => null,
    },
    effort: (json['effort'] as num?)?.round(),
  );

  final num? weight;
  final String? weightText;
  final int? reps;
  final int? seconds;
  final num? meters;
  final num? rir;

  /// Cardio: average and highest heart rate of the set, seconds in each
  /// of the five zones and how hard it felt (1–10).
  final int? heartRate;
  final int? maxHeartRate;
  final List<int>? zoneSeconds;
  final int? effort;

  bool get isEmpty =>
      weight == null &&
      weightText == null &&
      reps == null &&
      seconds == null &&
      meters == null;

  Map<String, Object?> toJson() => {
    'weight': ?weight,
    'weightText': ?weightText,
    'reps': ?reps,
    'seconds': ?seconds,
    'meters': ?meters,
    'rir': ?rir,
    'hr': ?heartRate,
    'hrMax': ?maxHeartRate,
    'zones': ?zoneSeconds,
    'effort': ?effort,
  };
}

/// The watch started its Health workout session for a workout: from now
/// on the watch saves it to Health, so the phone must not.
final class SessionStarted extends WatchEvent {
  const SessionStarted({
    required super.id,
    required super.at,
    required this.workoutId,
  });

  final String workoutId;

  @override
  String get kind => 'sessionStarted';

  @override
  Map<String, Object?> get _fields => {'workoutId': workoutId};
}

/// A set done on the watch with the values shown (Done).
final class SetLogged extends WatchEvent {
  const SetLogged({
    required super.id,
    required super.at,
    required this.workoutId,
    required this.set,
    required this.values,
  });

  final String workoutId;
  final WatchSetRef set;
  final WatchSetValues values;

  @override
  String get kind => 'setLogged';

  @override
  Map<String, Object?> get _fields => {
    'workoutId': workoutId,
    ...set.toJson(),
    ...values.toJson(),
  };
}

/// A set logged before, corrected on the watch.
final class SetEdited extends WatchEvent {
  const SetEdited({
    required super.id,
    required super.at,
    required this.workoutId,
    required this.set,
    required this.values,
  });

  final String workoutId;
  final WatchSetRef set;
  final WatchSetValues values;

  @override
  String get kind => 'setEdited';

  @override
  Map<String, Object?> get _fields => {
    'workoutId': workoutId,
    ...set.toJson(),
    ...values.toJson(),
  };
}

/// A set passed over on the watch: nothing is logged for it.
final class SetSkipped extends WatchEvent {
  const SetSkipped({
    required super.id,
    required super.at,
    required this.workoutId,
    required this.set,
  });

  final String workoutId;
  final WatchSetRef set;

  @override
  String get kind => 'setSkipped';

  @override
  Map<String, Object?> get _fields => {'workoutId': workoutId, ...set.toJson()};
}

/// An exercise passed on, from the watch.
final class ExerciseSkipped extends WatchEvent {
  const ExerciseSkipped({
    required super.id,
    required super.at,
    required this.workoutId,
    required this.exerciseKey,
  });

  final String workoutId;
  final String exerciseKey;

  @override
  String get kind => 'exerciseSkipped';

  @override
  Map<String, Object?> get _fields => {
    'workoutId': workoutId,
    'exerciseKey': exerciseKey,
  };
}

/// The lifter picked an exercise in the watch's overview (W9): the phone
/// opens its card, which makes it the exercise in focus.
final class ExerciseOpened extends WatchEvent {
  const ExerciseOpened({
    required super.id,
    required super.at,
    required this.workoutId,
    required this.exerciseKey,
  });

  final String workoutId;
  final String exerciseKey;

  @override
  String get kind => 'exerciseOpened';

  @override
  Map<String, Object?> get _fields => {
    'workoutId': workoutId,
    'exerciseKey': exerciseKey,
  };
}

/// The lifter picked on the watch what the sets of an exercise start
/// from: today's suggestion or last time (`StartSource`). The phone's rows
/// of it start from the same values.
final class StartChosen extends WatchEvent {
  const StartChosen({
    required super.id,
    required super.at,
    required this.workoutId,
    required this.exerciseKey,
    required this.source,
  });

  final String workoutId;
  final String exerciseKey;
  final StartSource source;

  @override
  String get kind => 'startChosen';

  @override
  Map<String, Object?> get _fields => {
    'workoutId': workoutId,
    'exerciseKey': exerciseKey,
    'source': source.name,
  };
}

/// A `startChosen` with a source this app knows; `null` otherwise.
StartChosen? _startChosen(Map<String, Object?> json, String id, DateTime at) {
  final source = StartSource.named(json['source']);
  if (source == null) return null;
  return StartChosen(
    id: id,
    at: at,
    workoutId: json['workoutId']! as String,
    exerciseKey: json['exerciseKey']! as String,
    source: source,
  );
}

/// An exercise called done on the watch with sets still open: what was
/// logged of it stays, the open sets are not done (W4).
final class ExerciseCompleted extends WatchEvent {
  const ExerciseCompleted({
    required super.id,
    required super.at,
    required this.workoutId,
    required this.exerciseKey,
  });

  final String workoutId;
  final String exerciseKey;

  @override
  String get kind => 'exerciseCompleted';

  @override
  Map<String, Object?> get _fields => {
    'workoutId': workoutId,
    'exerciseKey': exerciseKey,
  };
}

/// One more set of [type] after the last one of the exercise (W4).
final class SetAdded extends WatchEvent {
  const SetAdded({
    required super.id,
    required super.at,
    required this.workoutId,
    required this.exerciseKey,
    required this.type,
  });

  final String workoutId;
  final String exerciseKey;
  final SetType type;

  @override
  String get kind => 'setAdded';

  @override
  Map<String, Object?> get _fields => {
    'workoutId': workoutId,
    'exerciseKey': exerciseKey,
    'setType': type.name,
  };
}

/// The exercise is done as [exerciseId] in this workout (W10).
final class ExerciseSwapped extends WatchEvent {
  const ExerciseSwapped({
    required super.id,
    required super.at,
    required this.workoutId,
    required this.exerciseKey,
    required this.exerciseId,
  });

  final String workoutId;
  final String exerciseKey;
  final String exerciseId;

  @override
  String get kind => 'exerciseSwapped';

  @override
  Map<String, Object?> get _fields => {
    'workoutId': workoutId,
    'exerciseKey': exerciseKey,
    'exerciseId': exerciseId,
  };
}

/// The workout finished on the watch. [healthSaved] says the watch saved
/// it to Health itself.
final class WorkoutFinished extends WatchEvent {
  const WorkoutFinished({
    required super.id,
    required super.at,
    required this.workoutId,
    this.healthSaved = false,
  });

  final String workoutId;
  final bool healthSaved;

  @override
  String get kind => 'workoutFinished';

  @override
  Map<String, Object?> get _fields => {
    'workoutId': workoutId,
    'healthSaved': healthSaved,
  };
}

/// The lifter tapped Start on the watch: the phone starts what its Today
/// card offers (`WatchToday`) and sends the workout back.
final class StartRequested extends WatchEvent {
  const StartRequested({required super.id, required super.at});

  @override
  String get kind => 'startRequested';

  @override
  Map<String, Object?> get _fields => const {};
}

/// The watch started a workout on its own, with no phone in reach (W15),
/// from the preview of [day]: the phone makes the workout under
/// [workoutId], started at [at], when it gets this.
final class WorkoutStarted extends WatchEvent {
  const WorkoutStarted({
    required super.id,
    required super.at,
    required this.workoutId,
    this.day,
  });

  final String workoutId;
  final ProgramPosition? day;

  @override
  String get kind => 'workoutStarted';

  @override
  Map<String, Object?> get _fields => {
    'workoutId': workoutId,
    'day': ?(day == null ? null : watchDayJson(day!)),
  };
}

/// The lifter started, paused, resumed, moved on or ended the cardio
/// session of [exerciseKey] on the watch at [at]: the phone's clock of
/// that session does the same at the same moment, so both show one time.
final class CardioControl extends WatchEvent {
  const CardioControl({
    required super.id,
    required super.at,
    required this.workoutId,
    required this.exerciseKey,
    required this.action,
    this.segment,
  });

  final String workoutId;
  final String exerciseKey;
  final CardioAction action;

  /// The phone's number of the segment the watch was on.
  final int? segment;

  @override
  String get kind => 'cardioControl';

  @override
  Map<String, Object?> get _fields => {
    'workoutId': workoutId,
    'exerciseKey': exerciseKey,
    'action': action.name,
    'segment': ?segment,
  };
}

/// The lifter changed the rest on the watch at [at]: Skip ([endsAt]
/// `null`) or the Crown (it now ends at [endsAt]). The phone's rest timer
/// does the same, so its sound, notification and lock screen follow.
final class RestChanged extends WatchEvent {
  const RestChanged({
    required super.id,
    required super.at,
    required this.workoutId,
    this.endsAt,
  });

  final String workoutId;
  final DateTime? endsAt;

  @override
  String get kind => 'restChanged';

  @override
  Map<String, Object?> get _fields => {
    'workoutId': workoutId,
    'endsAt': ?endsAt?.toUtc().toIso8601String(),
  };
}

/// The lifter ended the workout on the watch and threw it away (End →
/// Discard): the phone discards it as its own Discard does.
final class WorkoutDiscarded extends WatchEvent {
  const WorkoutDiscarded({
    required super.id,
    required super.at,
    required this.workoutId,
  });

  final String workoutId;

  @override
  String get kind => 'workoutDiscarded';

  @override
  Map<String, Object?> get _fields => {'workoutId': workoutId};
}
