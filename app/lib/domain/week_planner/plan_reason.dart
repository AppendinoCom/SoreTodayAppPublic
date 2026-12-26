/// Why the planner put an item where it is. Stored and sent by its name;
/// the app words it, the API passes the name on.
enum PlanReason {
  /// The program trains this weekday.
  programSchedule,

  /// The next day of the program, spaced from the last one.
  programNext,

  /// The lifter's own week plan has this routine on this weekday.
  routinePlan,

  /// The next day of the lifter's split, away from the same muscles.
  splitRotation,

  /// An intro or deload week of the program: lighter.
  easyWeek,

  /// Easy zone 2 that builds the base the goal needs.
  zone2Base,

  /// Short and easy: helps recovery without taking from the lifting.
  zone2Support,

  /// The week's hard cardio, away from leg days.
  hardSession,

  /// The week's long easy session, on a day without lifting. Plans from
  /// before the weekly cardio target still carry it.
  longSession,

  /// A short easy block right after the lifting of the day.
  afterLifting,

  /// A rest day after a hard day.
  restAfterHard,

  /// A rest day before a hard day.
  restBeforeHard,

  /// A plain rest day.
  restDay,

  /// Added by the lifter.
  added,

  /// An activity the lifter planned themselves.
  yourPlan;

  static PlanReason? ofName(String? name) =>
      values.where((reason) => reason.name == name).firstOrNull;
}
