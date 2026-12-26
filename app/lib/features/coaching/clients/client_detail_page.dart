import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../data/coaching/coach_clients_providers.dart';
import '../../../domain/coaching/coach_overview.dart';
import '../../../domain/week_plan/calendar_day.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../common/glass/glass.dart';
import '../../program/run_widgets.dart';
import 'client_detail_parts.dart';
import 'client_month_card.dart';
import 'client_summary_card.dart';
import 'client_week_card.dart';
import 'coach_clients_page.dart';
import 'coach_note_sheet.dart';
import 'planned_session_sheet.dart';

/// One client as the coach sees them: the summary, the plan, this week or
/// a month with the plan and day notes, recent workouts, the coach's
/// private notes and ending the link. Never the client's health data.
class ClientDetailPage extends ConsumerStatefulWidget {
  const ClientDetailPage({required this.clientId, super.key});

  final String clientId;

  @override
  ConsumerState<ClientDetailPage> createState() => _ClientDetailPageState();
}

class _ClientDetailPageState extends ConsumerState<ClientDetailPage> {
  bool _month = false;

  String get clientId => widget.clientId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final overview = shownWhileLoading(
      ref.watch(coachOverviewProvider),
      ref.read(coachCacheProvider).overview,
    );
    final summary = overview?.value?.client(clientId);
    return PageScaffold(
      extendBodyBehindAppBar: true,
      appBar: GlassAppBar(
        title: Text(summary?.client.name ?? l10n.coachClientsTitle),
      ),
      body: Builder(
        // Below the scaffold: its context knows the room the bars take.
        builder: (context) => ListView(
          key: const ValueKey('client_detail_page'),
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24).underBars(context),
          children: [
            if (overview == null)
              const Padding(
                padding: EdgeInsets.only(top: 80),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (summary == null)
              OfflineNote(empty: overview.offline)
            else
              ..._client(context, overview, summary),
          ],
        ),
      ),
    );
  }

  List<Widget> _client(
    BuildContext context,
    Loaded<CoachOverview> overview,
    ClientSummary summary,
  ) {
    final today = overview.value!.today;
    final query = (clientId: clientId, weekStart: summary.week.start);
    final detail = ref.watch(clientDetailProvider(query));
    final shown = shownWhileLoading(
      detail,
      ref.read(coachCacheProvider).details[clientId],
    );
    return [
      ClientSummaryCard(summary: summary, today: today),
      const SizedBox(height: 12),
      ClientPlanCard(clientId: clientId),
      const SizedBox(height: 20),
      ...switch (detail) {
        _ when shown != null => _detail(context, query, shown, summary, today),
        AsyncError() => [
          LoadFailed(
            onRetry: () => ref.invalidate(clientDetailProvider(query)),
          ),
        ],
        _ => const [Center(child: CircularProgressIndicator())],
      },
      const SizedBox(height: 28),
      EndCoachingButton(client: summary.client),
    ];
  }

  ClientDayActions _actions(
    BuildContext context,
    ClientQuery query,
    ClientSummary summary,
    CalendarDay today, {
    required bool readOnly,
  }) => ClientDayActions(
    onWorkout: (workout) =>
        context.push(coachClientWorkoutRoute(clientId, workout.id)),
    onNote: readOnly
        ? null
        : (day, note) => editDayNote(
            context,
            ref,
            query: query,
            clientName: summary.client.name,
            day: day,
            today: today,
            note: note,
          ),
    onPlan: readOnly
        ? null
        : (day, item) => editPlannedSession(
            context,
            ref,
            clientId: clientId,
            day: day,
            today: today,
            item: item,
          ),
  );

  List<Widget> _detail(
    BuildContext context,
    ClientQuery query,
    Loaded<ClientDetail> loaded,
    ClientSummary summary,
    CalendarDay today,
  ) {
    final l10n = AppLocalizations.of(context);
    final detail = loaded.value;
    final actions = _actions(
      context,
      query,
      summary,
      today,
      readOnly: loaded.readOnly,
    );
    return [
      if (loaded.offline) ...[
        OfflineNote(empty: detail == null),
        const SizedBox(height: 16),
      ],
      if (loaded.refreshing) const RefreshingLine(),
      SegmentedButton<bool>(
        key: const ValueKey('client_calendar_view'),
        showSelectedIcon: false,
        segments: [
          ButtonSegment(value: false, label: Text(l10n.clientThisWeek)),
          ButtonSegment(value: true, label: Text(l10n.clientMonth)),
        ],
        selected: {_month},
        onSelectionChanged: (month) => setState(() => _month = month.first),
      ),
      const SizedBox(height: 12),
      if (_month)
        ClientMonthCard(
          clientId: clientId,
          today: today,
          actions: _actions(context, query, summary, today, readOnly: false),
        )
      else if (detail != null)
        ClientWeekCard(
          days: detail.calendar.week(query.weekStart),
          today: today,
          actions: actions,
        ),
      if (detail != null) ...[
        const SizedBox(height: 24),
        Eyebrow(l10n.clientRecentWorkouts),
        const SizedBox(height: 8),
        RecentWorkoutsCard(
          workouts: detail.calendar.recent(),
          today: today,
          onOpen: actions.onWorkout,
        ),
        const SizedBox(height: 24),
        PrivateNotesSection(
          notes: detail.notes,
          onEdit: loaded.readOnly
              ? null
              : (note) =>
                    editPrivateNote(context, ref, query: query, note: note),
        ),
      ],
    ];
  }
}
