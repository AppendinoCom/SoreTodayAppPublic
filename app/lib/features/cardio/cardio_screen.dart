import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../data/cardio_providers.dart';
import '../../data/routine_providers.dart';
import '../../domain/cardio/cardio_modality.dart';
import '../../domain/cardio/cardio_session.dart';
import '../../domain/cardio/cardio_suggestion.dart';
import '../common/day_advice_view.dart';
import '../common/proposal_day.dart';
import '../common/sentence_case.dart';
import '../common/today_done_card.dart';
import '../week_planner/week_planner.dart';
import 'cardio_today_providers.dart';
import 'cardio_today_cards.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/stats/stats_widgets.dart';
import 'cardio_labels.dart';
import 'cardio_log_sheet.dart';
import 'cardio_segments_view.dart';
import 'cardio_settings_sheet.dart';
import 'cardio_week_card.dart';
import 'activity_tiles.dart';
import 'cardio_pick_row.dart';
import '../common/glass/glass.dart';
import '../common/notice/notice.dart';

/// Cardio next to lifting: today's suggested session (or, after cardio
/// today, what was done and the next session), what to do it on, the
/// week's plan and how it goes, and the way to the progress.
class CardioScreen extends ConsumerStatefulWidget {
  const CardioScreen({super.key});

  @override
  ConsumerState<CardioScreen> createState() => _CardioScreenState();
}

class _CardioScreenState extends ConsumerState<CardioScreen> {
  /// Once today is covered, the lifter asked for more today.
  bool _moreToday = false;

  /// Once today is covered, the lifter asked to see the next session.
  bool _showNext = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final suggestion = ref.watch(cardioSuggestionProvider);
    // Starting asks whether a free workout is still open; a provider no
    // one listens to is paused and would never answer.
    ref.watch(openFreeWorkoutProvider);
    return PageScaffold(
      extendBodyBehindAppBar: true,
      appBar: GlassAppBar(
        title: Text(l10n.cardioTitle),
        actions: [
          IconButton(
            key: const Key('cardio_settings'),
            tooltip: l10n.cardioSettingsOpen,
            icon: const Icon(Icons.tune_rounded),
            onPressed: () => showCardioSettingsSheet(context),
          ),
        ],
      ),
      body: Builder(
        // Below the scaffold: its context knows the room the bars take.
        builder: (context) => suggestion == null
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.fromLTRB(
                  16,
                  8,
                  16,
                  32,
                ).underBars(context),
                children: [
                  ..._top(suggestion),
                  const SizedBox(height: 12),
                  const _ActivitiesHead(),
                  const ActivityTiles(),
                  const SizedBox(height: 4),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      key: const Key('cardio_log'),
                      icon: const Icon(Icons.edit_note_rounded),
                      label: Text(l10n.cardioLogSession),
                      onPressed: () => showCardioLogSheet(
                        context,
                        initial:
                            ref.read(cardioPickProvider) ??
                            ref.read(availableCardioProvider).firstOrNull ??
                            CardioModality.outdoorRun,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  CardioWeekCard(progress: suggestion.progress),
                  const SizedBox(height: 12),
                  const _ProgressLink(),
                ],
              ),
      ),
    );
  }

  /// What comes first, by whether cardio is still needed today: the
  /// session in progress; today's suggestion with the day and why; or,
  /// once today is covered, what it has and the next cardio day, with
  /// more today or the next session one quiet tap away.
  List<Widget> _top(CardioSuggestion _) {
    final entry = ref.watch(cardioTodayProvider);
    switch (entry) {
      case CardioContinue(:final workoutId):
        return [CardioContinueCard(workoutId: workoutId)];
      case CardioForToday():
        final today = ref.watch(todayCardioSuggestionProvider);
        return [
          if (today != null)
            CardioSuggestionCard(
              suggestion: today,
              day: entry.day,
              advice: entry.advice,
            ),
        ];
      case CardioForLater():
        return _covered(entry);
    }
  }

  List<Widget> _covered(CardioForLater entry) {
    final l10n = AppLocalizations.of(context);
    final more = ref.watch(moreCardioTodayProvider);
    final next = ref.watch(nextCardioSuggestionProvider);
    final planned = entry.planned;
    final shown = _moreToday ? more : (_showNext ? next : null);
    return [
      TodayDoneCard(
        advice: entry.advice,
        // Its line says a hard session made it so: not on a Readiness day.
        easyOnly: entry.easyOnly && !entry.forReadiness,
        nextWhat: planned == null ? null : plannedTitle(l10n, planned),
        actions: [
          QuietAction(
            key: const Key('cardio_more_today'),
            label: l10n.daAddCardio,
            icon: Icons.add_rounded,
            onPressed: () => setState(() {
              _moreToday = !_moreToday;
              _showNext = false;
            }),
          ),
          QuietAction(
            key: const Key('cardio_see_next'),
            label: l10n.daSeeSession(proposalDayInline(l10n, entry.day)),
            icon: Icons.event_rounded,
            onPressed: () => setState(() {
              _showNext = !_showNext;
              _moreToday = false;
            }),
          ),
        ],
      ),
      if (shown != null) ...[
        const SizedBox(height: 12),
        CardioSuggestionCard(
          suggestion: shown,
          day: _moreToday ? ProposalDay.today(entry.day.today) : entry.day,
        ),
      ],
    ];
  }
}

