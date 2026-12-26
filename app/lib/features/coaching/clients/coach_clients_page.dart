import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../app/theme.dart';
import '../../../data/coaching/coach_clients_providers.dart';
import '../../../data/coaching/coach_more_providers.dart';
import '../../../domain/coaching/coach_overview.dart';
import '../../../domain/week_plan/calendar_day.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../l10n/plan_texts_delegate.dart';
import '../../common/glass/glass.dart';
import '../../program/run_widgets.dart';
import 'client_summary_card.dart';

/// The coach's clients (docs/adr/0005-coach-features.md): one card each
/// with the week, records and program, then what happened lately. Online;
/// without a connection it says so and keeps what was loaded last.
class CoachClientsPage extends ConsumerWidget {
  const CoachClientsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final loaded = ref.watch(coachOverviewProvider);
    final shown = shownWhileLoading(
      loaded,
      ref.read(coachCacheProvider).overview,
    );
    return PageScaffold(
      extendBodyBehindAppBar: true,
      appBar: GlassAppBar(
        title: Text(l10n.coachClientsTitle),
        actions: const [_InboxButton()],
      ),
      body: Builder(
        // Below the scaffold: its context knows the room the bars take.
        builder: (context) => RefreshIndicator(
          onRefresh: () => ref.refresh(coachOverviewProvider.future),
          child: ListView(
            key: const ValueKey('coach_clients_page'),
            padding: const EdgeInsets.fromLTRB(
              16,
              4,
              16,
              24,
            ).underBars(context),
            children: switch (loaded) {
              _ when shown != null => _content(context, shown),
              AsyncError() => [
                const SizedBox(height: 80),
                LoadFailed(
                  onRetry: () => ref.invalidate(coachOverviewProvider),
                ),
              ],
              _ => const [
                SizedBox(height: 80),
                Center(child: CircularProgressIndicator()),
              ],
            },
          ),
        ),
      ),
    );
  }

  List<Widget> _content(BuildContext context, Loaded<CoachOverview> loaded) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final overview = loaded.value;
    return [
      if (loaded.offline) ...[
        OfflineNote(empty: overview == null),
        const SizedBox(height: 16),
      ],
      if (loaded.refreshing) const RefreshingLine(),
      if (overview != null) ...[
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                key: const ValueKey('coach_invite_open'),
                onPressed: () => context.push(coachInvitesRoute),
                icon: const Icon(Icons.person_add_alt_outlined, size: 18),
                label: Text(l10n.coachInvite),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton.icon(
                key: const ValueKey('coach_give_open'),
                onPressed: overview.clients.isEmpty
                    ? null
                    : () => context.push(coachGiveRoute()),
                icon: const Icon(Icons.send_outlined, size: 18),
                label: Text(l10n.coachGivePlan),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (overview.clients.isEmpty)
          Text(
            l10n.coachClientsEmpty,
            style: AppText.bodySm.copyWith(color: c.mu),
          ),
        for (final summary in overview.clients) ...[
          ClientSummaryCard(
            summary: summary,
            today: overview.today,
            onTap: () => context.push(coachClientRoute(summary.client.userId)),
          ),
          const SizedBox(height: 12),
        ],
        const SizedBox(height: 16),
        Eyebrow(l10n.coachActivity),
        const SizedBox(height: 8),
        if (overview.feed.isEmpty)
          Text(
            l10n.coachActivityEmpty,
            style: AppText.bodySm.copyWith(color: c.mu),
          )
        else
          SurfaceCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Column(
              children: [
                for (final (index, event) in overview.feed.indexed) ...[
                  if (index > 0) Divider(height: 1, color: c.divider),
                  FeedRow(event: event, today: overview.today),
                ],
              ],
            ),
          ),
      ],
    ];
  }
}

/// The notifications, with how many wait unread.
class _InboxButton extends ConsumerWidget {
  const _InboxButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final unread = ref.watch(coachUnreadProvider).value ?? 0;
    return IconButton(
      key: const ValueKey('coach_notifications_open'),
      tooltip: l10n.coachNotifications,
      onPressed: () => context.push(coachNotificationsRoute),
      icon: Badge(
        isLabelVisible: unread > 0,
        label: Text('$unread'),
        child: const Icon(Icons.notifications_none_rounded),
      ),
    );
  }
}

/// "Needs a connection", above what was loaded last (or alone).
class OfflineNote extends StatelessWidget {
  const OfflineNote({required this.empty, super.key});

  final bool empty;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    return SurfaceCard(
      key: const ValueKey('coach_offline'),
      color: c.aml,
      child: Row(
        children: [
          Icon(Icons.cloud_off_rounded, size: 20, color: c.am),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              empty ? l10n.coachOfflineEmpty : l10n.coachOffline,
              style: AppText.bodySm.copyWith(color: c.tx),
            ),
          ),
        ],
      ),
    );
  }
}

/// One event of the feed: a finished workout with its records, or a
/// planned session that passed undone.
class FeedRow extends StatelessWidget {
  const FeedRow({required this.event, required this.today, super.key});

  final FeedEvent event;
  final CalendarDay today;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final missed = event.kind == FeedKind.plannedMissed;
    final skipped = event.kind == FeedKind.daySkipped;
    final day = event.day ?? CalendarDay.of(event.at);
    final records = event.records ?? 0;
    final detail = [
      dayLabel(l10n, day, today),
      if (!missed && records > 0) l10n.coachRecords(records),
    ].join(' · ');
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            switch (event.kind) {
              FeedKind.plannedMissed => Icons.event_busy_outlined,
              FeedKind.daySkipped => Icons.skip_next_rounded,
              FeedKind.workoutFinished => Icons.check_circle_outline,
            },
            size: 20,
            color: switch (event.kind) {
              FeedKind.plannedMissed => c.rd,
              FeedKind.daySkipped => c.mu,
              FeedKind.workoutFinished => c.gr,
            },
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  skipped
                      ? l10n.coachFeedSkipped(
                          event.client.name,
                          event.weekNumber ?? 0,
                          l10n.routineName(event.title ?? ''),
                          event.programName ?? '',
                        )
                      : missed
                      ? l10n.coachFeedMissed(
                          event.client.name,
                          l10n.routineName(
                            event.title ?? l10n.coachFeedMissedSession,
                          ),
                        )
                      : l10n.coachFeedFinished(
                          event.client.name,
                          l10n.routineName(event.title ?? ''),
                        ),
                  style: AppText.bodySm.copyWith(color: c.tx),
                ),
                const SizedBox(height: 2),
                Text(detail, style: AppText.caption.copyWith(color: c.mu)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A thin bar over the last loaded content while a new answer is on its way.
class RefreshingLine extends StatelessWidget {
  const RefreshingLine({super.key});

  @override
  Widget build(BuildContext context) => const Padding(
    key: ValueKey('coach_refreshing'),
    padding: EdgeInsets.only(bottom: 12),
    child: LinearProgressIndicator(minHeight: 2),
  );
}
