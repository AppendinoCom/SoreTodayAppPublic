import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../domain/generator/workout_focus.dart';
import '../../domain/generator/smart_workout.dart';
import '../../domain/model/planned_set.dart';
import '../../domain/model/slot.dart';
import '../../domain/settings/weight_unit.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../l10n/plan_texts_delegate.dart';
import '../common/effort_text.dart';
import '../common/exercise_media/exercise_thumbnail.dart';
import '../common/exercise_placeholder.dart' show regionColorsOf;
import '../common/stats/muscle_labels.dart';
import '../common/stats/stats_widgets.dart';
import 'smart_labels.dart';
import '../../domain/plan/without_effort.dart';
import '../common/effort_shown.dart';

String focusLabel(AppLocalizations l10n, WorkoutFocus focus) => switch (focus) {
  WorkoutFocus.auto => l10n.genFocusAuto,
  WorkoutFocus.fullBody => l10n.genFocusFullBody,
  WorkoutFocus.upper => l10n.genFocusUpper,
  WorkoutFocus.lower => l10n.genFocusLower,
  WorkoutFocus.push => l10n.genFocusPush,
  WorkoutFocus.pull => l10n.genFocusPull,
  WorkoutFocus.legs => l10n.genFocusLegs,
};

/// What a slot of a generated workout asks for: `3 × 8-12`, with the
/// target effort on [scale] and the warm-ups where it has them.
String slotLine(
  AppLocalizations l10n,
  Slot slot, {
  EffortScale scale = EffortScale.rir,
}) {
  final working = [
    for (final set in slot.sets)
      if (set.type != SetType.warmup) set,
  ];
  final warmups = slot.sets.length - working.length;
  final first = working.firstOrNull;
  final rir = first?.rir;
  return [
    if (first != null)
      l10n.genSetsLine(working.length, l10n.plan(first.reps?.label ?? '')),
    if (rir != null) effortLabel(l10n, scale, rir),
    if (warmups > 0) l10n.genWarmups(warmups),
  ].join(' · ');
}

int _workingOf(Slot slot) =>
    slot.sets.where((s) => s.type != SetType.warmup).length;

/// One exercise of the proposal: what it is, what it asks for, its
/// weight and why, and the buttons to replace it or open its options.
class PickCard extends ConsumerWidget {
  const PickCard({
    required this.index,
    required this.pick,
    required this.slot,
    required this.unit,
    required this.onTap,
    required this.onReplace,
    required this.onMore,
    this.cut = 0,
    super.key,
  });

  /// The working sets Readiness took off (READINESS_PLAN.md §11.6): the
  /// count before is shown struck through.
  final int cut;
  final int index;
  final SmartPick pick;
  final Slot slot;
  final WeightUnit unit;
  final VoidCallback onTap;
  final VoidCallback onReplace;
  final VoidCallback onMore;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final exercise = pick.exercise;
    final colors = regionColorsOf(context, pick.muscle);
    final load = pick.load;
    return StatsCard(
      padding: const EdgeInsets.fromLTRB(12, 12, 2, 12),
      onTap: onTap,
      child: Row(
        children: [
          ExerciseThumbnail(
            key: Key('gen_thumb_$index'),
            exercise: exercise,
            width: 52,
            height: 52,
            opensPicture: true,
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
                  style: AppText.cardTitleSm.copyWith(
                    color: c.tx,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 3),
                Text.rich(
                  TextSpan(
                    children: [
                      if (cut > 0)
                        TextSpan(
                          text: '${_workingOf(slot) + cut} ×',
                          style: const TextStyle(
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                      if (cut > 0) const TextSpan(text: ' '),
                      TextSpan(
                        text: slotLine(
                          l10n,
                          effortShown(context, ref)
                              ? slot
                              : withoutEffortTargets(slot),
                          scale: ref.watch(effortScaleProvider),
                        ),
                        style: cut > 0
                            ? TextStyle(
                                color: c.acd,
                                fontWeight: FontWeight.w600,
                              )
                            : null,
                      ),
                    ],
                  ),
                  key: Key('gen_sets_$index'),
                  style: AppText.secondary.copyWith(color: c.mu),
                ),
                if (load != null)
                  Text(
                    key: Key('gen_load_$index'),
                    '${loadText(l10n, load.kilograms, unit)} · '
                    '${loadSourceLabel(l10n, load.source)}',
                    style: AppText.secondary.copyWith(
                      color: c.tx,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    InfoPill(
                      muscleLabel(l10n, pick.muscle),
                      color: colors.ink,
                      tint: colors.tint,
                    ),
                    if (slot.supersetGroup != null)
                      InfoPill(
                        l10n.smartSupersetTag(slot.supersetGroup!),
                        color: c.bl,
                        tint: c.bl.withValues(alpha: 0.12),
                      ),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            key: Key('gen_replace_$index'),
            tooltip: l10n.genReplace,
            visualDensity: VisualDensity.compact,
            icon: Icon(Icons.swap_horiz_rounded, color: c.mu, size: 22),
            onPressed: onReplace,
          ),
          IconButton(
            key: Key('gen_more_$index'),
            tooltip: l10n.smartActions,
            visualDensity: VisualDensity.compact,
            icon: Icon(Icons.more_vert_rounded, color: c.mu, size: 22),
            onPressed: onMore,
          ),
        ],
      ),
    );
  }
}
