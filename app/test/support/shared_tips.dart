import 'package:soretoday/domain/gym/gym.dart';
import 'package:soretoday/domain/model/exercise.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/model/week_kind.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/plan/without_effort.dart';
import 'package:soretoday/domain/progression/progression_rule.dart';
import 'package:soretoday/domain/progression/rule_step.dart';
import 'package:soretoday/domain/run/week_kinds.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';
import 'package:soretoday/domain/tips/weight_tips.dart';
import 'package:soretoday/domain/wellness/workout_readiness.dart';
import 'package:soretoday/domain/workout_sheet.dart';
import 'package:soretoday/domain/workout_sheet/percent_references.dart';
import 'package:soretoday/domain/workout_sheet/sheet_tips.dart';

/// Reading and answering the shared cases of the weight tips
/// (`fixtures/weight-tips.json`), which the API answers too.

typedef Json = Map<String, Object?>;

/// The moment the tips of a shared case are asked for.
final sharedNow = DateTime.utc(2026, 12, 23, 18);

final _set = RegExp(
  r'^([a-zA-Z]+)(\d+) (-|[\d.]+)(?:x(\d+))?(?:@([\d.]+))?(?: (\d+)s)?$',
);

/// `working1 80x8@2` or `working0 - 45s` as a logged set.
LoggedSet _logged(String text, DateTime at) {
  final match = _set.firstMatch(text)!;
  final weight = match[3] == '-' ? null : num.parse(match[3]!);
  final seconds = match[6];
  return LoggedSet(
    type: SetType.values.byName(match[1]!),
    index: int.parse(match[2]!),
    loggedAt: at,
    weight: weight,
    reps: match[4] == null ? null : int.parse(match[4]!),
    rir: match[5] == null ? null : num.parse(match[5]!),
    seconds: seconds == null ? null : int.parse(seconds),
  );
}

List<LoggedSet> _sets(Object? texts, DateTime start) => [
  for (final (i, text) in ((texts as List<Object?>?) ?? const []).indexed)
    _logged(text! as String, start.add(Duration(minutes: 5 * (i + 1)))),
];

/// The weeks an earlier session can be of: a normal one, an intro one, a
/// deload.
final _weekKinds = WeekKinds(const {
  'p': [WeekKind.normal, WeekKind.intro, WeekKind.deload],
});

Workout _session(int index, Json json) {
  final ago = Duration(hours: ((json['ago']! as num) * 24).round());
  final start = sharedNow.subtract(ago);
  final kind = WeekKind.values.byName(json['week'] as String? ?? 'normal');
  return Workout(
    id: 's$index',
    startedAt: start,
    position: ProgramPosition(
      programId: 'p',
      cycle: 1,
      weekNumber: WeekKind.values.indexOf(kind) + 1,
      dayId: 'd',
    ),
    readiness: WorkoutReadiness.fromJson({'level': json['ease']}),
    exercises: [
      WorkoutExercise(
        exerciseId: json['exercise'] as String? ?? 'x',
        slotId: json['slot'] as String?,
        sets: _sets(json['sets'], start),
      ),
    ],
  );
}

WeekEffort _week(Json json) => WeekEffort(
  previousRir: json['previousRir'] as num?,
  kind: WeekKind.values.byName(json['kind'] as String? ?? 'normal'),
  isKindSet: json['isKindSet'] == true,
);

DateTime? _ago(Object? days) => days == null
    ? null
    : sharedNow.subtract(Duration(hours: ((days as num) * 24).round()));

/// The past a shared case names, of its exercise `x` and any other.
TrainingHistory sharedHistory(Json json) {
  final sessions = (json['sessions'] as List<Object?>? ?? const [])
      .cast<Json>();
  return TrainingHistory(
    workouts: [for (final (i, s) in sessions.indexed) _session(i, s)],
    resets: {'x': ?_ago(json['reset'])},
    lastTrainedAt: _ago(json['lastTrained']),
    weekKinds: _weekKinds,
  );
}

