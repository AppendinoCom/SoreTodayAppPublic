import 'package:collection/collection.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../domain/model/exercise.dart';
import '../../domain/model/planned_set.dart';
import '../../domain/model/previous_performance.dart';
import '../../domain/model/program.dart';
import '../../domain/model/slot.dart';
import '../../domain/plan/set_runs.dart';
import '../../domain/settings/weight_unit.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../l10n/plan_texts_delegate.dart';
import '../common/cardio_text.dart';
import '../common/effort_text.dart';
import '../common/exercise_media/exercise_thumbnail.dart';
import '../common/formatting.dart';
import '../common/unit_text.dart';
import 'day_detail_state.dart';
import 'plan_percent.dart';
import 'plan_text.dart';
import 'run_widgets.dart';
import '../common/effort_shown.dart';
import '../../domain/plan/without_effort.dart';

/// One exercise of a day's plan: every set it asks for, the program's
/// note and what the lifter did last time.
class DayExerciseCard extends ConsumerWidget {
  const DayExerciseCard({
    required this.detail,
    required this.slot,
    required this.number,
    required this.unit,
    super.key,
  });

  final DayDetail detail;
  final Slot slot;
  final int number;
  final WeightUnit unit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final scale = ref.watch(effortScaleProvider);
    final distance = ref.watch(distanceUnitProvider);
    final percent = watchPercentText(ref, l10n, slot);
    String runText(SetRun run, {required bool showRest}) => unbroken(
      describeSetRun(
        l10n,
        run,
        percent: percent,
        showRest: showRest,
        scale: scale,
        distance: distance,
      ),
    );
    final exercise = detail.state.exercises[slot.exerciseId];
    // Where effort is not tracked the plan reads without its targets.
    final plan = SlotPlan.of(
      effortShownFor(ref, detail.state.run.program.effort)
          ? slot
          : withoutEffortTargets(slot),
    );
    final technique = detail.state.run.program.techniques.firstWhereOrNull(
      (technique) => technique.id == slot.techniqueId,
    );
    final note = l10n.plan((slot.note ?? exercise?.note)?.trim() ?? '');
    final previous = detail.previous[slot.exerciseId];
    return SurfaceCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Header(
            number: number,
            exercise: exercise,
            name: exercise?.name ?? l10n.unknownExercise,
            muscles: exercise?.primaryMuscles ?? const [],
            onTap: () => context.push(exerciseRoute(slot.exerciseId)),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Pills(detail: detail, slot: slot),
                if (plan.warmups.isNotEmpty)
                  _SetBlock(
                    label: l10n.setTypeWarmup,
                    color: c.am,
                    lines: [
                      for (final run in plan.warmups)
                        runText(run, showRest: false),
                    ],
                  ),
                if (plan.working.isNotEmpty)
                  _SetBlock(
                    label: l10n.workingSets,
                    color: c.ac,
                    lines: [
                      for (final run in plan.working)
                        runText(run, showRest: slot.restNote == null),
                    ],
                  ),
                // A technique done within the sets (integrated partials)
                // adds none of its own and is named alone.
                if (plan.extensions.isNotEmpty || technique != null)
                  _SetBlock(
                    label: technique == null
                        ? l10n.intensitySets
                        : l10n.plan(technique.name),
                    color: c.pu,
                    onInfo: technique?.description == null
                        ? null
                        : () => _showTechnique(context, technique!),
                    lines: [
                      for (final run in plan.extensions)
                        '${setTypeName(l10n, run.set.type)} · '
                            '${runText(run, showRest: false)}',
                    ],
                  ),
                if (note.isNotEmpty) _Note(text: note),
                if (previous != null)
                  _LastTime(previous: previous, unit: unit, distance: distance),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

void _showTechnique(BuildContext context, Technique technique) {
  final l10n = AppLocalizations.of(context);
  final c = context.c;
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) => SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n.plan(technique.name),
              style: AppText.section.copyWith(color: c.tx),
            ),
            const SizedBox(height: 10),
            Text(
              l10n.plan(technique.description ?? ''),
              style: AppText.bodyLg.copyWith(color: c.mu),
            ),
          ],
        ),
      ),
    ),
  );
}

class _Header extends StatelessWidget {
  const _Header({
    required this.number,
    required this.exercise,
    required this.name,
    required this.muscles,
    required this.onTap,
  });

