/// The first things a new lifter does, in the order Today suggests them.
enum GettingStartedTask { setUpGym, pickPlan, importHistory, firstWorkout }

/// What the lifter has done so far, as far as the list cares.
class GettingStartedFacts {
  const GettingStartedFacts({
    this.hasGym = false,
    this.hasPlan = false,
    this.historySettled = false,
    this.hasFinishedWorkout = false,
  });

  final bool hasGym;

  /// A program, or at least one routine of their own.
  final bool hasPlan;

  /// They imported their history or said they start fresh.
  final bool historySettled;
  final bool hasFinishedWorkout;
}

/// One row of the "Get started" list.
class GettingStartedItem {
  const GettingStartedItem(this.task, {required this.isDone});

  final GettingStartedTask task;
  final bool isDone;
}

/// The "Get started" list on Today: every task with whether it is done.
class GettingStarted {
  const GettingStarted(this.items);

  factory GettingStarted.of(GettingStartedFacts facts) => GettingStarted([
    for (final task in GettingStartedTask.values)
      GettingStartedItem(task, isDone: _isDone(task, facts)),
  ]);

  final List<GettingStartedItem> items;

  int get doneCount => items.where((item) => item.isDone).length;
  bool get isAllDone => doneCount == items.length;

  /// The first task not done yet, the one to suggest; `null` when all are.
  GettingStartedTask? get nextTask {
    for (final item in items) {
      if (!item.isDone) return item.task;
    }
    return null;
  }

  /// The list shows until everything is done or the lifter closes it.
  bool isVisible({required bool isDismissed}) => !isDismissed && !isAllDone;

  static bool _isDone(GettingStartedTask task, GettingStartedFacts facts) =>
      switch (task) {
        GettingStartedTask.setUpGym => facts.hasGym,
        GettingStartedTask.pickPlan => facts.hasPlan,
        GettingStartedTask.importHistory => facts.historySettled,
        GettingStartedTask.firstWorkout => facts.hasFinishedWorkout,
      };
}