/// The sheet of a shared case and its tips, as the workout screen has them.
(ExerciseSheet, SlotTips) sharedTips(Json json) {
  final written = Slot.fromJson({
    'id': 'a',
    'exercise': 'x',
    ...json['slot']! as Json,
  });
  final tracks = json['effort'] != 'off';
  final slot = tracks ? written : withoutEffortTargets(written);
  final exercise = json['exercise']! as Json;
  final week = json['week'] == null ? null : _week(json['week']! as Json);
  final history = sharedHistory(json);
  final exercises = {
    'x': Exercise(
      id: 'x',
      name: exercise['name']! as String,
      equipment: (exercise['equipment']! as List<Object?>).cast<String>(),
    ),
  };
  final prefs = AppPrefs.fromMap(json['settings'] as Json? ?? const {});
  final gym = json['gym'] == null
      ? null
      : Gym.fromJson({'id': 'g', 'name': 'G', ...json['gym']! as Json});
  final sheets = buildWorkoutSheets(
    plan: Routine(id: 'r', name: 'R', slots: [slot]),
    workout: Workout(
      id: 'w',
      startedAt: sharedNow.subtract(const Duration(hours: 1)),
      exercises: [
        WorkoutExercise(
          exerciseId: 'x',
          slotId: 'a',
          isSkipped: json['skipped'] == true,
          extraSets: {if (json['extra'] == true) SetType.working: 1},
          sets: _sets(
            json['today'],
            sharedNow.subtract(const Duration(hours: 1)),
          ),
        ),
      ],
    ),
    history: history,
  );
  // An exercise standing in for the slot's own has its sets before it.
  final sheet = withPercentReferences(
    sheets,
    exercises: exercises,
    prefs: prefs,
    gym: gym,
    history: history,
    now: sharedNow,
  ).firstWhere((sheet) => sheet.exerciseId == 'x');
  final tips = sheetTips(
    sheet,
    exercise: exercises['x'],
    prefs: prefs,
    gym: gym,
    history: history,
    now: sharedNow,
    week: week == null
        ? WeekEffort.none
        : tracks
        ? week
        : week.withStoredRirs([
            for (final set in written.sets)
              if (set.type == SetType.working) set.rir,
          ]),
    routineRule: ProgressionRule.fromJson(json['routineRule']),
    ease: ReadinessEase.values.byName(json['ease'] as String? ?? 'none'),
  );
  return (sheet, tips);
}

/// To four decimals: both sides say the same number the same way.
num? roundShared(num? value) =>
    value == null ? null : (value * 10000).round() / 10000;

/// A step of a progression rule as the fixtures write it.
Json writtenStep(RuleStep step) => {
  'rule': step.rule.jsonName,
  'outcome': step.outcome.name,
  'weight': ?roundShared(step.weight),
  'baseWeight': ?roundShared(step.baseWeight),
  'reps': ?step.repsMin,
  'seconds': ?step.seconds,
  'baseSeconds': ?step.baseSeconds,
  'reached': ?step.reached,
  'misses': step.misses,
  'missLimit': ?step.missLimit,
};

Json _tip(ExerciseSheet sheet, SetLine line, SetTip tip) => {
  'reason': tip.reason.name,
  'trend': tipTrend(tip).name,
  'weight': ?roundShared(tip.weight),
  if (tip.repsMin != null || tip.repsMax != null)
    'reps': [tip.repsMin, tip.repsMax],
  'rir': ?tipRir(sheet, line, tip),
  'baseWeight': ?roundShared(tip.baseWeight),
  'baseReps': ?tip.baseReps,
  'repsOff': ?tip.repsOff,
  'factor': ?roundShared(tip.factor),
  'seconds': ?tip.seconds,
  if (tip.orMore) 'orMore': true,
  if (tip.rule case final rule?) 'rule': writtenStep(rule),
  'percent': ?tip.percent?.label,
  'oneRepMax': ?roundShared(tip.oneRepMax),
};

/// What the app says about a shared case, written as the fixture has it.
Json sharedTipsAnswer(Json json) {
  final (sheet, tips) = sharedTips(json);
  final next = nextLine(sheet);
  final planned = {
    for (final line in sheet.lines)
      if (line.hasPlannedLoad)
        '${line.type.name}${line.index}': [
          roundShared(line.reference!.weight),
          line.reference!.reps,
        ],
  };
  return {
    'lines': {
      for (final line in sheet.lines)
        '${line.type.name}${line.index}': switch (tipOfLine(tips, line)) {
          final tip? => _tip(sheet, line, tip),
          null => null,
        },
    },
    if (next != null) 'next': '${next.type.name}${next.index}',
    'easyWeek': ?tips.easyWeek?.name,
    'deloadRir': ?tips.deloadRir,
    'breakDays': ?tips.breakDays,
    if (planned.isNotEmpty) 'planned': planned,
  };
}
