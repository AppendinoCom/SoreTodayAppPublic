import '../../../domain/builtin/program_categories.dart';
import '../../../domain/catalogue/plan_filter.dart';
import '../../../domain/catalogue/plan_offer.dart';
import '../../../domain/profile/training_profile.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../common/sentence_case.dart';
import '../../generate/smart_labels.dart' show levelLabel;
import '../plan_text.dart';
import '../routines/routine_card.dart';

/// What a ready-made plan is chosen by, in one line:
/// `10 weeks · 5 days a week · Intermediate to advanced · For women`. A
/// plan that is for everyone does not say so.
String offerFacts(AppLocalizations l10n, PlanOffer offer) => [
  if (offer.weekCount > 0)
    planLengthText(l10n, offer.weekCount, cycleDays: offer.cycleDays),
  if (offer.daysPerWeek case final days?) daysPerWeekText(l10n, days),
  if (offer case RoutineTemplateOffer(:final template, :final languageCode))
    describeRoutine(l10n, template.preview(languageCode)),
  if (offer.levels.isNotEmpty) levelsText(l10n, offer.levels),
  ?_madeFor(l10n, offer.audience),
].join(' · ');

/// `Intermediate`, `Intermediate to advanced` or `All levels`. The levels
/// of a plan are next to each other.
String levelsText(AppLocalizations l10n, List<ExperienceLevel> levels) {
  if (levels.length == ExperienceLevel.values.length) return l10n.ppAllLevels;
  final sorted = [...levels]..sort((a, b) => a.index.compareTo(b.index));
  final from = levelLabel(l10n, sorted.first);
  if (levels.length == 1) return from;
  return l10n.ppLevelRange(
    from,
    l10n.inSentence(levelLabel(l10n, sorted.last)),
  );
}

String typeText(AppLocalizations l10n, ProgramType type) => switch (type) {
  ProgramType.program => l10n.ppTypePrograms,
  ProgramType.specialization => l10n.ppTypeOneMuscle,
  ProgramType.routines => l10n.ppTypeRoutines,
};

String? _madeFor(AppLocalizations l10n, ProgramAudience? audience) =>
    switch (audience) {
      ProgramAudience.women => l10n.ppMadeForWomen,
      ProgramAudience.men => l10n.ppMadeForMen,
      ProgramAudience.all || null => null,
    };

/// What [filter] asks about [criterion]: `Beginner or intermediate`,
/// `3 or 4 days a week`.
String criterionText(
  AppLocalizations l10n,
  PlanFilter filter,
  PlanCriterion criterion,
) => switch (criterion) {
  PlanCriterion.query => filter.query.trim(),
  PlanCriterion.type => _or(l10n, [
    for (final type in ProgramType.values)
      if (filter.types.contains(type)) typeText(l10n, type),
  ]),
  PlanCriterion.days => _daysText(l10n, filter.days),
  PlanCriterion.level => _or(l10n, [
    for (final level in ExperienceLevel.values)
      if (filter.levels.contains(level)) levelLabel(l10n, level),
  ]),
  PlanCriterion.audience => _madeFor(l10n, filter.audience) ?? '',
};

String _daysText(AppLocalizations l10n, Set<int> days) => days.length == 1
    ? l10n.bpDaysPerWeek(days.single)
    : l10n.ppDaysOf(_or(l10n, [for (final count in days.sorted()) '$count']));

/// `Programs`, `Programs or routines`, `2, 3 or 4`.
String _or(AppLocalizations l10n, List<String> parts) {
  final words = [
    for (final (index, part) in parts.indexed)
      index == 0 ? part : l10n.inSentence(part),
  ];
  return words.length < 2
      ? words.join()
      : l10n.ppOr(words.take(words.length - 1).join(', '), words.last);
}

extension on Set<int> {
  List<int> sorted() => toList()..sort();
}