  final int number;
  final Exercise? exercise;
  final String name;
  final List<String> muscles;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 12, 12),
        child: Row(
          children: [
            Container(
              width: 30,
              height: 30,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: c.seg, shape: BoxShape.circle),
              child: Text(
                '$number',
                style: AppText.counter.copyWith(color: c.mu),
              ),
            ),
            const SizedBox(width: 12),
            if (exercise case final exercise?) ...[
              ExerciseThumbnail(
                key: ValueKey('day_thumb.${exercise.id}'),
                exercise: exercise,
                width: 48,
                height: 48,
                opensPicture: true,
              ),
              const SizedBox(width: 12),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: AppText.cardTitle.copyWith(color: c.tx)),
                  if (muscles.isNotEmpty)
                    Text(
                      muscles.join(' · '),
                      style: AppText.caption.copyWith(color: c.mu),
                    ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, size: 20, color: c.li),
          ],
        ),
      ),
    );
  }
}

/// Superset, rest guidance and what is logged already.
class _Pills extends StatelessWidget {
  const _Pills({required this.detail, required this.slot});

  final DayDetail detail;
  final Slot slot;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final planned = slot.sets.where((set) => set.type != SetType.warmup).length;
    final logged = detail.loggedSetsOf(slot);
    final pills = [
      if (logged > 0)
        TagPill(
          l10n.setsLogged(logged, planned),
          icon: logged >= planned ? Icons.check_rounded : null,
          color: logged >= planned ? c.gr : c.am,
          tint: logged >= planned ? c.grl : c.aml,
        ),
      if (slot.supersetGroup != null)
        TagPill(
          l10n.supersetLabel(slot.supersetGroup!),
          color: c.bl,
          tint: c.bll,
        ),
      if (slot.restNote != null)
        TagPill(
          l10n.planRest(l10n.plan(slot.restNote!)),
          icon: Icons.timer_outlined,
        ),
    ];
    if (pills.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Wrap(spacing: 6, runSpacing: 6, children: pills),
    );
  }
}

/// The sets of one kind: a coloured label and a line per run of sets.
class _SetBlock extends StatelessWidget {
  const _SetBlock({
    required this.label,
    required this.color,
    required this.lines,
    this.onInfo,
  });

  final String label;
  final Color color;
  final List<String> lines;

  /// Opens the description of the technique, when there is one.
  final VoidCallback? onInfo;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final heading = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 6,
          height: 6,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Flexible(child: Eyebrow(label, color: color)),
        if (onInfo != null) ...[
          const SizedBox(width: 6),
          Icon(Icons.info_outline_rounded, size: 14, color: color),
        ],
      ],
    );
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (onInfo == null)
            heading
          else
            InkWell(
              onTap: onInfo,
              borderRadius: BorderRadius.circular(AppRadii.field),
              child: heading,
            ),
          const SizedBox(height: 4),
          for (final line in lines)
            Padding(
              padding: const EdgeInsets.only(left: 14, top: 2),
              child: Text(line, style: AppText.bodySm.copyWith(color: c.tx)),
            ),
        ],
      ),
    );
  }
}

/// The program's coaching note for the exercise.
class _Note extends StatelessWidget {
  const _Note({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 14),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: c.inputBg,
        borderRadius: BorderRadius.circular(AppRadii.field),
      ),
      child: ProgramText(text, style: AppText.secondary.copyWith(color: c.mu)),
    );
  }
}

class _LastTime extends StatelessWidget {
  const _LastTime({
    required this.previous,
    required this.unit,
    required this.distance,
  });

  final PreviousPerformance previous;
  final WeightUnit unit;
  final DistanceUnit distance;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final sets = [
      for (final set in previous.sets)
        if (set.type != SetType.warmup)
          formatLoggedSet(l10n, set, unit, distance: distance),
    ].where((text) => text.isNotEmpty);
    if (sets.isEmpty) return const SizedBox.shrink();
    final date = formatDay(previous.at, l10n.localeName);
    final week = previous.position?.weekNumber;
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.history_rounded, size: 16, color: c.li),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  week == null
                      ? l10n.lastTime(date)
                      : l10n.lastTimeAt(date, week),
                  style: AppText.caption.copyWith(color: c.mu),
                ),
                const SizedBox(height: 2),
                Text(
                  '${sets.join('  ·  ')} ${unit.shownIn(l10n.localeName)}',
                  style: AppText.counter.copyWith(color: c.tx),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
