/// What the lifter can delete for good on every device and on the server,
/// named as the server names it (`ERASED_PARTS` in
/// `api/src/db/row-writer.ts`).
enum ErasedPart {
  /// Every workout with its sets, and the progress baselines.
  history,

  /// Wellness days, check-ins and the answers to the Readiness offer.
  wellness,

  /// Both, and all the rest but the settings: the body, notes, exercises,
  /// gyms, routines, programs and the plan.
  everything;

  static ErasedPart? ofName(Object? name) => values.asNameMap()[name];
}
