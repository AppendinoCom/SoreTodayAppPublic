import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../data/providers.dart';
import '../../domain/week_plan/calendar_day.dart';
import '../../domain/week_planner/planned_session.dart';
import '../../domain/week_planner/program_proposals.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../l10n/plan_texts_delegate.dart';
import '../common/sentence_case.dart';
import '../program/program.dart';
import 'activity_text.dart';
import 'planner_text.dart';
import 'proposal_providers.dart';
import '../common/notice/notice.dart';

/// The words of [proposal] on [today]: `Swap Tuesday Lower with Thursday
/// Upper: keeps 48 hours before your ride free.`
String proposalText(
  AppLocalizations l10n,
  ProgramProposal proposal,
  CalendarDay today,
) {
  final slot = proposal.slot;
  final day = plannerWeekdayLong(l10n, slot.day);
  final what = _what(l10n, proposal.activity);
  final when = _when(l10n, today, proposal.activity.day);
  return switch (proposal.kind) {
    ProposalKind.swap => switch (proposal.other) {
      final other? => l10n.ppSwap(
        day,
        l10n.routineName(slot.title),
        plannerWeekdayLong(l10n, proposal.swapWith!),
        l10n.routineName(other.title),
        what,
      ),
      null => l10n.ppMove(
        day,
        l10n.routineName(slot.title),
        plannerWeekdayLong(l10n, proposal.swapWith!),
        what,
      ),
    },
    ProposalKind.milder => switch (proposal.part) {
      ProtectedPart.legs => l10n.ppMilderLegs(
        day,
        l10n.routineName(slot.title),
        what,
        when,
      ),
      ProtectedPart.upper => l10n.ppMilderUpper(
        day,
        l10n.routineName(slot.title),
        what,
        when,
      ),
    },
    ProposalKind.taper => l10n.ppTaper(
      day,
      l10n.routineName(slot.title),
      ((1 - proposal.share) * 100).round(),
      what,
      when,
    ),
  };
}

/// `ride`, `rowing machine`, or a sport's own name.
String _what(AppLocalizations l10n, PlannedSession activity) =>
    activity.title ?? l10n.inSentence(activityWhat(l10n, activity));

/// `today`, `tomorrow`, `on Wednesday`, `in 10 days`.
String _when(AppLocalizations l10n, CalendarDay today, CalendarDay day) =>
    switch (today.daysUntil(day)) {
      0 => l10n.ppWhenToday,
      1 => l10n.ppWhenTomorrow,
      final n when n <= 6 => l10n.ppWhenOn(plannerWeekdayLong(l10n, day)),
      final n => l10n.ppWhenIn(n),
    };

/// One proposal about the program with its reason, to accept (with an
/// undo) or decline for good. Nothing moves until the lifter accepts.
class ProposalCard extends ConsumerWidget {
  const ProposalCard({required this.proposal, this.onDone, super.key});

  final ProgramProposal proposal;

  /// Called after either answer, e.g. to close a sheet it is in.
  final VoidCallback? onDone;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final today = CalendarDay.of(ref.watch(clockProvider)());
    final actions = ref.read(proposalActionsProvider);
    return SurfaceCard(
      key: ValueKey('pp_${proposal.slot.day.toIso()}'),
      color: c.acl,
      borderColor: c.ac.withValues(alpha: 0.4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.ppTitle, style: AppText.eyebrow.copyWith(color: c.acd)),
          const SizedBox(height: 6),
          Text(
            proposalText(l10n, proposal, today),
            key: const ValueKey('pp_text'),
            style: AppText.bodySm.copyWith(color: c.tx),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  key: const ValueKey('pp_decline'),
                  onPressed: () async {
                    onDone?.call();
                    await actions.decline(proposal);
                  },
                  child: Text(l10n.ppDecline),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  key: const ValueKey('pp_accept'),
                  onPressed: () => _accept(context, ref),
                  child: Text(l10n.ppAccept),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _accept(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final notices = Notices.of(context);
    onDone?.call();
    final undo = await ref.read(proposalActionsProvider).accept(proposal);
    notices.show(l10n.ppAccepted, action: NoticeAction(onPressed: undo));
  }
}

/// Right after the lifter planned [activityId]: the first proposal it
/// raises, in a sheet; nothing when it raises none. The plans are read
/// again for a moment, as they change on their own after a save.
Future<void> offerProposalFor(BuildContext context, String activityId) async {
  final container = ProviderScope.containerOf(context);
  ProgramProposal? found;
  for (var i = 0; i < 10 && found == null; i++) {
    await Future<void>.delayed(const Duration(milliseconds: 100));
    for (final p in container.read(programProposalsProvider)) {
      if (p.activity.id == activityId || p.activity.seriesId == activityId) {
        found = p;
        break;
      }
    }
  }
  final proposal = found;
  if (proposal == null || !context.mounted) return;
  await showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (sheet) => Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: ProposalCard(
        proposal: proposal,
        onDone: () => Navigator.of(sheet).pop(),
      ),
    ),
  );
}
