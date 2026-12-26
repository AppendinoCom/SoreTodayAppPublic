import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/program.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/model/slot_change.dart';
import 'package:soretoday/domain/run/program_run.dart';

/// A warm-up and [count] working sets of [reps] at [rir].
Slot planSlot(
  String id, {
  String? exercise,
  int count = 2,
  String reps = '8-10',
  num? rir = 1,
  List<int>? weeks,
  String? note,
  String? superset,
}) => Slot(
  id: id,
  exerciseId: exercise ?? id,
  sets: [
    PlannedSet.fromJson(const {'type': 'warmup', 'reps': '10', 'rest': 30}),
    for (var i = 0; i < count; i++)
      PlannedSet.fromJson({'reps': reps, 'rir': ?rir, 'rest': 120}),
  ],
  note: note,
  supersetGroup: superset,
  onlyWeeks: weeks,
);

/// What a slot asks for, as its file form without the weeks it is in.
Map<String, Object?> slotView(Slot slot) => slot.toJson()..remove('weeks');

/// A day as plain data, for comparing two of them.
Map<String, Object?> dayView(Routine day) => {
  'name': day.name,
  'slots': [for (final slot in day.slots) slotView(slot)],
};

List<String> slotIds(Routine day) => [for (final slot in day.slots) slot.id];

/// Every week of [dayId] as the run of [cycle] shows it.
List<Map<String, Object?>> weekViews(
  Program program,
  String dayId, {
  List<SlotChange> changes = const [],
  int cycle = 1,
}) {
  final run = ProgramRun(program: program, cycle: cycle, changes: changes);
  return [
    for (var week = 1; week <= run.weekCount; week++)
      dayView(run.day(week, dayId)),
  ];
}
