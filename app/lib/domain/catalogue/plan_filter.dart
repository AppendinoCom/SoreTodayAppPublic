import '../builtin/program_categories.dart';
import '../profile/training_profile.dart';
import 'name_match.dart';
import 'plan_offer.dart';

/// One thing a [PlanFilter] can ask for.
enum PlanCriterion { query, type, days, level, audience }

/// What the lifter is looking for among the ready-made plans. Each part
/// that is set has to fit; within one part any of the values will do.
class PlanFilter {
  const PlanFilter({
    this.query = '',
    this.types = const {},
    this.days = const {},
    this.levels = const {},
    this.audience,
  });

  /// Words of the name.
  final String query;
  final Set<ProgramType> types;

  /// Training days a week.
  final Set<int> days;
  final Set<ExperienceLevel> levels;

  /// Whom it is for. A plan for everyone fits any choice; `null` asks for
  /// nothing, so a plan for women shows to everybody until this is set.
  final ProgramAudience? audience;

  /// What of it is set.
  List<PlanCriterion> get active => [
    if (query.trim().isNotEmpty) PlanCriterion.query,
    if (types.isNotEmpty) PlanCriterion.type,
    if (days.isNotEmpty) PlanCriterion.days,
    if (levels.isNotEmpty) PlanCriterion.level,
    if (_isAudienceSet) PlanCriterion.audience,
  ];

  bool get _isAudienceSet =>
      audience != null && audience != ProgramAudience.all;

  bool matches(PlanOffer offer) =>
      (query.trim().isEmpty || nameMatches(offer.name, query)) &&
      (types.isEmpty || types.contains(offer.type)) &&
      (days.isEmpty || days.any((count) => _trains(offer, count))) &&
      (levels.isEmpty ||
          offer.levels.isEmpty ||
          offer.levels.any(levels.contains)) &&
      (!_isAudienceSet ||
          offer.audience == ProgramAudience.all ||
          offer.audience == audience);

  /// 3 to 6 days a week is a plan for 3, 4, 5 and 6 days.
  static bool _trains(PlanOffer offer, int count) =>
      switch (offer.daysPerWeek) {
        final days? => days.fewest <= count && count <= days.most,
        null => false,
      };

  /// What fits, in the order of [offers]. Asked for women or for men, the
  /// plans made for them come first of each type.
  List<PlanOffer> of(Iterable<PlanOffer> offers) {
    final found = offers.where(matches).toList();
    if (!_isAudienceSet) return found;
    return [
      for (final type in {for (final offer in found) offer.type})
        for (final isMadeForThem in const [true, false])
          for (final offer in found)
            if (offer.type == type &&
                (offer.audience == audience) == isMadeForThem)
              offer,
    ];
  }

  /// The same without what it asks about [criterion].
  PlanFilter without(PlanCriterion criterion) => switch (criterion) {
    PlanCriterion.query => copyWith(query: ''),
    PlanCriterion.type => copyWith(types: const {}),
    PlanCriterion.days => copyWith(days: const {}),
    PlanCriterion.level => copyWith(levels: const {}),
    PlanCriterion.audience => copyWith(audience: () => null),
  };

  PlanFilter copyWith({
    String? query,
    Set<ProgramType>? types,
    Set<int>? days,
    Set<ExperienceLevel>? levels,
    ProgramAudience? Function()? audience,
  }) => PlanFilter(
    query: query ?? this.query,
    types: types ?? this.types,
    days: days ?? this.days,
    levels: levels ?? this.levels,
    audience: audience == null ? this.audience : audience(),
  );
}

/// How many plans show once [criterion] is let go.
typedef PlanLoosening = ({PlanCriterion criterion, int count});

/// What to let go of when [filter] finds nothing among [offers]: every part
/// of it whose loss alone finds something, the one that finds the most
/// first. Empty when it takes more than one.
List<PlanLoosening> looseningsOf(
  PlanFilter filter,
  Iterable<PlanOffer> offers,
) {
  final loosenings = [
    for (final criterion in filter.active)
      (
        criterion: criterion,
        count: filter.without(criterion).of(offers).length,
      ),
  ].where((loosening) => loosening.count > 0).toList();
  return loosenings..sort((a, b) {
    final byCount = b.count.compareTo(a.count);
    return byCount != 0
        ? byCount
        : a.criterion.index.compareTo(b.criterion.index);
  });
}
