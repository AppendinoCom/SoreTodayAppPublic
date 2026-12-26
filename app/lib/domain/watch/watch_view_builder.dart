import '../cardio/cardio_block.dart';
import '../cardio/cardio_modality.dart';
import '../cardio/cardio_plan.dart';
import '../cardio/heart_zones.dart';
import '../cardio/segment_clock.dart';
import '../model/planned_set.dart';
import '../model/slot.dart';
import '../model/workout.dart';
import '../rest/rest_rules.dart';
import '../settings/weight_step.dart';
import '../settings/weight_unit.dart';
import '../tips/tip.dart';
import '../tips/weight_grid.dart';
import '../workout_sheet.dart';
import '../workout_sheet/effort.dart';
import '../workout_sheet/exercise_completion.dart';
import '../workout_sheet/set_entry.dart';
import '../workout_sheet/sheet_tips.dart';
import '../workout_sheet/workout_focus.dart';
import 'watch_cardio.dart';
import 'watch_detail.dart';
import 'watch_event.dart';
import 'watch_start.dart';
import 'watch_view.dart';
import 'watch_weights.dart';

/// The workout as the watch shows it: every set with what Done logs by
/// default, what was done last time and what is logged already.
///
/// What Done logs follows the phone's set row: the weight tip of the set
/// when there is one, otherwise the value an untyped tick logs
/// (`SetLine.reference`); the reps are the plan's (inside a rep range:
/// last time's, kept in the range), otherwise last time's.
///
/// [tips] and [grids] are per `ExerciseSheet.key`: the weight tips of an
/// exercise and the weights they are rounded to (`sheetGrid`), which the
/// watch's weight wheel offers (`wheelWeights`). Without a grid the
/// wheel steps by [weightStep] in [unit]. [bodyweight] are the keys of
/// exercises done with the body's own weight: their wheel starts at no
/// added weight, and is left out while no set has a weight.
///
/// [entered] are the values typed into the phone's rows and not ticked
/// yet, per exercise key and set: each open set carries its own as
/// `entered`, and an entered weight is on the weight wheel as it is.
///
/// `current` is the next set of the exercise in focus ([focusKey], the
/// phone's `WorkoutView.focusKey`), never simply the first open exercise
/// of the plan: done out of order, the watch shows what the lifter does.
WatchWorkout buildWatchWorkout({
  required Workout workout,
  required String name,
  int? weekNumber,
  required List<ExerciseSheet> sheets,
  required Map<String, String> exerciseNames,
  Map<String, SlotTips> tips = const {},
  Map<String, WeightGrid> grids = const {},
  Set<String> bodyweight = const {},
  Map<String, StartSource> starts = const {},
  Map<String, Map<SetPlace, SetEntry>> entered = const {},
  Map<String, List<WatchSubstitute>> substitutes = const {},
  Map<String, String> notes = const {},
  Map<String, String> ownNotes = const {},
  Map<String, CardioModality> modalities = const {},
  Map<String, SegmentClock> clocks = const {},
  HeartZones? zones,
  bool zoneAlerts = true,
  bool phaseHaptics = true,
  bool phaseCues = true,
  bool prefersWatchHeart = false,
  required WeightUnit unit,
  SuggestedWeightStep weightStep = SuggestedWeightStep.usual,
  bool timerEnabled = true,
  ProgramPosition? day,
  List<String> aliases = const [],
  String? focusKey,
  bool tracksEffort = true,
}) {
  final activeKey = focusSheetKey(sheets, openKey: focusKey);
  final active = sheets.where((s) => s.key == activeKey).firstOrNull;
  final next = active == null ? null : nextLine(active);
  return WatchWorkout(
    id: workout.id,
    day: day,
    aliases: aliases,
    name: name,
    weekNumber: weekNumber,
    startedAt: workout.startedAt,
    isFinished: workout.completedAt != null,
    pausedSeconds: workout.pausedSeconds,
    pausedAt: workout.completedAt == null ? workout.pausedAt : null,
    unit: WatchUnit(name: unit.name, perKg: unit.fromKg(1000) / 1000),
    exercises: [
      for (final sheet in sheets)
        _exercise(
          sheet,
          sheets: sheets,
          name: exerciseNames[sheet.exerciseId] ?? sheet.exerciseId,
          tips: tips[sheet.key] ?? SlotTips.none,
          grid: grids[sheet.key] ?? WeightGrid(unit, choice: weightStep),
          isBodyweight: bodyweight.contains(sheet.key),
          start: starts[sheet.key],
          entered: entered[sheet.key] ?? const {},
          substitutes: substitutes[sheet.key] ?? const [],
          note: notes[sheet.key],
          ownNote: ownNotes[sheet.key],
          modality: modalities[sheet.key],
          clock: clocks[sheet.key],
          timerEnabled: timerEnabled,
          tracksEffort: tracksEffort,
        ),
    ],
    current: active == null || next == null
        ? null
        : WatchSetRef(
            exerciseKey: active.key,
            type: next.type,
            index: next.index,
          ),
    zones: watchZones(zones),
    zoneAlerts: zoneAlerts,
    phaseHaptics: phaseHaptics,
    phaseCues: phaseCues,
    prefersWatchHeart: prefersWatchHeart,
  );
}

