import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/previous_performance.dart';
import 'package:soretoday/domain/model/rep_target.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/settings/weight_unit.dart';
import 'package:soretoday/domain/tips/weight_tips.dart';

/// The moment the tips are asked for in these tests.
final now = DateTime.utc(2026, 3, 20, 18);

const kgGrid = WeightGrid(WeightUnit.kg);

PlannedSet warm() => const PlannedSet(type: SetType.warmup);

PlannedSet work(String reps, {num? rir}) =>
    PlannedSet(reps: RepTarget.parse(reps), rir: rir);

/// [count] warm-ups, then a working set for each of [reps].
List<PlannedSet> plan(List<String> reps, {int warmups = 0, num? rir = 1}) => [
  for (var i = 0; i < warmups; i++) warm(),
  for (final range in reps) work(range, rir: rir),
];

LoggedSet logged(
  int index,
  num? weight,
  int? reps, {
  SetType type = SetType.working,
  num? rir,
  int daysAgo = 0,
  DateTime? modifiedAt,
}) => LoggedSet(
  type: type,
  index: index,
  loggedAt: now.subtract(Duration(days: daysAgo, minutes: 30 - index)),
  weight: weight,
  reps: reps,
  rir: rir,
  modifiedAt: modifiedAt,
);

PreviousPerformance session(int daysAgo, List<LoggedSet> sets) =>
    PreviousPerformance(
      at: now.subtract(Duration(days: daysAgo, hours: 1)),
      sets: sets,
    );

/// One earlier session, three days ago, with these working sets as
/// (weight, reps).
ExerciseHistory lastTime(List<(num, int)> working, {int daysAgo = 3}) =>
    ExerciseHistory(
      sessions: [
        session(daysAgo, [
          for (final (index, (weight, reps)) in working.indexed)
            logged(index, weight, reps, daysAgo: daysAgo),
        ]),
      ],
    );

/// A week easier than the one before it (RIR 1 then): a deload, when its
/// target is light enough.
const deloadWeek = WeekEffort(previousRir: 1);

SlotTips tipsFor(
  List<PlannedSet> plan, {
  ExerciseHistory history = const ExerciseHistory(),
  List<LoggedSet> today = const [],
  WeightGrid grid = kgGrid,
  DateTime? lastTrainedAt,
  bool isCompound = false,
  WeekEffort week = WeekEffort.none,
}) => suggestSets(
  plan: plan,
  grid: grid,
  now: now,
  logged: today,
  history: history,
  lastTrainedAt: lastTrainedAt,
  isCompound: isCompound,
  week: week,
);
