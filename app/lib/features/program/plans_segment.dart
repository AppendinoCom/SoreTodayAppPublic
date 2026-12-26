/// The parts the Workouts tab used to switch between. Each now has a place
/// of its own: the program page, the routines, the templates, and the
/// history under Progress (see `workoutsPartTarget`).
enum PlansSegment {
  program,
  routines,
  templates,
  history;

  /// The part named [name] in a link (`?part=history`), if any.
  static PlansSegment? named(String? name) =>
      values.where((segment) => segment.name == name).firstOrNull;
}
