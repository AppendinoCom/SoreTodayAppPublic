import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../data/exercise_photo_providers.dart';
import '../../data/exercise_translation_providers.dart';
import '../../data/history_providers.dart';
import '../../data/prefs_provider.dart';
import '../../data/training_profile_providers.dart';
import '../../data/providers.dart';
import '../../domain/media/youtube.dart';
import '../../domain/model/exercise.dart';
import '../../domain/model/slot.dart';
import '../../domain/settings/app_prefs.dart';
import '../../domain/run/week_kinds.dart';
import '../../domain/stats/exercise_history_filter.dart';
import '../../domain/stats/exercise_sessions.dart';
import '../../domain/stats/records.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../l10n/plan_texts_delegate.dart';
import '../common/sentence_case.dart';
import '../common/stats/muscle_labels.dart';
import '../common/stats/stats_widgets.dart';
import 'exercise_about_section.dart';
import 'exercise_cardio_progress_card.dart';
import 'exercise_choice_cards.dart';
import 'exercise_choice_provider.dart';
import 'exercise_form_sheet.dart';
import 'exercise_history_filter_row.dart';
import '../common/stats/exercise_session_card.dart';
import 'exercise_library_link.dart';
import 'exercise_move_header.dart';
import 'exercise_notes_section.dart';
import 'exercise_photo_header.dart';
import 'exercise_one_rep_max_card.dart';
import 'exercise_rep_records_card.dart';
import 'exercise_reference_card.dart';
import 'exercise_progress_card.dart';
import 'exercise_records_section.dart';
import '../common/exercise_media/exercise_media_sheet.dart';
import '../common/exercise_media/exercise_motions.dart';
import '../common/exercise_media/exercise_thumbnail.dart';
import 'exercise_video_header.dart';
import 'exercise_video_link_sheet.dart';
import '../common/glass/glass.dart';

/// Everything about one exercise: video, notes, history, bests.
class ExerciseDetailScreen extends ConsumerWidget {
  const ExerciseDetailScreen({required this.exerciseId, super.key});

