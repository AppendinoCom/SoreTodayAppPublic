import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../../../domain/run/leftover_behavior.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../common/notice/notice.dart';
import '../plan_text.dart';
import '../run_state.dart';
import 'leftover_providers.dart';
import 'skip_actions.dart';

/// On Today, above the day's card: the week up next began in an earlier
/// calendar week and has days left (ADR 0007). It asks whether to do
/// them or start the next week, without blocking the day; "Later" puts
/// it off until tomorrow. With the setting "Carry on" or "Start the next
/// week" it asks nothing: it does that and says so, once.
class LeftoverCard extends ConsumerStatefulWidget {
  const LeftoverCard({super.key});

  @override
  ConsumerState<LeftoverCard> createState() => _LeftoverCardState();
}

class _LeftoverCardState extends ConsumerState<LeftoverCard> {
  /// The situation acted on by itself already, so a rebuild before the
  /// answer is stored does not act twice.
  String? _handled;

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(leftoverStateProvider);
    if (state == null) return const SizedBox.shrink();
    if (state.prompt != LeftoverPrompt.ask) {
      if (_handled != state.key) {
        _handled = state.key;
        WidgetsBinding.instance.addPostFrameCallback((_) => _act(state));
      }
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: _Question(state: state),
    );
  }

  Future<void> _act(LeftoverState state) async {
    if (!mounted) return;
    final controller = ref.read(runControllerProvider);
    if (state.prompt == LeftoverPrompt.skipRest) {
      await skipWithUndo(
        context,
        ref,
        state.run,
        state.leftover.days,
        auto: true,
      );
      return;
    }
    final l10n = AppLocalizations.of(context);
    final notices = Notices.of(context);
    final first = state.leftover.days.first;
    await controller.answerLeftover(state.key, carryOn: true);
    notices.info(
      l10n.skipNoticeCarriedOn(
        planUnitOf(state.run.run.program),
        state.run.progress.plan(first.weekNumber, first.dayId).name,
        state.leftover.weekNumber,
      ),
    );
  }
}

class _Question extends ConsumerWidget {
  const _Question({required this.state});

  final LeftoverState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final progress = state.run.progress;
    final leftover = state.leftover;
    final days = leftover.days;
    final first = progress.plan(days.first.weekNumber, days.first.dayId).name;
    final names = dayNamesOf(l10n, progress, days);
    final next = leftover.nextWeekDay;
    final unit = planUnitOf(state.run.run.program);
    final controller = ref.read(runControllerProvider);
    return Container(
      key: const ValueKey('today_leftover'),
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
              Icon(Icons.event_repeat_rounded, size: 20, color: c.am),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  days.length == 1
                      ? l10n.skipLeftoverTitleOne(
                          unit,
                          first,
                          leftover.weekNumber,
                        )
                      : l10n.skipLeftoverTitleMany(
                          unit,
                          leftover.weekNumber,
                          days.length,
                        ),
                  style: AppText.cardTitle.copyWith(color: c.tx),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            next == null
                ? l10n.skipLeftoverBodyEnd(names)
                : l10n.skipLeftoverBody(unit, names, next.weekNumber),
            style: AppText.bodySm.copyWith(color: c.tx),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              FilledButton(
                key: const ValueKey('leftover_next_week'),
                style: FilledButton.styleFrom(
                  backgroundColor: c.tx,
                  foregroundColor: c.card,
                  minimumSize: const Size(0, 40),
                ),
                onPressed: () => skipWithUndo(
                  context,
                  ref,
                  state.run,
                  days,
                  carryOnOnUndo: false,
                ),
                child: Text(
                  next == null
                      ? l10n.skipLeftoverFinish
                      : l10n.skipLeftoverStart(unit, next.weekNumber),
                ),
              ),
              OutlinedButton(
                key: const ValueKey('leftover_carry_on'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: c.tx,
                  side: BorderSide(color: c.tx.withValues(alpha: 0.4)),
                  minimumSize: const Size(0, 40),
                ),
                onPressed: () =>
                    controller.answerLeftover(state.key, carryOn: true),
                child: Text(l10n.skipLeftoverDo(first)),
              ),
              TextButton(
                key: const ValueKey('leftover_later'),
                style: TextButton.styleFrom(
                  foregroundColor: c.mu,
                  minimumSize: const Size(0, 40),
                ),
                onPressed: () =>
                    controller.answerLeftover(state.key, carryOn: false),
                child: Text(l10n.skipLeftoverLater),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
