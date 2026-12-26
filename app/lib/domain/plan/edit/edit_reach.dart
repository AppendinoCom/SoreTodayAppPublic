/// How far an edit of one day reaches over the weeks of its program.
///
/// The rule the editor follows, here in one place:
///
/// * An edit made in the editor changes the **program document**, for the
///   weeks the lifter picks: [thisWeek] and [fromThisWeek] are written as
///   `ProgramWeek` patches (order, day name, slot fields) and as the weeks a
///   slot exists in; [everyWeek] is written into the base day.
/// * A **cycle is one pass through that document**. A new cycle therefore
///   replays every week the way the editor left it: an edit of "only week 5"
///   or "week 5 on" comes back in the same weeks of the next cycle, and the
///   weeks before it come back as they were.
/// * A swap made during a workout is a `SlotChange` of the run and stays
///   one: it holds from its day on, through later cycles, until undone. When
///   the editor changes a field such a swap also sets, the swap's value of
///   that field is first written into the document week by week, as the
///   current cycle shows it, and the swap lets go of the field. Nothing
///   changes in the weeks outside the reach, and the next cycle replays
///   what the weeks show now.
/// * Slot ids never change: a slot that is moved, re-planned or given
///   another exercise keeps its id, so logged sets and notes still point at
///   it. A slot taken out leaves its log behind; a workout lists what was
///   trained outside today's plan from the log itself.
enum EditReach {
  /// The week being edited and no other.
  thisWeek,

  /// The week being edited and every week after it.
  fromThisWeek,

  /// Every week of the program, the ones already trained included.
  everyWeek,
}

/// The weeks (1-based) an edit made in [week] reaches.
Set<int> weeksInReach(
  EditReach reach, {
  required int week,
  required int weekCount,
}) => switch (reach) {
  EditReach.thisWeek => {week},
  EditReach.fromThisWeek => {for (var w = week; w <= weekCount; w++) w},
  EditReach.everyWeek => {for (var w = 1; w <= weekCount; w++) w},
};

/// The reaches worth asking about for an edit made in [week]: none for a
/// program of one week, and "from this week on" only where it differs from
/// the other two.
List<EditReach> reachChoices({required int week, required int weekCount}) => [
  if (weekCount > 1) ...[
    EditReach.thisWeek,
    if (week > 1 && week < weekCount) EditReach.fromThisWeek,
    EditReach.everyWeek,
  ],
];

/// The reach offered first. While the lifter is following the program the
/// weeks behind them are left alone; a program that is not being followed
/// is edited as a whole.
EditReach defaultReach({
  required int week,
  required int weekCount,
  required bool isRunning,
}) {
  if (!isRunning || week <= 1) return EditReach.everyWeek;
  return week < weekCount ? EditReach.fromThisWeek : EditReach.thisWeek;
}