WatchExercise _exercise(
  ExerciseSheet sheet, {
  required List<ExerciseSheet> sheets,
  required String name,
  required SlotTips tips,
  required WeightGrid grid,
  required bool isBodyweight,
  required StartSource? start,
  required Map<SetPlace, SetEntry> entered,
  required List<WatchSubstitute> substitutes,
  required String? note,
  required String? ownNote,
  required CardioModality? modality,
  required SegmentClock? clock,
  required bool timerEnabled,
  required bool tracksEffort,
}) {
  final planned = [for (final line in sheet.lines) ?line.planned];
  final segments = planned.length == sheet.lines.length
      ? segmentsOf(planned)
      : null;
  final sets = [
    for (final (i, line) in sheet.lines.indexed)
      _set(
        sheet,
        line,
        round: segments == null ? null : roundOf(segments, i),
        tip: tipOfLine(tips, line),
        entered: entered[(type: line.type, index: line.index)],
        rest: restAfterSet(
          sheets: sheets,
          sheet: sheet,
          line: line,
          isFirstLog: true,
          timerEnabled: timerEnabled,
        ).rest?.seconds,
        tracksEffort: tracksEffort,
      ),
  ];
  final isWeighed = sheet.inputMode == SetInputMode.numeric;
  return WatchExercise(
    key: sheet.key,
    name: name,
    isSkipped: sheet.isSkipped,
    isCompleted: sheet.isEndedEarly,
    sets: sets,
    crownWeights: isWeighed
        ? wheelWeights(grid, [
            for (final set in sets) ...[
              ?set.suggested.weight,
              ?set.last?.weight,
              ?set.logged?.weight,
              ?set.entered?.weight,
            ],
          ], withZero: isBodyweight)
        : const [],
    start: start,
    supersetGroup: sheet.supersetGroup,
    note: note == null || note.isEmpty ? null : note,
    ownNote: ownNote == null || ownNote.trim().isEmpty ? null : ownNote,
    plan: watchPlanOf(sheet.slot),
    choices: sheet.inputMode == SetInputMode.choice
        ? [
            for (final value
                in sheet.slot?.choices?.values ?? const <ChoiceValue>[])
              WatchChoice(label: value.label, color: value.color),
          ]
        : const [],
    substitutes: substitutes,
    cardio: modality == null
        ? null
        : watchCardioOf(
            modality,
            planned: [for (final line in sheet.lines) ?line.planned],
            poolLength: sheet.lines
                .map((line) => line.reference?.cardio?.poolLength)
                .whereType<int>()
                .firstOrNull,
            clock: clock,
          ),
  );
}

WatchSet _set(
  ExerciseSheet sheet,
  SetLine line, {
  ({int round, int rounds})? round,
  required SetTip? tip,
  required SetEntry? entered,
  required int? rest,
  required bool tracksEffort,
}) {
  final kind = _kindOf(sheet, line);
  final planned = line.planned?.reps;
  final start = setStartOf(
    sheet,
    line,
    tip: tip,
    source: StartSource.suggested,
  );
  final weight = start.weight;
  return WatchSet(
    type: line.type,
    index: line.index,
    kind: kind,
    suggested: WatchSetValues(
      weight: _isNamed(kind) ? null : weight,
      weightText: _isNamed(kind) || weight == null
          ? line.reference?.weightText
          : null,
      reps: start.reps,
      seconds: start.seconds,
      meters: start.meters,
    ),
    // With effort off no RIR reaches the watch, not even one logged or
    // typed before it was turned off, so the watch drops it at once.
    last: _values(line.previous, withRir: tracksEffort),
    logged: _values(line.logged, withRir: tracksEffort),
    entered: line.isLogged
        ? null
        : _enteredOf(entered, kind, withRir: tracksEffort),
    repsMin: tip?.repsMin ?? planned?.min,
    repsMax: tip?.repsMax ?? planned?.max,
    rir: tracksEffort && asksForRir(sheet, line) ? line.planned?.rir : null,
    restSeconds: rest,
    segment: switch (line.planned?.cardio) {
      final target? => WatchSegment.of(target, round: round),
      null => null,
    },
  );
}

/// What the lifter typed for a set, as the watch takes it: a load only
/// where the set has one by name or number, a count, a time; `null` when
/// nothing that makes a set was typed (RIR alone is none).
WatchSetValues? _enteredOf(
  SetEntry? typed,
  WatchSetKind kind, {
  required bool withRir,
}) {
  if (typed == null || typed.isEmpty) return null;
  final named = _isNamed(kind);
  return WatchSetValues(
    weight: named ? null : typed.weight,
    weightText: named ? typed.weightText : null,
    reps: typed.reps,
    seconds: typed.seconds,
    meters: typed.meters,
    rir: withRir ? typed.rir : null,
  );
}

WatchSetKind _kindOf(ExerciseSheet sheet, SetLine line) {
  if (line.type == SetType.hold) return WatchSetKind.time;
  return switch (sheet.inputMode) {
    SetInputMode.numeric => WatchSetKind.weight,
    SetInputMode.text => WatchSetKind.text,
    SetInputMode.choice =>
      (sheet.slot?.choices?.values.isEmpty ?? true)
          ? WatchSetKind.text
          : WatchSetKind.choice,
    SetInputMode.time => WatchSetKind.time,
    SetInputMode.distance => WatchSetKind.distance,
  };
}

bool _isNamed(WatchSetKind kind) =>
    kind == WatchSetKind.text || kind == WatchSetKind.choice;

WatchSetValues? _values(LoggedSet? set, {required bool withRir}) => set == null
    ? null
    : WatchSetValues(
        weight: set.weight,
        weightText: set.weightText,
        reps: set.reps,
        seconds: set.seconds,
        meters: set.meters,
        rir: withRir ? set.rir : null,
        heartRate: set.cardio?.heartRate,
        maxHeartRate: set.cardio?.maxHeartRate,
        zoneSeconds: set.cardio?.zoneSeconds,
        effort: set.cardio?.effort,
      );
