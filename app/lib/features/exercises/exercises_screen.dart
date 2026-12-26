import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../data/gym_providers.dart';
import '../../data/providers.dart';
import '../../domain/gym/gym.dart';
import '../../domain/model/exercise.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/stats/muscle_labels.dart';
import '../common/stats/stats_widgets.dart';
import '../common/glass/glass.dart';
import 'exercise_filter_bar.dart';
import 'exercise_form_sheet.dart';
import 'exercise_list_logic.dart';
import 'exercise_list_widgets.dart';
import 'exercise_providers.dart';

/// Every exercise the app knows: searched, filtered, grouped, and the way
/// to add one's own. Opened from Profile and Progress over the tabs.
class ExercisesScreen extends ConsumerStatefulWidget {
  const ExercisesScreen({super.key});

  @override
  ConsumerState<ExercisesScreen> createState() => _ExercisesScreenState();
}

class _ExercisesScreenState extends ConsumerState<ExercisesScreen> {
  final _search = TextEditingController();
  var _filter = const ExerciseFilter();
  var _grouping = ExerciseGrouping.alphabet;

  /// The gym filter is on whenever there is a gym, until it is tapped off.
  bool _gymOff = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    final created = await showExerciseForm(context);
    if (created != null && mounted) context.push(exerciseRoute(created.id));
  }

  void _clearFilters() {
    _search.clear();
    setState(() => _filter = const ExerciseFilter());
  }

  /// Takes what the filter bar changed; the gym is kept apart, as on or
  /// off, so that it follows the gym the lifter trains at.
  void _setFilter(ExerciseFilter filter, Gym? gym) => setState(() {
    _gymOff = gym != null && filter.gym == null;
    _filter = filter.copyWith(gym: () => null);
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final catalogue = ref.watch(exerciseCatalogueProvider);
    return PageScaffold(
      extendBodyBehindAppBar: true,
      appBar: GlassAppBar(
        title: Text(l10n.tabExercises),
        actions: [
          IconButton(
            onPressed: _add,
            tooltip: l10n.exAdd,
            icon: const Icon(Icons.add_rounded),
          ),
        ],
      ),
      // The body's own context: its padding counts the glass bar.
      body: Builder(
        builder: (context) => catalogue.when(
          data: (_) => switch (ref.watch(exerciseIndexProvider)) {
            final index? => _list(context, index),
            null => const Center(child: CircularProgressIndicator()),
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stackTrace) => Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(l10n.loadFailed),
                TextButton(
                  onPressed: () => ref.invalidate(exerciseCatalogueProvider),
                  child: Text(l10n.retry),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _list(BuildContext context, ExerciseIndex index) {
    final l10n = AppLocalizations.of(context);
    final last = ref.watch(lastTrainedProvider);
    final now = ref.watch(clockProvider)();
    final gym = ref.watch(activeGymProvider);
    final bars = MediaQuery.paddingOf(context);
    final filter = _filter.copyWith(gym: () => _gymOff ? null : gym);
    final sections = index.sections(filter, grouping: _grouping);
    final hiddenNote = GymHiddenNote(
      hidden: filter.gym == null
          ? 0
          : index.count(_filter) - index.count(filter),
      gymName: gym?.name ?? '',
      onShowAll: () => setState(() => _gymOff = true),
    );
    final count = sections.fold(0, (sum, s) => sum + s.exercises.length);
    final hasAny = !index.isEmpty;
    // Headings and rows in one flat list, so only what shows is built.
    final items = <Object>[
      for (final section in sections) ...[
        if (!_filter.hasQuery) section,
        ...section.exercises,
      ],
    ];
    return CustomScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      slivers: [
        SliverPadding(padding: EdgeInsets.only(top: bars.top)),
        PinnedFilterBar(
          key: const Key('exercises_filter_bar'),
          resetKey: (filter, _grouping),
          child: ExerciseFilterBar(
            filter: filter,
            index: index,
            gym: gym,
            onChanged: (filter) => _setFilter(filter, gym),
            search: ExerciseSearchField(
              controller: _search,
              onChanged: (query) =>
                  setState(() => _filter = _filter.copyWith(query: query)),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ExerciseFilterSummary(
                filter: filter,
                onChanged: (filter) => _setFilter(filter, gym),
              ),
              _countRow(context, count),
            ],
          ),
        ),
        if (items.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: hasAny
                ? Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      EmptyHint(
                        icon: Icons.search_off_rounded,
                        title: l10n.exNoMatchTitle,
                        body: l10n.exNoMatchBody,
                      ),
                      hiddenNote,
                      TextButton(
                        onPressed: _clearFilters,
                        child: Text(l10n.exClearFilters),
                      ),
                    ],
                  )
                : EmptyHint(
                    icon: Icons.fitness_center_rounded,
                    title: l10n.exEmptyTitle,
                    body: l10n.exEmptyBody,
                  ),
          )
        else
          SliverPadding(
            padding: EdgeInsets.fromLTRB(16, 0, 16, 24 + bars.bottom),
            sliver: SliverList.builder(
              itemCount: items.length + 1,
              itemBuilder: (context, index) =>
                  switch (index == items.length ? hiddenNote : items[index]) {
                    final GymHiddenNote note => note,
                    final ExerciseSection section => ExerciseSectionTitle(
                      _grouping == ExerciseGrouping.muscle
                          ? muscleLabel(l10n, section.title)
                          : section.title,
                      count: section.exercises.length,
                    ),
                    final Exercise exercise => ExerciseListRow(
                      exercise: exercise,
                      lastTrained: last[exercise.id],
                      now: now,
                      onTap: () => context.push(exerciseRoute(exercise.id)),
                    ),
                    _ => const SizedBox.shrink(),
                  },
            ),
          ),
        const PinnedBarRoom(),
      ],
    );
  }

  /// How many exercises show, and whether by letter or by muscle.
  Widget _countRow(BuildContext context, int count) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 16, 0),
      child: Row(
        children: [
          Expanded(
            child: Text(
              l10n.exCount(count),
              style: AppText.secondary.copyWith(color: c.mu),
            ),
          ),
          if (!_filter.hasQuery)
            SizedBox(
              width: 190,
              child: SegmentedPicker<ExerciseGrouping>(
                values: ExerciseGrouping.values,
                selected: _grouping,
                height: 28,
                onChanged: (grouping) => setState(() => _grouping = grouping),
                labelOf: (grouping) => switch (grouping) {
                  ExerciseGrouping.alphabet => l10n.exGroupAlphabet,
                  ExerciseGrouping.muscle => l10n.exGroupMuscle,
                },
              ),
            ),
        ],
      ),
    );
  }
}
