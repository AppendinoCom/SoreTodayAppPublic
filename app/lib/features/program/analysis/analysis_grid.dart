import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../../../app/theme.dart';
import '../../../domain/analysis/plan_analysis.dart';
import 'analysis_subject.dart';
import 'analysis_text.dart';
import '../../../l10n/plan_texts_delegate.dart';

/// The label of each day of [week] over the grid: the weekday for the
/// standing week, the day's number in a program.
List<String> dayLabels(PlanCheck check, WeekAnalysis week, String locale) {
  final isWeekPlan = check.subject is WeekPlanSubject;
  return [
    for (final (index, day) in week.week.days.indexed)
      isWeekPlan
          // 1 January 2024 was a Monday.
          ? DateFormat.E(locale).format(DateTime(2024, 1, 1 + day.position))
          : '${index + 1}',
  ];
}

/// The graded muscles down, the days across, each cell the muscle's sets
/// on that day. Cells of a muscle trained hard on two days in a row are
/// outlined in the colour of that finding.
class MuscleDayGrid extends StatelessWidget {
  const MuscleDayGrid({required this.week, required this.words, super.key});

  final WeekAnalysis week;
  final AnalysisWords words;

  static const _cell = 30.0;
  static const _label = 92.0;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final days = week.tally.days;
    final labels = dayLabels(words.check, week, words.l10n.localeName);
    final muscles = [
      for (final muscle in gradedMuscles)
        if (days.any((d) => (d.muscleSets[muscle] ?? 0) > 0)) muscle,
    ];
    final flagged = _flagged();
    final most = [
      for (final day in days)
        for (final muscle in muscles) day.muscleSets[muscle] ?? 0,
    ].fold(0.0, (m, v) => v > m ? v : m);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const SizedBox(width: _label),
              for (final label in labels)
                SizedBox(
                  width: _cell + 4,
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    style: AppText.caption.copyWith(color: c.mu),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          for (final muscle in muscles)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                children: [
                  SizedBox(
                    width: _label,
                    child: Text(
                      words.muscle(muscle),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.secondary.copyWith(color: c.tx),
                    ),
                  ),
                  for (final day in days)
                    _Cell(
                      sets: day.muscleSets[muscle] ?? 0,
                      most: most,
                      flag: flagged['$muscle|${day.day.id}'],
                      words: words,
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  /// The worst back-to-back status of each muscle on each day it is
  /// flagged on, by `muscle|dayId`.
  Map<String, CheckStatus> _flagged() {
    final flagged = <String, CheckStatus>{};
    for (final f in week.findings) {
      if (f.kind != CheckKind.backToBack || f.muscle == null) continue;
      if (f.status == CheckStatus.onTarget) continue;
      for (final dayId in [f.dayId, f.otherDayId]) {
        if (dayId == null) continue;
        final key = '${f.muscle}|$dayId';
        flagged[key] = (flagged[key] ?? CheckStatus.onTarget).worst(f.status);
      }
    }
    return flagged;
  }
}

class _Cell extends StatelessWidget {
  const _Cell({
    required this.sets,
    required this.most,
    required this.flag,
    required this.words,
  });

  final double sets;
  final double most;
  final CheckStatus? flag;
  final AnalysisWords words;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final share = most <= 0 ? 0.0 : (sets / most).clamp(0.0, 1.0);
    final fill = sets <= 0
        ? c.seg.withValues(alpha: 0.5)
        : Color.lerp(c.acl, c.ac, share)!;
    final flagColor = flag == null ? null : statusColors(context, flag!).$1;
    return Container(
      width: _cellSize,
      height: _cellSize,
      margin: const EdgeInsets.symmetric(horizontal: 2),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(8),
        border: flagColor == null
            ? null
            : Border.all(color: flagColor, width: 2),
      ),
      child: sets <= 0
          ? null
          : Text(
              words.number(sets),
              style: AppText.caption.copyWith(
                color: share > 0.55 ? c.onAccent : c.acd,
                fontWeight: FontWeight.w600,
              ),
            ),
    );
  }
}

const _cellSize = MuscleDayGrid._cell;

/// Under the grid of a program: which day each number stands for.
class DayLegend extends StatelessWidget {
  const DayLegend({required this.week, required this.words, super.key});

  final WeekAnalysis week;
  final AnalysisWords words;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Text(
      [
        for (final (index, day) in week.week.days.indexed)
          '${index + 1} ${words.l10n.plan(day.name)}',
      ].join(' · '),
      style: AppText.caption.copyWith(color: c.mu),
    );
  }
}
