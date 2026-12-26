import '../../model/program.dart';
import '../../model/routine.dart';
import '../../model/slot_change.dart';
import '../../program_resolver.dart';
import 'day_weeks.dart';
import 'program_parts.dart';

Program renameProgram(Program program, String name) =>
    withPlan(program, name: name.trim());

/// The one-line summary and the long description; nothing typed clears
/// the field.
Program describeProgram(
  Program program, {
  required String shortDescription,
  required String description,
}) => withPlan(
  program,
  shortDescription: Changed(_textOrNull(shortDescription)),
  description: Changed(_textOrNull(description)),
);

String? _textOrNull(String text) => text.trim().isEmpty ? null : text.trim();

// Days

/// A new day at the end of the cycle. It is a rest day until it gets an
/// exercise.
Program addDay(Program program, {required String id, required String name}) {
  assert(program.days.every((day) => day.id != id), 'day id taken: $id');
  return withPlan(
    program,
    days: [
      ...program.days,
      Routine(id: id, name: name.trim()),
    ],
  );
}

/// Moves the day at [from] so that it ends up at index [to].
Program moveDay(Program program, int from, int to) {
  final days = [...program.days];
  final day = days.removeAt(from);
  days.insert(to.clamp(0, days.length), day);
  return withPlan(program, days: days);
}

/// Takes a day out with everything the weeks say about it. A weekday the
/// schedule gave to it becomes a rest day.
Program removeDay(Program program, String dayId) {
  final day = program.days.where((day) => day.id == dayId).firstOrNull;
  if (day == null) return program;
  final slotIds = {for (final slot in day.slots) slot.id};
  return withPlan(
    program,
    days: [
      for (final other in program.days)
        if (other.id != dayId) other,
    ],
    weeks: [
      for (final week in program.weeks)
        weekWith(
          week,
          dayNames: _without(week.dayNames, {dayId}),
          order: _without(week.order, {dayId}),
          patches: _without(week.patches, slotIds),
        ),
    ],
    schedule: [
      for (final entry in program.schedule)
        entry.dayId == dayId ? ScheduleEntry(weekday: entry.weekday) : entry,
    ],
  );
}

/// A copy of a day right after it, under [id] and [name], with slots of
/// its own: [newSlotId] names each. The copy reads the same in every week
/// as the day it was made from.
Program duplicateDay(
  Program program,
  String dayId, {
  required String id,
  required String name,
  required String Function() newSlotId,
}) {
  assert(program.days.every((day) => day.id != id), 'day id taken: $id');
  final index = program.days.indexWhere((day) => day.id == dayId);
  if (index < 0) return program;
  final source = program.days[index];
  final ids = {for (final slot in source.slots) slot.id: newSlotId()};
  final copy = Routine(
    id: id,
    name: name.trim(),
    progression: source.progression,
    note: source.note,
    origin: source.origin,
    slots: [
      for (final slot in source.slots)
        slotOf(ids[slot.id]!, {...fieldsOf(slot), 'weeks': ?slot.onlyWeeks}),
    ],
  );
  return withPlan(
    program,
    days: [...program.days]..insert(index + 1, copy),
    weeks: [
      for (final week in program.weeks)
        weekWith(
          week,
          order: {
            ...week.order,
            if (week.order[dayId] case final order?)
              id: [for (final slotId in order) ids[slotId] ?? slotId],
          },
          patches: {
            ...week.patches,
            for (final MapEntry(key: old, value: fresh) in ids.entries)
              fresh: ?week.patches[old],
          },
        ),
    ],
  );
}

// Weeks

/// Gives a program without weeks [count] of them, all alike for now.
Program addWeekLayer(Program program, int count) => program.weeks.isNotEmpty
    ? program
    : withPlan(
        program,
        weeks: [for (var i = 0; i < count; i++) const ProgramWeek()],
      );

/// A plain week at the end: the base days, nothing changed.
Program addWeek(Program program) =>
    withPlan(program, weeks: [...program.weeks, const ProgramWeek()]);

/// A copy of [week] (1-based) right after it. The weeks behind it move one
/// up, and so do the weeks their slots are listed for.
Program duplicateWeek(Program program, int week) {
  if (week < 1 || week > program.weeks.length) return program;
  return _withSlotWeeks(
    withPlan(
      program,
      weeks: [...program.weeks]..insert(week, program.weeks[week - 1]),
    ),
    (weeks) => {
      for (final number in weeks) number <= week ? number : number + 1,
      if (weeks.contains(week)) week + 1,
    },
  );
}

/// Takes [week] (1-based) out; the weeks behind it move one down. A slot
/// that was only in that week goes with it.
Program removeWeek(Program program, int week) {
  if (week < 1 || week > program.weeks.length) return program;
  return _withSlotWeeks(
    withPlan(program, weeks: [...program.weeks]..removeAt(week - 1)),
    (weeks) => {
      for (final number in weeks)
        if (number != week) number < week ? number : number - 1,
    },
  );
}

