import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../app/theme.dart';
import '../../../data/account/plan_manager_providers.dart';
import '../../../data/coaching/coach_clients_providers.dart';
import '../../../data/coaching/coach_more_providers.dart';
import '../../../domain/coaching/coach_people.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../l10n/plan_texts_delegate.dart';
import '../../common/glass/glass.dart';
import '../../program/run_widgets.dart';
import 'coach_change.dart';
import 'coach_clients_page.dart';

/// The coach's notifications (requests, new clients, finished and missed
/// workouts), with the requests that wait: a coach's request to this
/// lifter to accept or decline, and the coach's own to withdraw.
class CoachNotificationsPage extends ConsumerWidget {
  const CoachNotificationsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final loaded = ref.watch(coachInboxProvider);
    final shown = shownWhileLoading(
      loaded,
      ref.read(coachCacheProvider).get<CoachInbox>('inbox'),
    );
    final unread = shown?.value?.notifications.unread ?? 0;
    return PageScaffold(
      extendBodyBehindAppBar: true,
      appBar: GlassAppBar(
        title: Text(l10n.coachNotifications),
        actions: [
          if (unread > 0 && !(shown?.readOnly ?? true))
            TextButton(
              key: const ValueKey('coach_read_all'),
              onPressed: () => _read(context, ref, null),
              child: Text(l10n.coachReadAll),
            ),
        ],
      ),
      body: Builder(
        builder: (context) => RefreshIndicator(
          onRefresh: () => ref.refresh(coachInboxProvider.future),
          child: ListView(
            key: const ValueKey('coach_notifications_page'),
            padding: const EdgeInsets.fromLTRB(
              16,
              4,
              16,
              24,
            ).underBars(context),
            children: switch (loaded) {
              _ when shown != null => _content(context, ref, shown),
              AsyncError() => [
                const SizedBox(height: 80),
                LoadFailed(onRetry: () => ref.invalidate(coachInboxProvider)),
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

  List<Widget> _content(
    BuildContext context,
    WidgetRef ref,
    Loaded<CoachInbox> loaded,
  ) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final inbox = loaded.value;
    final editable = !loaded.readOnly;
    return [
      if (loaded.offline) ...[
        OfflineNote(empty: inbox == null),
        const SizedBox(height: 16),
      ],
      if (loaded.refreshing) const RefreshingLine(),
      if (inbox != null) ...[
        if (inbox.incoming.isNotEmpty) ...[
          Eyebrow(l10n.coachRequestsIncoming),
          const SizedBox(height: 8),
          for (final link in inbox.incoming) ...[
            _RequestCard(
              text: l10n.coachRequestFrom(link.coach.name),
              actions: editable
                  ? [
                      (
                        'coach_decline_${link.id}',
                        l10n.coachDecline,
                        () => _answer(context, ref, link, accept: false),
                      ),
                      (
                        'coach_accept_${link.id}',
                        l10n.coachAccept,
                        () => _answer(context, ref, link, accept: true),
                      ),
                    ]
                  : const [],
            ),
            const SizedBox(height: 8),
          ],
          const SizedBox(height: 16),
        ],
        if (inbox.sent.isNotEmpty) ...[
          Eyebrow(l10n.coachRequestsSent),
          const SizedBox(height: 8),
          for (final link in inbox.sent) ...[
            _RequestCard(
              text: l10n.coachRequestTo(link.client.name),
              actions: editable
                  ? [
                      (
                        'coach_withdraw_${link.id}',
                        l10n.coachWithdraw,
                        () => _withdraw(context, ref, link),
                      ),
                    ]
                  : const [],
            ),
            const SizedBox(height: 8),
          ],
          const SizedBox(height: 16),
        ],
        Eyebrow(l10n.coachNotifications),
        const SizedBox(height: 8),
        if (inbox.notifications.items.isEmpty)
          Text(
            l10n.coachNotificationsEmpty,
            style: AppText.bodySm.copyWith(color: c.mu),
          )
        else
          SurfaceCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Column(
              children: [
                for (final (index, item)
                    in inbox.notifications.items.indexed) ...[
                  if (index > 0) Divider(height: 1, color: c.divider),
                  _NotificationRow(
                    item: item,
                    onTap: () => _open(context, ref, item, editable: editable),
                  ),
                ],
              ],
            ),
          ),
      ],
    ];
  }

  Future<void> _read(
    BuildContext context,
    WidgetRef ref,
    List<String>? ids,
  ) async {
    final api = ref.read(coachPeopleApiProvider);
    if (api == null) return;
    if (await runCoachChange(context, () => api.markRead(ids: ids))) {
      ref.invalidate(coachInboxProvider);
    }
  }

  /// Marks [item] read and opens what it is about: the client or the
  /// workout.
  void _open(
    BuildContext context,
    WidgetRef ref,
    CoachNotification item, {
    required bool editable,
  }) {
    if (item.unread && editable) _read(context, ref, [item.id]);
    final clientId = item.clientId;
    if (clientId == null) return;
    final workoutId = item.workoutId;
    final known =
        ref.read(coachCacheProvider).overview?.client(clientId) != null;
    if (item.kind == CoachNotificationKind.workoutFinished &&
        workoutId != null) {
      context.push(coachClientWorkoutRoute(clientId, workoutId));
    } else if (known) {
      context.push(coachClientRoute(clientId));
    }
  }

  Future<void> _answer(
    BuildContext context,
    WidgetRef ref,
    CoachRelationship link, {
    required bool accept,
  }) async {
    final l10n = AppLocalizations.of(context);
    final api = ref.read(coachPeopleApiProvider);
    if (api == null) return;
    final done = await runCoachChange(
      context,
      () => accept ? api.accept(link.id) : api.decline(link.id),
      done: accept ? l10n.coachAccepted : l10n.coachDeclined,
    );
    if (!done) return;
    ref.invalidate(coachInboxProvider);
    if (accept) await ref.read(planManagerProvider.notifier).refresh();
  }

  Future<void> _withdraw(
    BuildContext context,
    WidgetRef ref,
    CoachRelationship link,
  ) async {
    final l10n = AppLocalizations.of(context);
    final api = ref.read(coachPeopleApiProvider);
    if (api == null) return;
    if (await runCoachChange(
      context,
      () => api.end(link.id),
      done: l10n.coachWithdrawn,
    )) {
      ref.invalidate(coachInboxProvider);
    }
  }
}

class _RequestCard extends StatelessWidget {
  const _RequestCard({required this.text, required this.actions});

  final String text;
  final List<(String, String, VoidCallback)> actions;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(text, style: AppText.bodySm.copyWith(color: c.tx)),
          if (actions.isNotEmpty) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                for (final (index, (key, label, onPressed)) in actions.indexed)
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(left: index == 0 ? 0 : 8),
                      child: index == actions.length - 1 && actions.length > 1
                          ? FilledButton(
                              key: ValueKey(key),
                              onPressed: onPressed,
                              child: Text(label),
                            )
                          : OutlinedButton(
                              key: ValueKey(key),
                              onPressed: onPressed,
                              child: Text(label),
                            ),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _NotificationRow extends StatelessWidget {
  const _NotificationRow({required this.item, required this.onTap});

  final CoachNotification item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    return InkWell(
      key: ValueKey('coach_notification_${item.id}'),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 6, right: 10),
              child: Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: item.unread ? c.ac : Colors.transparent,
                ),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    notificationText(l10n, item),
                    style: AppText.bodySm.copyWith(
                      color: item.unread ? c.tx : c.mu,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    notificationWhen(l10n, item),
                    style: AppText.caption.copyWith(color: c.mu),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The sentence of a notification.
String notificationText(AppLocalizations l10n, CoachNotification item) {
  final who = item.who.isEmpty ? l10n.coachSomeone : item.who;
  return switch (item.kind) {
    CoachNotificationKind.coachRequest => l10n.coachNoteRequest(who),
    CoachNotificationKind.clientJoined => l10n.coachNoteJoined(who),
    CoachNotificationKind.requestDeclined => l10n.coachNoteDeclined(who),
    CoachNotificationKind.coachEnded => l10n.coachNoteCoachEnded(who),
    CoachNotificationKind.clientLeft => l10n.coachNoteLeft(who),
    CoachNotificationKind.workoutFinished =>
      item.records > 0
          ? l10n.coachNoteFinishedRecords(
              who,
              l10n.routineName(item.title ?? l10n.coachNoteAWorkout),
              item.records,
            )
          : l10n.coachNoteFinished(
              who,
              l10n.routineName(item.title ?? l10n.coachNoteAWorkout),
            ),
    CoachNotificationKind.plannedMissed => l10n.coachFeedMissed(
      who,
      l10n.routineName(item.title ?? l10n.coachFeedMissedSession),
    ),
    CoachNotificationKind.other => l10n.coachNoteOther,
  };
}

/// The line under a notification: the day a missed session was planned
/// for (its notice is made at the end of that day in UTC, the next
/// morning east of it), else when it came.
String notificationWhen(AppLocalizations l10n, CoachNotification item) {
  final day = item.day;
  if (item.kind == CoachNotificationKind.plannedMissed && day != null) {
    return l10n.coachPlannedOn(
      DateFormat.MMMEd(l10n.localeName)
          .format(DateTime(day.year, day.month, day.day)),
    );
  }
  return DateFormat.MMMEd(l10n.localeName)
      .add_Hm()
      .format(item.createdAt.toLocal());
}
