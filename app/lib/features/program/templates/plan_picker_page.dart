import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../data/built_in_programs.dart';
import '../../../data/plan_offer_providers.dart';
import '../../../data/template_providers.dart';
import '../../../domain/builtin/program_categories.dart';
import '../../../domain/catalogue/plan_filter.dart';
import '../../../domain/catalogue/plan_offer.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../coaching/coaching.dart';
import '../../common/choices/choice_group.dart';
import '../../common/choices/filter_button.dart';
import '../../common/choices/value_row.dart';
import '../../common/glass/glass.dart';
import '../../common/stats/stats_widgets.dart';
import '../../exercises/exercise_list_widgets.dart' show ExerciseSearchField;
import '../run_widgets.dart';
import 'offer_actions.dart';
import 'offer_text.dart';
import 'plan_card.dart';
import 'plan_filter_sheet.dart';

/// Every plan that comes with the app in one list, searched by name and
/// filtered by what a lifter chooses by. A tap shows what is in one and
/// offers to add it.
class PlanPickerPage extends ConsumerStatefulWidget {
  const PlanPickerPage({this.type, super.key});

  /// The type of plan it opens with; every type when left out.
  final ProgramType? type;

  @override
  ConsumerState<PlanPickerPage> createState() => _PlanPickerPageState();
}

class _PlanPickerPageState extends ConsumerState<PlanPickerPage> {
  final _search = TextEditingController();
  late var _filter = PlanFilter(types: {?widget.type});

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _setFilter(PlanFilter filter) {
    if (filter.query.isEmpty) _search.clear();
    setState(() => _filter = filter);
  }

  Future<void> _openFilter(List<PlanOffer> offers) async {
    final picked = await showPlanFilterSheet(
      context,
      filter: _filter,
      offers: offers,
    );
    if (picked != null && mounted) _setFilter(picked);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final offers = ref.watch(planOffersProvider(l10n.localeName));
    // A coach who manages the plan brings the programs and routines.
    final managed = watchPlanManager(ref) != null;
    return PageScaffold(
      extendBodyBehindAppBar: true,
      appBar: GlassAppBar(title: Text(l10n.wkReadyMade)),
      // The body's own context: its padding counts the glass bar.
      body: Builder(
        builder: (context) => managed
            ? ListView(
                padding: const EdgeInsets.fromLTRB(
                  16,
                  4,
                  16,
                  28,
                ).underBars(context),
                children: const [ManagedPlanNote()],
              )
            : offers.when(
                data: (offers) => _list(context, offers),
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, stackTrace) => LoadFailed(
                  onRetry: () => ref
                    ..invalidate(builtInIndexProvider)
                    ..invalidate(planTemplatesProvider),
                ),
              ),
      ),
    );
  }

  Widget _list(BuildContext context, List<PlanOffer> offers) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final bars = MediaQuery.paddingOf(context);
    final owned = ref.watch(ownedOffersProvider).value ?? const {};
    final shown = _filter.of(offers);
    // Headings and cards in one flat list, so only what shows is built.
    final items = <Object>[
      for (final (index, offer) in shown.indexed) ...[
        if (index == 0 || shown[index - 1].type != offer.type) offer.type,
        offer,
      ],
    ];
    return CustomScrollView(
      key: const Key('plan_picker_list'),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      slivers: [
        SliverPadding(padding: EdgeInsets.only(top: bars.top)),
        PinnedFilterBar(resetKey: _filter, child: _bar(l10n, offers)),
        SliverToBoxAdapter(child: _summary(l10n, shown.length)),
        if (shown.isEmpty)
          SliverToBoxAdapter(
            child: _NothingFits(
              filter: _filter,
              offers: offers,
              onChanged: _setFilter,
            ),
          )
        else
          SliverPadding(
            padding: EdgeInsets.fromLTRB(16, 0, 16, 24 + bars.bottom),
            sliver: SliverList.builder(
              itemCount: items.length,
              itemBuilder: (context, index) => switch (items[index]) {
                final PlanOffer offer => PlanCard(
                  key: ValueKey('plan.${offer.id}'),
                  offer: offer,
                  isOwned: owned.contains(offer.id),
                  onTap: () => openPlanOffer(context, ref, offer),
                ),
                final ProgramType type => Padding(
                  padding: const EdgeInsets.fromLTRB(4, 16, 4, 10),
                  child: Semantics(
                    header: true,
                    child: Text(
                      typeText(l10n, type),
                      style: AppText.section.copyWith(color: c.tx),
                    ),
                  ),
                ),
                _ => const SizedBox.shrink(),
              },
            ),
          ),
        const PinnedBarRoom(),
      ],
    );
  }

  Widget _bar(AppLocalizations l10n, List<PlanOffer> offers) => Row(
    children: [
      Expanded(
        child: ExerciseSearchField(
          fieldKey: const Key('plan_search'),
          controller: _search,
          hint: l10n.ppSearchHint,
          onChanged: (query) =>
              setState(() => _filter = _filter.copyWith(query: query)),
        ),
      ),
      const SizedBox(width: 8),
      FilterButton(
        key: const Key('plan_filter_button'),
        count: _chosen.length,
        onTap: () => _openFilter(offers),
      ),
    ],
  );

  /// What the filter sheet has on; the search field shows its own part.
  List<PlanCriterion> get _chosen => [
    for (final criterion in _filter.active)
      if (criterion != PlanCriterion.query) criterion,
  ];

  /// The filters that are on with the way to clear them, and how many
  /// plans fit.
  Widget _summary(AppLocalizations l10n, int count) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (_chosen.isNotEmpty)
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 2, 16, 0),
          child: FilterSummary(
            parts: [
              for (final criterion in _chosen)
                criterionText(l10n, _filter, criterion),
            ],
            onClear: () => _setFilter(PlanFilter(query: _filter.query)),
          ),
        ),
      if (count > 0)
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 16, 0),
          child: Text(
            l10n.ppCount(count),
            key: const Key('plan_count'),
            style: AppText.secondary.copyWith(color: context.c.mu),
          ),
        ),
    ],
  );
}

/// Nothing fits the filters: which of them to let go of, with what that
/// would find, and the way to clear them all.
class _NothingFits extends StatelessWidget {
  const _NothingFits({
    required this.filter,
    required this.offers,
    required this.onChanged,
  });

  final PlanFilter filter;
  final List<PlanOffer> offers;
  final ValueChanged<PlanFilter> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final loosenings = looseningsOf(filter, offers);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24).underBottomBar(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          EmptyHint(
            icon: Icons.search_off_rounded,
            title: l10n.ppNothingTitle,
            body: loosenings.isEmpty
                ? l10n.ppNothingMore
                : l10n.ppNothingLeaveOut(loosenings.length),
          ),
          if (loosenings.isNotEmpty)
            ChoiceGroup(
              children: [
                for (final (:criterion, :count) in loosenings)
                  ValueRow(
                    key: Key('plan_loosen_${criterion.name}'),
                    label: criterionText(l10n, filter, criterion),
                    value: l10n.ppShowResults(count),
                    onTap: () => onChanged(filter.without(criterion)),
                  ),
              ],
            )
          else
            TextButton(
              key: const Key('plan_clear_all'),
              onPressed: () => onChanged(const PlanFilter()),
              child: Text(l10n.exClearFilters),
            ),
        ],
      ),
    );
  }
}
