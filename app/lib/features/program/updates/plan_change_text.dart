import '../../../domain/plan/update/program_changes.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../common/effort_text.dart';
import '../plan_text.dart';

/// A change of a plan in words: `Weeks 8–11 · RIR 0, 0 → 1, 0`. A program
/// of [weekCount] weeks names them; one week repeated does not.
String planChangeText(
  AppLocalizations l10n,
  PlanChange change, {
  required int weekCount,
  required EffortScale scale,
}) => [
  if (weekCount > 1)
    change.weeks.length == weekCount
        ? l10n.puEveryWeek
        : l10n.puWeeks(change.weeks.length, weekRanges(change.weeks)),
  _what(l10n, change, scale),
].join(' · ');

String _what(AppLocalizations l10n, PlanChange change, EffortScale scale) {
  String fromTo(String what, String Function(List<Object?> values) say) =>
      l10n.puFromTo(what, say(change.from), say(change.to));
  // A value said once for all sets would hide that there are more of them.
  final hasMoreSets =
      change.from.isNotEmpty &&
      change.to.isNotEmpty &&
      change.from.length != change.to.length;
  String ofSets(List<Object?> values) =>
      _values(values, isShortened: !hasMoreSets);
  return switch (change.field) {
    PlanChangeField.added => l10n.puAdded,
    PlanChangeField.removed => l10n.puRemoved,
    PlanChangeField.exercise => l10n.puReplacedBy('${change.to.firstOrNull}'),
    PlanChangeField.reps => fromTo(l10n.puReps, ofSets),
    PlanChangeField.effort => fromTo(
      effortName(l10n, scale),
      (values) => _values([
        for (final value in values)
          value is num ? effortNumber(l10n, scale, value) : null,
      ], isShortened: false),
    ),
    PlanChangeField.percent => fromTo(l10n.puPercent, ofSets),
    PlanChangeField.warmups when change.from.single != change.to.single =>
      fromTo(l10n.puWarmups, _values),
    PlanChangeField.warmups => l10n.puWarmupsChanged,
    PlanChangeField.rest
        when change.from.isNotEmpty &&
            change.to.isNotEmpty &&
            change.from.single != change.to.single =>
      fromTo(l10n.puRest, _values),
    PlanChangeField.rest => l10n.puRestChanged,
    PlanChangeField.technique => l10n.puTechniqueChanged,
    PlanChangeField.substitutions => l10n.puSubstitutesChanged,
    PlanChangeField.note => l10n.puNotes(1),
    PlanChangeField.other => l10n.puOtherChanged,
  };
}

/// One value per set, `–` for a set without a target. The same for every
/// set is said once when it [isShortened].
String _values(List<Object?> values, {bool isShortened = true}) {
  final words = [for (final value in values) '${value ?? '–'}'];
  if (words.isEmpty) return '–';
  return isShortened && words.toSet().length == 1
      ? words.first
      : words.join(', ');
}
