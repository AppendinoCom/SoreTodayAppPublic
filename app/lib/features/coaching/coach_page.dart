import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../data/account/plan_manager_providers.dart';
import '../../data/coaching/day_note_providers.dart';
import '../../data/providers.dart';
import '../../domain/coaching/plan_manager.dart';
import '../../domain/week_plan/calendar_day.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/glass/glass.dart';
import '../common/notice/notice.dart';
import '../program/run_widgets.dart';
import '../settings/account/account_sheets.dart';
import 'day_note_card.dart';

/// The lifter's coach: who it is and since when, the coach's note for
/// today, and ending the link. Shown while a coach manages the plan.
class CoachPage extends ConsumerWidget {
  const CoachPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final coach = ref.watch(planManagerProvider).value;
    final today = CalendarDay.of(ref.watch(clockProvider)());
    final notes = ref.watch(dayNotesOfDayProvider(today));
    return PageScaffold(
      extendBodyBehindAppBar: true,
      appBar: GlassAppBar(title: Text(l10n.coachPageTitle)),
      body: Builder(
        // Below the scaffold: its context knows the room the bars take.
        builder: (context) => ListView(
          key: const ValueKey('coach_page'),
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24).underBars(context),
          children: [
            if (coach != null) _CoachCard(coach: coach),
            const SizedBox(height: 20),
            Eyebrow(l10n.coachTodayNote),
            const SizedBox(height: 8),
            if (notes.isEmpty)
              Text(
                l10n.coachNoNoteToday,
                style: AppText.bodySm.copyWith(color: c.mu),
              )
            else
              for (final note in notes) ...[
                DayNoteCard(note: note),
                const SizedBox(height: 12),
              ],
            if (coach?.relationshipId != null) ...[
              const SizedBox(height: 28),
              OutlinedButton(
                key: const ValueKey('coach_end'),
                style: OutlinedButton.styleFrom(foregroundColor: c.rd),
                onPressed: () => _end(context, ref, coach!),
                child: Text(l10n.coachEnd),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _end(
    BuildContext context,
    WidgetRef ref,
    PlanManager coach,
  ) async {
    final l10n = AppLocalizations.of(context);
    final notices = Notices.of(context);
    final navigator = Navigator.of(context);
    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      useRootNavigator: true,
      useSafeArea: true,
      builder: (context) => AccountSheet(
        title: l10n.coachEndTitle(coach.name),
        body: l10n.coachEndBody,
        children: [
          FilledButton(
            key: const ValueKey('coach_end_confirm'),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.coachEnd),
          ),
          const SizedBox(height: 4),
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.settingsDataConfirmCancel),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    final api = ref.read(coachApiProvider);
    try {
      await api!.endLink(coach.relationshipId!);
    } on Object {
      notices.show(l10n.coachEndFailed);
      return;
    }
    await ref.read(planManagerProvider.notifier).refresh();
    notices.show(l10n.coachEnded);
    if (navigator.canPop()) navigator.pop();
  }
}

class _CoachCard extends StatelessWidget {
  const _CoachCard({required this.coach});

  final PlanManager coach;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final since = coach.since;
    return SurfaceCard(
      child: Row(
        children: [
          IconTile(
            Icons.supervisor_account_outlined,
            color: c.acd,
            tint: c.acl,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  coach.name,
                  style: AppText.cardTitle.copyWith(color: c.tx),
                ),
                if (since != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    l10n.coachSince(
                      DateFormat.yMMMd(l10n.localeName).format(since.toLocal()),
                    ),
                    style: AppText.secondary.copyWith(color: c.mu),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