/// Today's session: what, on what, why, its structure and the start.
class CardioSuggestionCard extends ConsumerWidget {
  const CardioSuggestionCard({
    required this.suggestion,
    required this.day,
    this.advice,
    super.key,
  });

  final CardioSuggestion suggestion;

  /// The day it is for; only today's can be started.
  final ProposalDay day;

  /// Why it is for [day], said under the title; without it only the day.
  final DayAdvice? advice;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final session = suggestion.session;
    return StatsCard(
      key: const Key('cardio_suggestion'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(modalityIcon(session.modality), color: c.ac, size: 22),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  (day.isToday
                          ? l10n.cardioSuggestedToday
                          : l10n.dtNextCardio(proposalDayLabel(l10n, day)))
                      .upperIn(context),
                  style: AppText.eyebrow.copyWith(color: c.mu),
                ),
              ),
              if (suggestion.isOptional) InfoPill(l10n.cardioOptional),
            ],
          ),
          const SizedBox(height: 8),
          switch (advice) {
            final advice? => DayAdviceNote(advice),
            null => ProposalDayPill(day),
          },
          const SizedBox(height: 8),
          Text(
            sessionTitle(l10n, session),
            style: AppText.section.copyWith(color: c.tx),
          ),
          const SizedBox(height: 2),
          Text(
            l10n.cardioMinutes(session.minutes),
            style: AppText.secondary.copyWith(color: c.acd),
          ),
          const SizedBox(height: 6),
          Text(
            reasonText(l10n, suggestion.reason),
            style: AppText.secondary.copyWith(color: c.mu),
          ),
          const SizedBox(height: 10),
          CardioSegmentsView(
            segments: session.segments,
            modality: session.modality,
            isRunWalk: session.type == CardioSessionType.runWalk,
          ),
          const SizedBox(height: 6),
          Text(
            pacesNote(l10n, suggestion.paces, session.modality),
            style: AppText.caption.copyWith(color: c.li),
          ),
          if (day.isToday) ...[
            const SizedBox(height: 4),
            const CardioPickRow(),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                key: const Key('cardio_start'),
                icon: const Icon(Icons.play_arrow_rounded),
                label: Text(l10n.cardioStartSession),
                onPressed: () => _start(context, ref, session),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _start(
    BuildContext context,
    WidgetRef ref,
    CardioSession session,
  ) async {
    final l10n = AppLocalizations.of(context);
    final start = ref.read(startCardioSessionProvider);
    if (start == null) return;
    try {
      final id = await start(session, sessionTitle(l10n, session));
      if (context.mounted) await context.push(workoutRoute(id));
    } on Object {
      if (!context.mounted) return;
      Notices.of(context).error(l10n.cardioStartFailed);
    }
  }
}

/// The heading over the activity tiles.
class _ActivitiesHead extends StatelessWidget {
  const _ActivitiesHead();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.cardioActivitiesTitle,
            style: AppText.detailTitle.copyWith(color: c.tx),
          ),
          Text(
            l10n.cardioActivitiesLine,
            style: AppText.secondary.copyWith(color: c.mu),
          ),
        ],
      ),
    );
  }
}

class _ProgressLink extends StatelessWidget {
  const _ProgressLink();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    return StatsCard(
      key: const Key('cardio_progress_link'),
      onTap: () => context.push(cardioProgressRoute),
      child: Row(
        children: [
          Icon(Icons.show_chart_rounded, color: c.ac),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              l10n.cardioProgressTitle,
              style: AppText.cardTitle.copyWith(color: c.tx),
            ),
          ),
          Icon(Icons.chevron_right_rounded, color: c.li),
        ],
      ),
    );
  }
}
