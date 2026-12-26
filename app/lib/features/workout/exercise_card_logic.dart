import '../../domain/model/planned_set.dart';
import '../../domain/model/slot.dart';
import '../../domain/model/workout.dart';
import '../../domain/settings/weight_unit.dart';
import '../../domain/workout_sheet.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/cardio_text.dart';
import '../common/effort_text.dart';
import '../common/unit_text.dart';
import 'workout_text.dart';

/// Warm-ups, working sets and set extensions, each as a group of rows.
List<List<SetLine>> setSections(List<SetLine> lines) {
  int group(SetLine line) => line.isWarmup
      ? 0
      : line.isExtension
      ? 2
      : 1;
  final sections = <List<SetLine>>[];
  for (final line in lines) {
    if (sections.isNotEmpty && group(sections.last.last) == group(line)) {
      sections.last.add(line);
    } else {
      sections.add([line]);
    }
  }
  return sections;
}

/// The set the lifter is at: the first one of [sheet] not logged yet.
/// `null` when every set is logged, the exercise is skipped or completed
/// early, or nothing can be logged ([isReadOnly]).
SetLine? currentLineOf(ExerciseSheet sheet, {bool isReadOnly = false}) {
  if (isReadOnly || sheet.isClosed) return null;
  for (final line in sheet.lines) {
    if (!line.isLogged) return line;
  }
  return null;
}

/// A logged set in one line, for its collapsed row: `80 kg × 8 · RIR 2`,
/// `BW × 12` and `BW +10 kg × 8` for a bodyweight exercise ([isBodyweight]),
/// `red band × 12`, `45 s`, `25:30 · 5.2 km`. Effort only where the set
/// was logged with one, never on a warm-up, and not where effort is not
/// tracked ([showEffort]).
String loggedSetText(
  AppLocalizations l10n,
  LoggedSet set,
  SetInputMode mode,
  WeightUnit unit, {
  EffortScale scale = EffortScale.rir,
  DistanceUnit distance = DistanceUnit.km,
  bool isBodyweight = false,
  bool showEffort = true,
}) {
  final weight = set.weight;
  final String done;
  if (mode == SetInputMode.numeric && set.weightText == null) {
    final load = isBodyweight && set.reps != null
        ? bodyweightLoadLabel(l10n, weight, unit, withUnit: true)
        : weight == null
        ? null
        : '${formatWeight(weight, unit, l10n.localeName)} ${unit.shownIn(l10n.localeName)}';
    final held = set.seconds;
    done = [
      [?load, ?set.reps?.toString()].join(' × '),
      if (held != null) l10n.secondsShort(held),
    ].where((part) => part.isNotEmpty).join(' · ');
  } else {
    done = doneLabel(l10n, set, mode, unit, distance: distance);
  }
  final rir = set.rir;
  return [
    done,
    if (showEffort && rir != null && set.type != SetType.warmup)
      effortLabel(l10n, scale, rir),
  ].where((part) => part.isNotEmpty).join(' · ');
}
