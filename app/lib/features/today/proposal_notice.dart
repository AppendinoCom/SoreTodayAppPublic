import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../data/providers.dart';
import '../../domain/week_plan/calendar_day.dart';
import '../../l10n/generated/app_localizations.dart';
import '../week_planner/week_planner.dart';
import '../common/notice/notice.dart';

/// The proposal about today's program day, inside the hero above Start:
/// one sentence, Accept (with an undo) or No thanks. Nothing moves until
/// the lifter accepts.
class ProposalNotice extends ConsumerWidget {
  const ProposalNotice({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final today = CalendarDay.of(ref.watch(clockProvider)());
    final proposal = ref.watch(proposalOnProvider(today));
    if (proposal == null) return const SizedBox.shrink();
    final actions = ref.read(proposalActionsProvider);
    return Container(
      key: ValueKey('pp_${proposal.slot.day.toIso()}'),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
      decoration: BoxDecoration(
        color: c.aml,
        borderRadius: BorderRadius.circular(AppRadii.cardSm),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.swap_horiz_rounded, size: 20, color: c.am),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.ppTitle,
                  style: AppText.cardTitle.copyWith(color: c.tx),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            proposalText(l10n, proposal, today),
            key: const ValueKey('pp_text'),
            style: AppText.bodySm.copyWith(color: c.tx),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              FilledButton(
                key: const ValueKey('pp_accept'),
                style: FilledButton.styleFrom(
                  backgroundColor: c.tx,
                  foregroundColor: c.card,
                  minimumSize: const Size(0, 40),
                ),
                onPressed: () => _accept(context, ref),
                child: Text(l10n.ppAccept),
              ),
              TextButton(
                key: const ValueKey('pp_decline'),
                style: TextButton.styleFrom(
                  foregroundColor: c.tx,
                  minimumSize: const Size(0, 40),
                ),
                onPressed: () => actions.decline(proposal),
                child: Text(l10n.ppDecline),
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
    final today = CalendarDay.of(ref.read(clockProvider)());
    final proposal = ref.read(proposalOnProvider(today));
    if (proposal == null) return;
    final undo = await ref.read(proposalActionsProvider).accept(proposal);
    notices.show(l10n.ppAccepted, action: NoticeAction(onPressed: undo));
  }
}
