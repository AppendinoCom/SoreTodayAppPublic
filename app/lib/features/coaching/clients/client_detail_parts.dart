import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../app/theme.dart';
import '../../../data/coaching/coach_clients_providers.dart';
import '../../../data/coaching/coach_more_providers.dart';
import '../../../domain/coaching/client_calendar.dart';
import '../../../domain/coaching/coach_overview.dart';
import '../../../domain/week_plan/calendar_day.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../l10n/plan_texts_delegate.dart';
import '../../settings/account/account_sheets.dart';
import 'client_summary_card.dart';
import '../../program/run_widgets.dart';
import 'coach_change.dart';

/// The client's finished workouts, newest first; each opens read only.
class RecentWorkoutsCard extends StatelessWidget {
  const RecentWorkoutsCard({
    required this.workouts,
    required this.today,
    required this.onOpen,
    super.key,
  });

  final List<ClientWorkout> workouts;
  final CalendarDay today;
  final void Function(ClientWorkout workout) onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    if (workouts.isEmpty) {
      return Text(
        l10n.clientNoRecentWorkouts,
        style: AppText.bodySm.copyWith(color: c.mu),
      );
    }
    return SurfaceCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Column(
        children: [
          for (final (index, workout) in workouts.indexed) ...[
            if (index > 0) Divider(height: 1, color: c.divider),
            InkWell(
              key: ValueKey('client_recent_${workout.id}'),
              onTap: () => onOpen(workout),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.routineName(workout.title),
                        style: AppText.bodySm.copyWith(color: c.tx),
                      ),
                    ),
                    Text(
                      dayLabel(l10n, workout.day, today),
                      style: AppText.caption.copyWith(color: c.mu),
                    ),
                    Icon(Icons.chevron_right_rounded, size: 18, color: c.li),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// What the client trains from, in a line, opening the client's plan; and
/// giving the client a plan of the coach's own.
class ClientPlanCard extends ConsumerWidget {
  const ClientPlanCard({required this.clientId, super.key});

  final String clientId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final plan = ref.watch(clientPlanProvider(clientId)).value?.value;
    final following = plan?.following;
    final line = plan == null
        ? l10n.clientPlanLoading
        : l10n.clientPlanCounts(plan.programs.length, plan.routines.length);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SurfaceCard(
          key: const ValueKey('client_plan_card'),
          onTap: () => context.push(coachClientPlanRoute(clientId)),
          child: Row(
            children: [
              IconTile(Icons.event_note_outlined, color: c.acd, tint: c.acl),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      following == null
                          ? l10n.clientPlanTitle
                          : l10n.clientFollowing(following.name),
                      style: AppText.cardTitle.copyWith(color: c.tx),
                    ),
                    const SizedBox(height: 2),
                    Text(line, style: AppText.secondary.copyWith(color: c.mu)),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: c.li),
            ],
          ),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          key: const ValueKey('client_give_plan'),
          onPressed: () => context.push(coachGiveRoute(clientId)),
          icon: const Icon(Icons.send_outlined, size: 18),
          label: Text(l10n.coachGivePlan),
        ),
      ],
    );
  }
}

/// Ends the coaching link with a client, after asking.
class EndCoachingButton extends ConsumerWidget {
  const EndCoachingButton({required this.client, super.key});

  final CoachedClient client;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    return OutlinedButton(
      key: const ValueKey('client_end'),
      style: OutlinedButton.styleFrom(foregroundColor: c.rd),
      onPressed: client.relationshipId == null
          ? null
          : () => _end(context, ref),
      child: Text(l10n.clientEnd),
    );
  }

  Future<void> _end(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final router = GoRouter.of(context);
    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      useRootNavigator: true,
      useSafeArea: true,
      builder: (sheet) => AccountSheet(
        title: l10n.clientEndTitle(client.name),
        body: l10n.clientEndBody,
        children: [
          FilledButton(
            key: const ValueKey('client_end_confirm'),
            style: FilledButton.styleFrom(backgroundColor: sheet.c.rd),
            onPressed: () => Navigator.of(sheet).pop(true),
            child: Text(l10n.clientEnd),
          ),
          const SizedBox(height: 4),
          TextButton(
            onPressed: () => Navigator.of(sheet).pop(false),
            child: Text(l10n.settingsDataConfirmCancel),
          ),
        ],
      ),
    );
    final api = ref.read(coachPeopleApiProvider);
    if (confirmed != true || api == null || !context.mounted) return;
    final ended = await runCoachChange(
      context,
      () => api.end(client.relationshipId!),
      done: l10n.clientEnded(client.name),
    );
    if (!ended) return;
    ref.invalidate(coachOverviewProvider);
    if (router.canPop()) router.pop();
  }
}

/// The coach's own notes about the client, newest first; only the coach
/// sees them.
class PrivateNotesSection extends StatelessWidget {
  const PrivateNotesSection({
    super.key,
    required this.notes,
    required this.onEdit,
  });

  final List<PrivateNote> notes;

  /// Opens the editor: a new note when given `null`; offline, no editing.
  final void Function(PrivateNote? note)? onEdit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final edit = onEdit;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Eyebrow(l10n.clientPrivateNotes),
        const SizedBox(height: 2),
        Text(
          l10n.clientPrivateNotesHint,
          style: AppText.caption.copyWith(color: c.mu),
        ),
        const SizedBox(height: 8),
        if (notes.isEmpty)
          Text(
            l10n.clientNoPrivateNotes,
            style: AppText.bodySm.copyWith(color: c.mu),
          ),
        for (final note in notes) ...[
          SurfaceCard(
            key: ValueKey('private_note_${note.id}'),
            onTap: edit == null ? null : () => edit(note),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(note.body, style: AppText.bodySm.copyWith(color: c.tx)),
                const SizedBox(height: 4),
                Text(
                  DateFormat.yMMMd(l10n.localeName)
                      .format(note.updatedAt.toLocal()),
                  style: AppText.caption.copyWith(color: c.mu),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
        ],
        if (edit != null) ...[
          const SizedBox(height: 4),
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton.icon(
              key: const ValueKey('private_note_add'),
              onPressed: () => edit(null),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: Text(l10n.clientAddPrivateNote),
            ),
          ),
        ],
      ],
    );
  }
}
