/// What the lifter chose to take of an update, exercise by exercise.
///
/// Left as it is, an update brings everything the new version changes and
/// takes nothing of the lifter's away.
class UpdateSelection {
  const UpdateSelection({this.left = const {}, this.removed = const {}});

  /// The slots that stay as the lifter has them: nothing the new version
  /// changes about them comes, one it adds stays out and one it takes out
  /// stays.
  final Set<String> left;

  /// The slots of the lifter's own (see `ProgramUpdate.own`) that go.
  /// One that is not named here stays.
  final Set<String> removed;
}
