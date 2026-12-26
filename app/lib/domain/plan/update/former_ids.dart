import '../../builtin/former_exercises.dart';
import '../../model/exercise.dart';
import '../../model/program.dart';
import '../../model/slot_change.dart';
import '../../program_resolver.dart';
import '../edit/day_weeks.dart';
import '../edit/program_parts.dart';
import 'pinned_defaults.dart';

/// Ids of today by the ids they had: an exercise that an earlier version
/// had twice, under two spellings, is one now.
typedef FormerIds = Map<String, String>;

/// The slots of [program] that are named after a former id of their
/// exercise, by their id today. The two halves of one exercise are one
/// slot now, so a slot that trains next to the other one in some week
/// keeps its id.
FormerIds formerSlotsOf(Program program, FormerIds exercises) {
  final slots = <String, String>{};
  for (final day in program.days) {
    final ids = {for (final slot in day.slots) slot.id};
    for (final MapEntry(key: former, value: now) in exercises.entries) {
      final old = '${day.id}.$former', today = '${day.id}.$now';
      if (!ids.contains(old)) continue;
      final areApart = dayStates(
        program,
        day.id,
      ).values.every((state) => !state.has(old) || !state.has(today));
      if (areApart) slots[old] = today;
    }
  }
  return slots;
}

/// [program] as it would be written today: its exercises under the ids of
/// [exercises], the slots [formerSlotsOf] finds joined. What it plans in
/// any week stays the same.
Program withIdsOfToday(Program program, FormerIds exercises) {
  if (exercises.isEmpty) return program;
  final slots = formerSlotsOf(program, exercises);
  var result = program;
  for (final day in program.days) {
    final states = dayStates(program, day.id);
    var isRenamed = false;
    for (final state in states.values) {
      for (final id in [...state.order]) {
        final before = state.slots.remove(id)!;
        final fields = _fieldsOfToday(before, exercises);
        state.slots[slots[id] ?? id] = fields;
        isRenamed |= slots.containsKey(id) || !identical(fields, before);
      }
      state.order = [for (final id in state.order) slots[id] ?? id];
    }
    if (isRenamed) result = rewriteDay(result, day.id, states);
  }
  return result;
}

/// [program], still under its former ids, saying itself what it leaves to
/// an exercise that is another one's from now on. The exercise of today may
/// carry another note or other substitutions, and the plan was not updated.
/// [known] are the exercises the app has, under either id.
Program withFormerDefaults(
  Program program,
  FormerIds exercises, {
  required Map<String, Exercise> known,
}) {
  final before = <Exercise>[], after = <String, Exercise>{};
  Exercise today(Exercise exercise) => exercise.copyWith(
    substitutionIds: substitutionsOfToday(
      exercise.substitutionIds,
      exercises,
      of: exercise.id,
    ),
  );
  for (final MapEntry(key: former, value: now) in exercises.entries) {
    if ((known[former], known[now]) case (final old?, final fresh?)) {
      before.add(today(old));
      after[former] = today(fresh);
    }
  }
  if (before.isEmpty) return program;
  return withPinnedDefaults(
    program.withExercises(before),
    after,
  ).withExercises(program.exercises);
}

/// [known] with every exercise of today the app has under a former id only.
Map<String, Exercise> knownToday(
  Map<String, Exercise> known,
  FormerIds exercises,
) => {
  for (final MapEntry(key: former, value: now) in exercises.entries)
    if (known[former] case final exercise?)
      now: Exercise.fromJson({...exercise.toJson(), 'id': now}),
  ...known,
};

/// [change] for the slot and the exercises of today.
SlotChange changeOfToday(
  SlotChange change, {
  required FormerIds slots,
  required FormerIds exercises,
}) => SlotChange(
  slotId: slots[change.slotId] ?? change.slotId,
  cycle: change.cycle,
  weekNumber: change.weekNumber,
  dayId: change.dayId,
  patch: switch (change.patch) {
    final patch? => _fieldsOfToday(patch, exercises),
    null => null,
  },
  changedAt: change.changedAt,
);

/// [fields] themselves where no former id is among them.
SlotFields _fieldsOfToday(SlotFields fields, FormerIds exercises) {
  final subs = fields['subs'];
  final isFormer =
      exercises.containsKey(fields['exercise']) ||
      exercises.containsKey(fields['percentOf']) ||
      (subs is List && subs.any(exercises.containsKey));
  if (!isFormer) return fields;
  return {
    for (final MapEntry(:key, :value) in fields.entries)
      key: switch (key) {
        'exercise' || 'percentOf' => exercises[value] ?? value,
        'subs' when value is List => substitutionsOfToday(
          value,
          exercises,
          of: fields['exercise'] as String?,
        ),
        _ => value,
      },
  };
}

/// A stored document, decoded, with the ids of today wherever it names one
/// of [exercises], as a value or as a key.
Object? documentOfToday(Object? json, FormerIds exercises) => switch (json) {
  final String text => exercises[text] ?? text,
  final List<Object?> list => [
    for (final each in list) documentOfToday(each, exercises),
  ],
  final Map<String, Object?> map => {
    for (final MapEntry(:key, :value) in map.entries)
      exercises[key] ?? key: key == 'subs' && value is List
          ? substitutionsOfToday(
              value,
              exercises,
              of: map['exercise'] as String?,
            )
          : documentOfToday(value, exercises),
  },
  _ => json,
};

/// How the day [dayId] reads in every week.
Map<int, DayState> dayStates(Program program, String dayId) => {
  for (var week = 1; week <= weekCountOf(program); week++)
    week: DayState.of(resolveProgramDay(program, week, dayId)),
};
