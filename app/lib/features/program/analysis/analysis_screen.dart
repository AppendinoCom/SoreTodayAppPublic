import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../app/theme.dart';
import '../../../data/providers.dart';
import '../../../domain/analysis/plan_analysis.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../common/glass/glass.dart';
import '../run_widgets.dart';
import 'analysis_balance.dart';
import 'analysis_grid.dart';
import 'analysis_parts.dart';
import 'analysis_subject.dart';
import 'analysis_text.dart';
import 'analysis_volume.dart';
import 'analysis_week_strip.dart';

/// A plan checked against the lifter's goal in full: what to look at and
/// how to fix it, the checks on target, and the week laid out: sets per
/// muscle, muscles by day, the body, balance, movements, reps and time.
class PlanAnalysisScreen extends ConsumerStatefulWidget {
  const PlanAnalysisScreen({required this.subject, super.key});

  final AnalysisSubject subject;

  @override
  ConsumerState<PlanAnalysisScreen> createState() => _PlanAnalysisState();
}

class _PlanAnalysisState extends ConsumerState<PlanAnalysisScreen> {
  /// The week on show; the program's first normal week to begin with.
  int? _week;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final exercises = ref.watch(exerciseCatalogueProvider).value;
    final settings = ref.watch(analysisSettingsProvider);
    final check = exercises == null
        ? null
        : checkPlan(widget.subject, exercises, settings);
    return PageScaffold(
      extendBodyBehindAppBar: true,
      appBar: GlassAppBar(title: Text(l10n.anTitle)),
      body: Builder(
        // Below the scaffold: its context knows the room the bars take.
        builder: (context) => check == null
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                key: const Key('analysis_list'),
                padding: const EdgeInsets.fromLTRB(
                  16,
                  4,
                  16,
                  28,
                ).underBars(context),
                children: _sections(AnalysisWords(l10n, check)),
              ),
      ),
    );
  }

  List<Widget> _sections(AnalysisWords words) {
    final check = words.check;
    final l10n = words.l10n;
    if (check.isEmpty) return [_Header(words: words)];
    final index = (_week ?? check.typicalWeek).clamp(0, check.weeks.length - 1);
    final week = check.weeks[index];
    final isSession = check.isSession;
    final manyWeeks = check.program != null && check.weeks.length > 1;
    final weekTag = manyWeeks
        ? TagPill(l10n.anShowingWeek('${week.week.weekNumber ?? index + 1}'))
        : null;
    Widget card(Widget child) => SurfaceCard(child: child);
    return [
      _Header(words: words),
      if (manyWeeks)
        AnalysisSection(
          title: l10n.anSectionWeeks,
          hint: l10n.anWeeksHint,
          child: card(
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AnalysisWeekStrip(
                  volumes: check.program!.volumes,
                  statuses: [
                    for (final w in check.weeks)
                      worstOf(w.summary.statuses.values),
                  ],
                  selected: index,
                  onSelect: (i) => setState(() => _week = i),
                  words: words,
                ),
                const SizedBox(height: 6),
                Text(
                  l10n.anWeeksLegend,
                  style: AppText.caption.copyWith(color: context.c.mu),
                ),
              ],
            ),
          ),
        ),
      ..._findings(words),
      AnalysisSection(
        title: isSession ? l10n.anSectionSessionVolume : l10n.anSectionVolume,
        hint: isSession ? l10n.anSessionVolumeHint : l10n.anVolumeHint,
        trailing: weekTag,
        child: card(VolumeBars(week: week, words: words)),
      ),
      if (!isSession && week.tally.days.length > 1)
        AnalysisSection(
          title: l10n.anSectionGrid,
          hint: l10n.anGridHint,
          trailing: weekTag,
          child: card(
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                MuscleDayGrid(week: week, words: words),
                if (check.subject is! WeekPlanSubject) ...[
                  const SizedBox(height: 10),
                  DayLegend(week: week, words: words),
                ],
              ],
            ),
          ),
        ),
      if (!isSession)
        AnalysisSection(
          title: l10n.anSectionFigure,
          trailing: weekTag,
          child: card(PlannedFigure(week: week, words: words)),
        ),
      if (!isSession)
        AnalysisSection(
          title: l10n.anSectionBalance,
          hint: l10n.anGuidelineNote,
          trailing: weekTag,
          child: card(BalancePairs(week: week, words: words)),
        ),
      AnalysisSection(
        title: l10n.anSectionPatterns,
        trailing: weekTag,
        child: card(PatternList(week: week, words: words)),
      ),
      if (!isSession)
        AnalysisSection(
          title: l10n.anSectionReps,
          trailing: weekTag,
          child: card(RepMixBar(week: week, words: words)),
        ),
      AnalysisSection(
        title: l10n.anSectionTime,
        trailing: weekTag,
        child: card(SessionTimes(week: week, words: words)),
      ),
    ];
  }

  /// What to look at, worst first, and the checks on target.
  List<Widget> _findings(AnalysisWords words) {
    final c = context.c;
    final summary = words.check.summary;
    final issues = summary.issues;
    return [
      if (issues.isNotEmpty)
        AnalysisSection(
          title: words.l10n.anSectionFindings,
          child: SurfaceCard(
            key: const Key('analysis_findings'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, finding) in issues.indexed) ...[
                  if (i > 0) Divider(height: 28, color: c.divider),
                  FindingTile(finding: finding, words: words),
                ],
              ],
            ),
          ),
        ),
      if (summary.onTarget.isNotEmpty)
        AnalysisSection(
          title: words.l10n.anSectionOnTarget,
          child: Wrap(
            key: const Key('analysis_on_target'),
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final kind in summary.onTarget)
                TagPill(
                  words.checkName(kind),
                  color: c.gr,
                  tint: c.grl,
                  icon: Icons.check_rounded,
                ),
            ],
          ),
        ),
    ];
  }
}

/// The counts, who the plan is checked for and, for a session, what it
/// cannot say.
class _Header extends StatelessWidget {
  const _Header({required this.words});

  final AnalysisWords words;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final l10n = words.l10n;
    final check = words.check;
    return SurfaceCard(
      key: const Key('analysis_header'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (check.isEmpty)
            Text(l10n.anEmpty, style: AppText.bodyLg.copyWith(color: c.tx))
          else
            Text(
              check.summary.worst == null
                  ? l10n.anAllOnTarget
                  : words.counts(check.summary),
              style: AppText.cardTitle.copyWith(color: c.tx),
            ),
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(
                child: Text(
                  words.checkedFor,
                  style: AppText.secondary.copyWith(color: c.mu),
                ),
              ),
              TextButton(
                onPressed: () => context.push(trainingProfileRoute),
                child: Text(l10n.anChangeProfile),
              ),
            ],
          ),
          if (check.isSession && !check.isEmpty) ...[
            const SizedBox(height: 4),
            Text(
              l10n.anSessionNote,
              key: const Key('analysis_session_note'),
              style: AppText.bodySm.copyWith(color: c.mu),
            ),
          ],
        ],
      ),
    );
  }
}
