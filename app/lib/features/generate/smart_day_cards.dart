import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/proposal_day.dart';

/// A workout is in progress: the way back into it instead of a proposal.
class SmartContinueCard extends StatelessWidget {
  const SmartContinueCard({required this.workoutId, super.key});

  final String workoutId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    return _DayCard(
      key: const ValueKey('gen_continue'),
      icon: Icons.play_arrow_rounded,
      title: l10n.rtWorkoutInProgress,
      lines: [Text(l10n.dtInProgressBody, style: _body(c))],
      action: FilledButton(
        key: const ValueKey('gen_continue_button'),
        onPressed: () => context.push(workoutRoute(workoutId)),
        child: Text(l10n.rtContinueWorkout),
      ),
    );
  }
}

/// A second session today, with the way back to the next lifting day.
class SmartAgainCard extends StatelessWidget {
  const SmartAgainCard({required this.next, required this.onBack, super.key});

  final ProposalDay next;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    return _DayCard(
      key: const ValueKey('gen_again'),
      icon: Icons.replay_rounded,
      title: l10n.dtAgainTitle,
      lines: [Text(l10n.dtAgainBody, style: _body(c))],
      action: TextButton(
        key: const ValueKey('gen_back_to_next'),
        onPressed: onBack,
        child: Text(l10n.dtBackToNext(proposalDayLabel(l10n, next))),
      ),
    );
  }
}

TextStyle _body(AppPalette c) => AppText.bodySm.copyWith(color: c.mu);

class _DayCard extends StatelessWidget {
  const _DayCard({
    required this.icon,
    required this.title,
    required this.lines,
    required this.action,
    super.key,
  });

  final IconData icon;
  final String title;
  final List<Widget> lines;
  final Widget action;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
        decoration: BoxDecoration(
          color: c.card,
          borderRadius: BorderRadius.circular(AppRadii.cardSm),
          border: Border.all(color: c.bd),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 20, color: c.acd),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: AppText.cardTitle.copyWith(color: c.tx),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            ...lines,
            const SizedBox(height: 4),
            Align(alignment: Alignment.centerLeft, child: action),
          ],
        ),
      ),
    );
  }
}