/// Turns a program of one week into a plain set of days: what that week
/// changed is written into the days and the week layer goes.
Program flattenWeeks(Program program) {
  if (program.weeks.length != 1) return program;
  return withPlan(
    program,
    weeks: const [],
    days: [
      for (final day in program.days)
        DayState.of(resolveProgramDay(program, 1, day.id))
            .toRoutine(day.id)
            .copyWith(progression: day.progression, origin: day.origin)
            .withNote(day.note),
    ],
  );
}

/// The block name and the note of the weeks in [weeks]; nothing typed
/// clears a field. A block is renamed by naming all its weeks here.
Program describeWeeks(
  Program program,
  Set<int> weeks, {
  required String label,
  String? note,
}) => withPlan(
  program,
  weeks: [
    for (final (index, week) in program.weeks.indexed)
      weeks.contains(index + 1)
          ? weekWith(
              week,
              label: Changed(_textOrNull(label)),
              note: note == null ? null : Changed(_textOrNull(note)),
            )
          : week,
  ],
);

/// The program with week [week] (1-based) set to [kind]. The choice is
/// kept even when the label says otherwise, so a week named a deload can
/// be made normal again.
Program withWeekKind(Program program, int week, WeekKind kind) => withPlan(
  program,
  weeks: [
    for (final (index, each) in program.weeks.indexed)
      index + 1 == week ? weekWith(each, kind: Changed(kind)) : each,
  ],
);

/// The weeks that carry the same block name as [week], itself included.
Set<int> weeksOfBlock(Program program, int week) {
  final label = program.weeks[week - 1].label;
  return {
    for (final (index, other) in program.weeks.indexed)
      if (label != null && other.label == label || index + 1 == week) index + 1,
  };
}

/// Rewrites the weeks every slot is listed for; a slot left in no week is
/// taken out, one that is in all of them is listed for none.
Program _withSlotWeeks(Program program, Set<int> Function(List<int>) remap) {
  final count = program.weeks.length;
  final gone = <String>{};
  final days = [
    for (final day in program.days)
      day.copyWith(
        slots: [
          for (final slot in day.slots)
            if (slot.onlyWeeks == null)
              slot
            else if (remap(slot.onlyWeeks!) case final weeks
                when weeks.isNotEmpty)
              slotOf(slot.id, {
                ...fieldsOf(slot),
                if (weeks.length < count) 'weeks': weeks.toList()..sort(),
              })
            else
              _gone(gone, slot.id),
        ].nonNulls.toList(),
      ),
  ];
  return withPlan(
    program,
    days: days,
    weeks: [
      for (final week in program.weeks)
        weekWith(
          week,
          patches: _without(week.patches, gone),
          order: {
            for (final MapEntry(:key, :value) in week.order.entries)
              key: [
                for (final id in value)
                  if (!gone.contains(id)) id,
              ],
          },
        ),
    ],
  );
}

Null _gone(Set<String> gone, String id) {
  gone.add(id);
  return null;
}

Map<String, T> _without<T>(Map<String, T> map, Set<String> keys) => {
  for (final MapEntry(:key, :value) in map.entries)
    if (!keys.contains(key)) key: value,
};

// Schedule

/// A schedule over whole weeks with the training days spread evenly.
Program withDefaultSchedule(Program program) {
  final training = [
    for (final day in program.days)
      if (!day.isRest) day.id,
  ];
  final length = training.length <= 7 ? 7 : ((training.length + 6) ~/ 7) * 7;
  final at = {
    for (final (index, id) in training.indexed)
      index * length ~/ training.length: id,
  };
  return withPlan(
    program,
    schedule: [
      for (var i = 0; i < length; i++)
        ScheduleEntry(weekday: i % 7 + 1, dayId: at[i]),
    ],
  );
}

Program withoutSchedule(Program program) =>
    withPlan(program, schedule: const []);

/// Puts a day, or a rest with `null`, on the schedule's entry at [index].
Program scheduleDay(Program program, int index, String? dayId) => withPlan(
  program,
  schedule: [
    for (final (i, entry) in program.schedule.indexed)
      i == index ? ScheduleEntry(weekday: entry.weekday, dayId: dayId) : entry,
  ],
);

// The lifter's swaps

/// The swaps that still have their slot in [program].
List<SlotChange> swapsStillInPlan(Program program, List<SlotChange> changes) {
  final slotIds = {
    for (final day in program.days)
      for (final slot in day.slots) slot.id,
  };
  return [
    for (final change in changes)
      if (slotIds.contains(change.slotId)) change,
  ];
}

/// Moves the swaps of [cycle] that start in week [fromWeek] or later by
/// [by] weeks, after a week was put in or taken out before them.
List<SlotChange> shiftSwaps(
  List<SlotChange> changes, {
  required int cycle,
  required int fromWeek,
  required int by,
}) => [
  for (final change in changes)
    change.cycle == cycle && change.weekNumber >= fromWeek
        ? SlotChange(
            slotId: change.slotId,
            cycle: change.cycle,
            weekNumber: change.weekNumber + by < 1 ? 1 : change.weekNumber + by,
            dayId: change.dayId,
            patch: change.patch,
            changedAt: change.changedAt,
          )
        : change,
];
