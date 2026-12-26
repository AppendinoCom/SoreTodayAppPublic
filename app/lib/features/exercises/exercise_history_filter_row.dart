import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/model/program.dart';
import '../../domain/stats/exercise_history_filter.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../l10n/plan_texts_delegate.dart';
import '../common/option_sheet.dart';
import '../program/program.dart';
import 'exercise_filter_bar.dart';

/// Which part of an exercise's history its page shows, by exercise id.
/// Kept while the app runs, so that the page opens again as it was left.
final exerciseHistoryFilterProvider =
    NotifierProvider.family<ExerciseHistoryFilter, HistoryFilter, String>(
      ExerciseHistoryFilter.new,
    );

class ExerciseHistoryFilter extends Notifier<HistoryFilter> {
  ExerciseHistoryFilter(this.exerciseId);

  final String exerciseId;

  @override
  HistoryFilter build() => const HistoryFilter.all();

  void show(HistoryFilter filter) => state = filter;
}

/// The name of a program cycle: "Min-Max · Cycle 2", or the cycle alone
/// when the program is gone.
String cycleName(
  AppLocalizations l10n,
  Map<String, Program> programs,
  ProgramCycle cycle,
) {
  final program = programs[cycle.programId];
  final name = l10n.plan(program?.name.trim() ?? '');
  final label = l10n.cycleLabel(planUnitOf(program), cycle.cycle);
  return name.isEmpty ? label : '$name · $label';
}

/// Two menus over an exercise's history: a program cycle (or the workouts
/// outside any program) and, within a cycle, a week. Only where the
/// history has something to narrow.
class ExerciseHistoryFilterRow extends ConsumerWidget {
  const ExerciseHistoryFilterRow({
    required this.exerciseId,
    required this.options,
    required this.programs,
    super.key,
  });

  final String exerciseId;
  final HistoryFilterOptions options;
  final Map<String, Program> programs;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final filter = options.fit(
      ref.watch(exerciseHistoryFilterProvider(exerciseId)),
    );
    void show(HistoryFilter next) =>
        ref.read(exerciseHistoryFilterProvider(exerciseId).notifier).show(next);
    final cycle = filter.cycle;
    final week = filter.week;
    final weeks = cycle == null ? const <int>[] : options.weeksOf(cycle);
    return SizedBox(
      height: 34,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          MenuPill(
            key: const Key('exercise_history_scope'),
            // A long program name still leaves the week pill in sight.
            maxLabelWidth: MediaQuery.sizeOf(context).width * 0.5,
            label: filter.isOutside
                ? l10n.exHistoryOutsidePrograms
                : cycle == null
                ? l10n.exHistoryAllWorkouts
                : cycleName(l10n, programs, cycle),
            isActive: filter.isActive,
            onTap: () => _pickScope(context, filter, show),
          ),
          if (cycle != null && weeks.length > 1) ...[
            const SizedBox(width: 8),
            MenuPill(
              key: const Key('exercise_history_week'),
              label: week == null
                  ? l10n.exHistoryAllWeeks
                  : l10n.exHistoryWeek(week),
              isActive: week != null,
              onTap: () => _pickWeek(context, cycle, week, weeks, show),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _pickScope(
    BuildContext context,
    HistoryFilter filter,
    ValueChanged<HistoryFilter> show,
  ) async {
    final l10n = AppLocalizations.of(context);
    final chosen = await showOptionSheet<HistoryFilter>(
      context,
      title: l10n.exHistoryFilterTitle,
      noneLabel: l10n.exHistoryAllWorkouts,
      selected: {
        if (filter.isOutside)
          const HistoryFilter.outsidePrograms()
        else if (filter.cycle case final cycle?)
          HistoryFilter.cycle(cycle),
      },
      groups: [
        SheetOptionGroup([
          for (final cycle in options.cycles)
            SheetOption(
              HistoryFilter.cycle(cycle),
              cycleName(l10n, programs, cycle),
            ),
          if (options.hasOutside)
            SheetOption(
              const HistoryFilter.outsidePrograms(),
              l10n.exHistoryOutsidePrograms,
            ),
        ]),
      ],
    );
    if (chosen != null) {
      show(chosen.firstOrNull ?? const HistoryFilter.all());
    }
  }

  Future<void> _pickWeek(
    BuildContext context,
    ProgramCycle cycle,
    int? week,
    List<int> weeks,
    ValueChanged<HistoryFilter> show,
  ) async {
    final l10n = AppLocalizations.of(context);
    final chosen = await showOptionSheet<int>(
      context,
      title: l10n.exHistoryWeekTitle,
      noneLabel: l10n.exHistoryAllWeeks,
      selected: {?week},
      groups: [
        SheetOptionGroup([
          for (final number in weeks)
            SheetOption(number, l10n.exHistoryWeek(number)),
        ]),
      ],
    );
    if (chosen != null) {
      show(HistoryFilter.cycle(cycle, week: chosen.firstOrNull));
    }
  }
}
