import '../workout_sheet.dart';
import 'sheet_progress.dart';

/// The exercise the lifter works on now: the one the phone's workout
/// screen has open and the watch shows (docs/watch/protocol.md, `current`).
/// Both read it from here, so they cannot disagree.
///
/// In order:
/// 1. the open card [openKey], while it has sets left to do;
/// 2. the exercise in focus before ([lastFocusKey]), while it has sets
///    left: a card closed, or one opened only to look at a finished
///    exercise, does not move the watch;
/// 3. the exercise with sets left that was logged in last: where the
///    lifter was when nothing else is known (the app started again);
/// 4. the first exercise of the plan with sets left ([activeSheetKey]).
///
/// `null` once nothing is left.
String? focusSheetKey(
  List<ExerciseSheet> sheets, {
  String? openKey,
  String? lastFocusKey,
}) {
  for (final key in [openKey, lastFocusKey]) {
    final sheet = _sheet(sheets, key);
    if (sheet != null && hasSetsLeft(sheet)) return sheet.key;
  }
  return lastLoggedOpenKey(sheets) ?? activeSheetKey(sheets);
}

/// Whether [sheet] still waits for a set: neither complete, skipped nor
/// completed early. An exercise added outside the plan counts too.
bool hasSetsLeft(ExerciseSheet sheet) =>
    sheet.totalCount > 0 && !sheet.isSettled;

/// The exercise with sets left in which a set was logged last; `null`
/// when none was.
String? lastLoggedOpenKey(List<ExerciseSheet> sheets) {
  String? key;
  DateTime? latest;
  for (final sheet in sheets) {
    if (!hasSetsLeft(sheet)) continue;
    for (final line in sheet.lines) {
      final at = line.logged?.loggedAt;
      if (at != null && (latest == null || at.isAfter(latest))) {
        latest = at;
        key = sheet.key;
      }
    }
  }
  return key;
}

ExerciseSheet? _sheet(List<ExerciseSheet> sheets, String? key) =>
    key == null ? null : sheets.where((sheet) => sheet.key == key).firstOrNull;