  final String exerciseId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final catalogue = ref.watch(exerciseCatalogueProvider);
    final exercise = catalogue.value?[exerciseId];
    if (exercise == null) {
      return PageScaffold(
        extendBodyBehindAppBar: true,
        appBar: GlassAppBar(),
        body: Center(
          child: catalogue.isLoading
              ? const CircularProgressIndicator()
              : EmptyHint(
                  icon: Icons.help_outline_rounded,
                  title: l10n.unknownExercise,
                ),
        ),
      );
    }
    final prefs = ref.watch(prefsProvider).value ?? const AppPrefs();
    final log = ref.watch(trainingLogProvider).value ?? const [];
    final programs = ref.watch(programsProvider).value ?? const {};
    final now = ref.watch(clockProvider)();
    final sessions = sessionsOf(
      exerciseId,
      log,
      weekKinds: WeekKinds.of(programs.values),
    );
    // Logged by distance, or (an exercise whose own mode is unset, such
    // as one from a program) its history holds distances.
    final isCardio =
        exercise.inputMode == SetInputMode.distance ||
        sessions.any((s) => s.sets.any((set) => set.meters != null));
    final records = recordsOf(sessions, byDistance: isCardio);
    // Logged on a list of the lifter's own: its bests and progress are
    // steps on that list, not weights.
    final choices = isCardio
        ? null
        : ref.watch(exerciseChoiceScaleProvider(exerciseId));
    final filterOptions = HistoryFilterOptions.of(sessions);
    final photo = watchExercisePhoto(ref, exercise);
    final motion = watchExerciseMotion(ref, exercise);
    final historyFilter = filterOptions.fit(
      ref.watch(exerciseHistoryFilterProvider(exerciseId)),
    );
    final newestFirst = filterHistory(sessions.reversed, historyFilter);
    return PageScaffold(
      extendBodyBehindAppBar: true,
      appBar: GlassAppBar(
        actions: [
          // With a photo or the movement in the header, the link is set
          // up here.
          if (!exercise.isArchived &&
              (exercise.videoUrl != null || photo != null || motion != null))
            IconButton(
              tooltip: l10n.libVideoLink,
              icon: const Icon(Icons.link_rounded),
              onPressed: () => showVideoLinkSheet(context, exercise),
            ),
          if (exercise.isCustom && !exercise.isArchived) ...[
            IconButton(
              tooltip: l10n.exEdit,
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => showExerciseForm(context, exercise: exercise),
            ),
            IconButton(
              tooltip: l10n.exDelete,
              icon: const Icon(Icons.delete_outline_rounded),
              onPressed: () async {
                final isGone = await confirmDeleteExercise(
                  context,
                  ref,
                  exercise,
                );
                if (isGone && context.mounted) context.pop();
              },
            ),
          ],
        ],
      ),
      body: Builder(
        // Below the scaffold: its context knows the room the bars take.
        builder: (context) => CustomScrollView(
          slivers: [
            SliverPadding(
              padding: EdgeInsets.fromLTRB(
                16,
                MediaQuery.paddingOf(context).top,
                16,
                0,
              ),
              sliver: SliverList.list(
                children: [
                  if (photo != null) ...[
                    ExercisePhotoHeader(exercise: exercise, photo: photo),
                    if (webUri(exercise.videoUrl) != null)
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: WatchVideoButton(videoUrl: exercise.videoUrl),
                      ),
                  ] else if (motion != null) ...[
                    ExerciseMoveHeader(motion: motion),
                    _PictureActions(
                      exercise: exercise,
                      catalogue: catalogue.value ?? const {},
                    ),
                  ] else
                    ExerciseVideoHeader(
                      exercise: exercise,
                      onAddLink: exercise.isArchived
                          ? null
                          : () => showVideoLinkSheet(context, exercise),
                    ),
                  _Title(exercise: exercise),
                  ExerciseLibraryLink(
                    exercise: exercise,
                    catalogue: catalogue.value ?? const {},
                  ),
                  if (exercise.note case final note?)
                    _CoachNote(l10n.plan(note)),
                  if (exercise.instructions.isNotEmpty)
                    ExerciseStepsSection(
                      // Its state belongs to this exercise and what is known
                      // of it when the page opens.
                      key: ValueKey(exerciseId),
                      steps: ref.watch(shownStepsProvider(exercise)),
                      startsOpen: sessions.isEmpty,
                    ),
                  ExerciseNotesSection(exerciseId: exerciseId),
                  if (choices != null) ...[
                    ExerciseChoiceRecords(
                      sessions: sessions,
                      scale: choices,
                      estimateOf: (label) =>
                          bandEstimate(ref, choices, label, prefs.weightUnit),
                    ),
                    ExerciseChoiceProgress(sessions: sessions, scale: choices),
                  ] else ...[
                    ExerciseRecordsSection(
                      records: records,
                      unit: prefs.weightUnit,
                      distance: prefs.distanceUnit,
                    ),
                    if (sessions.isNotEmpty && isCardio)
                      ExerciseCardioProgressCard(
                        sessions: sessions,
                        unit: prefs.distanceUnit,
                      )
                    else if (sessions.isNotEmpty)
                      ExerciseProgressCard(
                        sessions: sessions,
                        unit: prefs.weightUnit,
                      ),
                  ],
                  if (!isCardio &&
                      choices == null &&
                      (exercise.inputMode == null ||
                          exercise.inputMode == SetInputMode.numeric))
                    ExerciseOneRepMaxCard(
                      // Its estimate belongs to this exercise and its log.
                      key: ValueKey('orm.$exerciseId.${sessions.length}'),
                      sessions: sessions,
                      unit: prefs.weightUnit,
                      grid: ref.watch(loadGridProvider)(exercise),
                    ),
                  if (!isCardio && choices == null)
                    ExerciseRepRecordsCard(
                      sessions: sessions,
                      unit: prefs.weightUnit,
                    ),
                  if (!isCardio && sessions.any((s) => s.topSet != null))
                    ExerciseReferenceCard(
                      exerciseId: exerciseId,
                      sessions: sessions,
                      unit: prefs.weightUnit,
                    ),
                  _Alternatives(
                    exercise: exercise,
                    catalogue: catalogue.value ?? const {},
                  ),
                  SectionHeader(
                    l10n.exHistory,
                    detail: sessions.isEmpty
                        ? null
                        : l10n.statWorkouts(newestFirst.length),
                  ),
                  if (sessions.isEmpty)
                    EmptyHint(
                      icon: Icons.history_rounded,
                      title: l10n.exNoHistoryTitle,
                      body: l10n.exNoHistoryBody,
                    ),
                ],
              ),
            ),
            if (filterOptions.canNarrow)
              PinnedFilterBar(
                key: const Key('exercise_history_filter_bar'),
                resetKey: historyFilter,
                child: ExerciseHistoryFilterRow(
                  exerciseId: exerciseId,
                  options: filterOptions,
                  programs: programs,
                ),
              ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                16,
                0,
                16,
                32,
              ).underBottomBar(context),
              sliver: SliverList.builder(
                itemCount: newestFirst.length,
                itemBuilder: (context, index) => ExerciseSessionCard(
                  session: newestFirst[index],
                  records: records,
                  programs: programs,
                  unit: prefs.weightUnit,
                  now: now,
                ),
              ),
            ),
            if (filterOptions.canNarrow) const PinnedBarRoom(),
          ],
        ),
      ),
    );
  }
}

