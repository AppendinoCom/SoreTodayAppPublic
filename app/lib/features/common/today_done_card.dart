import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../l10n/generated/app_localizations.dart';
import '../cardio/cardio_labels.dart';
import '../common/cardio_text.dart';
import 'day_advice_view.dart';
import 'proposal_day.dart';

/// Today is covered: what today already has, then the day the next
/// suggestion is for and why. Doing more today stays possible through
/// the quiet [actions], never as a suggestion.
class TodayDoneCard extends ConsumerWidget {
  const TodayDoneCard({
    required this.advice,
    required this.actions,
    this.nextWhat,
    this.easyOnly = false,
    super.key,
  });

  final DayAdvice advice;

  /// Text buttons: train again today, see the next one.
  final List<Widget> actions;

  /// The plan's next item, named: `Lower`; `null` without a plan.
  final String? nextWhat;

  /// More cardio today would be easy only: said so.
  final bool easyOnly;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final done = todayDoneOf(ref, l10n);
    final unit = ref.watch(distanceUnitProvider);
    final line = AppText.bodyLg.copyWith(color: c.tx);
    return Container(
      key: ValueKey('today_done_${advice.kind.name}'),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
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
              Icon(Icons.check_circle_rounded, size: 22, color: c.gr),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.tsDoneTitle,
                  style: AppText.cardTitle.copyWith(color: c.tx),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          for (final l in done.lifting)
            Text(l10n.dtSessionLine(l.title, l.minutes), style: line),
          for (final d in done.cardio)
            Text(doneCardioLine(l10n, d, unit), style: line),
          if (easyOnly) ...[
            const SizedBox(height: 4),
            Text(
              l10n.dtEasyOnly,
              key: const ValueKey('today_done_easy_only'),
              style: AppText.secondary.copyWith(color: c.mu),
            ),
          ],
          Divider(height: 22, color: c.divider),
          if (nextWhat case final what?) ...[
            Text(
              l10n.dtNextLifting(what, proposalDayLabel(l10n, advice.day)),
              key: const ValueKey('today_done_next'),
              style: AppText.bodySm.copyWith(
                color: c.tx,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
          ],
          DayAdviceNote(advice),
          Wrap(spacing: 4, children: actions),
        ],
      ),
    );
  }
}

/// A quiet action under [TodayDoneCard].
class QuietAction extends StatelessWidget {
  const QuietAction({
    required this.label,
    required this.icon,
    required this.onPressed,
    super.key,
  });

  final String label;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => TextButton.icon(
    onPressed: onPressed,
    style: TextButton.styleFrom(padding: const EdgeInsets.only(right: 8)),
    icon: Icon(icon, size: 18),
    label: Text(label),
  );
}
