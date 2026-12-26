import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../data/gym_providers.dart';
import '../../domain/gym/gym.dart';
import '../../domain/model/exercise.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/stats/stats_widgets.dart';
import 'exercise_filter_bar.dart';
import 'exercise_form_sheet.dart';
import 'exercise_list_logic.dart';
import 'exercise_list_widgets.dart';
import 'exercise_providers.dart';
import '../common/exercise_media/exercise_thumbnail.dart';
import '../common/glass/glass.dart';

/// Picks one exercise for another screen: opened with
/// `context.push<String>(exercisePickerRoute)`, it pops with the id of the
/// exercise tapped, or with nothing when the lifter backs out. The
/// exercises trained last come first; one that is missing can be made
/// here and is picked at once. [muscle] filters the list to begin with
/// (`exercisePickerFor`); the lifter can widen it like any filter.
class ExercisePickerScreen extends ConsumerStatefulWidget {
  const ExercisePickerScreen({this.muscle, super.key});

  final String? muscle;

  @override
  ConsumerState<ExercisePickerScreen> createState() =>
      _ExercisePickerScreenState();
}

class _ExercisePickerScreenState extends ConsumerState<ExercisePickerScreen> {
  final _search = TextEditingController();
  late var _filter = ExerciseFilter(muscles: {?widget.muscle});

  /// The gym filter is on whenever there is a gym, until it is tapped off.
  bool _gymOff = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    final name = _filter.query.trim();
    final created = await showExerciseForm(
      context,
      initialName: name.isEmpty ? null : name,
    );
    if (created != null && mounted) context.pop(created.id);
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
    final index = ref.watch(exerciseIndexProvider);
    return PageScaffold(
      extendBodyBehindAppBar: true,
      appBar: GlassAppBar(
        title: Text(l10n.libPickerTitle),
        actions: [
          IconButton(
            tooltip: l10n.exAdd,
            icon: const Icon(Icons.add_rounded),
            onPressed: _create,
          ),
        ],
      ),
      body: Builder(
        // Below the scaffold: its context knows the room the bars take.
        builder: (context) => index == null
            ? const Center(child: CircularProgressIndicator())
            : _body(context, index),
      ),
    );
  }

  Widget _body(BuildContext context, ExerciseIndex index) {
    final l10n = AppLocalizations.of(context);
    final gym = ref.watch(activeGymProvider);
    final filter = _filter.copyWith(gym: () => _gymOff ? null : gym);
    // Narrowed down, the list is the answer; otherwise the exercises
    // trained last lead it and are not repeated below.
    final recent = filter.isActive
        ? const <Exercise>[]
        : index.recent(ref.watch(lastTrainedProvider), gym: filter.gym);
    final recentIds = {for (final exercise in recent) exercise.id};
    final rest = [
      for (final exercise in index.find(filter))
        if (!recentIds.contains(exercise.id)) exercise,
    ];
    final hidden = filter.gym == null
        ? 0
        : index.count(_filter) - index.count(filter);
    final hiddenNote = GymHiddenNote(
      hidden: hidden,
      gymName: gym?.name ?? '',
      onShowAll: () => setState(() => _gymOff = true),
    );
    final items = <Object>[
      if (recent.isNotEmpty) ...[
        l10n.libPickerRecent,
        ...recent,
        if (rest.isNotEmpty) l10n.libPickerOther,
      ],
      ...rest,
    ];
    return CustomScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      slivers: [
        SliverPadding(
          padding: EdgeInsets.only(top: MediaQuery.paddingOf(context).top),
        ),
        PinnedFilterBar(
          key: const Key('exercise_picker_filter_bar'),
          resetKey: filter,
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          child: ExerciseFilterBar(
            filter: filter,
            index: index,
            gym: gym,
            onChanged: (filter) => _setFilter(filter, gym),
            search: ExerciseSearchField(
              fieldKey: const Key('exercise_picker_search'),
              controller: _search,
              onChanged: (query) =>
                  setState(() => _filter = _filter.copyWith(query: query)),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: ExerciseFilterSummary(
            filter: filter,
            onChanged: (filter) => _setFilter(filter, gym),
          ),
        ),
        if (items.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: _nothing(context, hiddenNote),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.only(bottom: 32).underBottomBar(context),
            sliver: SliverList.builder(
              itemCount: items.length + 1,
              itemBuilder: (context, index) =>
                  switch (index == items.length ? hiddenNote : items[index]) {
                    final GymHiddenNote note => note,
                    final String heading => Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: ExerciseSectionTitle(heading),
                    ),
                    final Exercise exercise => _PickerRow(
                      exercise: exercise,
                      onTap: () => context.pop(exercise.id),
                      onDetails: () => context.push(exerciseRoute(exercise.id)),
                    ),
                    _ => const SizedBox.shrink(),
                  },
            ),
          ),
        const PinnedBarRoom(),
      ],
    );
  }

  /// Nothing passes: make the exercise that was searched for, or start
  /// over.
  Widget _nothing(BuildContext context, GymHiddenNote hiddenNote) {
    final l10n = AppLocalizations.of(context);
    final name = _filter.query.trim();
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        EmptyHint(
          icon: Icons.search_off_rounded,
          title: l10n.exNoMatchTitle,
          body: l10n.exNoMatchBody,
        ),
        hiddenNote,
        if (name.isNotEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: FilledButton.icon(
              onPressed: _create,
              icon: const Icon(Icons.add_rounded),
              label: Text(
                l10n.libPickerCreate(name),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        TextButton(onPressed: _clearFilters, child: Text(l10n.exClearFilters)),
      ],
    );
  }
}

/// One exercise to pick: a tap on it picks, the button at its end shows
/// the exercise first.
class _PickerRow extends StatelessWidget {
  const _PickerRow({
    required this.exercise,
    required this.onTap,
    required this.onDetails,
  });

  final Exercise exercise;
  final VoidCallback onTap;
  final VoidCallback onDetails;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final about = exerciseSubtitle(l10n, exercise);
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 7, 6, 7),
        child: Row(
          children: [
            ExerciseThumbnail(
              exercise: exercise,
              width: 60,
              height: 42,
              radius: 10,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    exercise.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.cardTitleSm.copyWith(color: c.tx),
                  ),
                  if (about.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        about,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.caption.copyWith(color: c.mu),
                      ),
                    ),
                ],
              ),
            ),
            IconButton(
              tooltip: l10n.libPickerDetails,
              icon: Icon(Icons.info_outline_rounded, color: c.li, size: 22),
              onPressed: onDetails,
            ),
          ],
        ),
      ),
    );
  }
}