/// Under the movement: the exercise's video, and the way to say that
/// the movement is another one's.
class _PictureActions extends StatelessWidget {
  const _PictureActions({required this.exercise, required this.catalogue});

  final Exercise exercise;
  final Map<String, Exercise> catalogue;

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.spaceBetween,
    children: [
      if (webUri(exercise.videoUrl) != null)
        WatchVideoButton(videoUrl: exercise.videoUrl)
      else
        const SizedBox.shrink(),
      if (WrongPictureButton.canCorrect(exercise))
        WrongPictureButton(exercise: exercise, catalogue: catalogue),
    ],
  );
}

class _Title extends StatelessWidget {
  const _Title({required this.exercise});

  final Exercise exercise;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(exercise.name, style: AppText.detailTitle.copyWith(color: c.tx)),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final muscle in exercise.primaryMuscles)
                InfoPill(muscleLabel(l10n, muscle), color: c.acd, tint: c.acl),
              for (final muscle in exercise.secondaryMuscles)
                InfoPill(muscleLabel(l10n, muscle)),
              if (exercise.isCustom)
                InfoPill(l10n.exOwn, color: c.pu, tint: c.pul),
              if (exercise.isArchived)
                InfoPill(l10n.exArchived, color: c.rd, tint: c.rdl),
            ],
          ),
          if (exercise.equipment.isNotEmpty) ...[
            const SizedBox(height: 12),
            ExerciseEquipmentLine(exercise.equipment),
          ],
        ],
      ),
    );
  }
}

/// The note the program gives with the exercise.
class _CoachNote extends StatelessWidget {
  const _CoachNote(this.note);

  final String note;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 3,
            height: 18,
            margin: const EdgeInsets.only(top: 2, right: 10),
            decoration: BoxDecoration(
              color: c.ac,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocalizations.of(context).exCoachNote.upperIn(context),
                  style: AppText.eyebrow.copyWith(color: c.acd),
                ),
                const SizedBox(height: 4),
                Text(note, style: AppText.bodySm.copyWith(color: c.tx)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The exercises that can stand in for this one.
class _Alternatives extends StatelessWidget {
  const _Alternatives({required this.exercise, required this.catalogue});

  final Exercise exercise;
  final Map<String, Exercise> catalogue;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final alternatives = [
      for (final id in exercise.substitutionIds) ?catalogue[id],
    ];
    if (alternatives.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(l10n.exAlternatives),
        StatsCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              for (final (index, alternative) in alternatives.indexed) ...[
                if (index > 0) Divider(indent: 78, color: c.divider),
                InkWell(
                  onTap: () => context.push(exerciseRoute(alternative.id)),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
                    child: Row(
                      children: [
                        ExerciseThumbnail(
                          exercise: alternative,
                          width: 56,
                          height: 38,
                          radius: 9,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            alternative.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.cardTitleSm.copyWith(color: c.tx),
                          ),
                        ),
                        Icon(
                          Icons.chevron_right_rounded,
                          color: c.li,
                          size: 20,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
