import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/day_advice_view.dart';
import '../program/program.dart';
import 'day_summary_view.dart';
import 'hero_frame.dart';
import 'hero_in_progress.dart';
import 'hero_open_day.dart';
import 'something_else_sheet.dart';
import 'today_hero_provider.dart';
import 'today_text.dart';

/// What follows the card at the top of Today, quieter than its one main
/// action: the way to do something else, to train on a rest day or to
/// end the workout, the routines of an open day, the advice of a day done.
class TodayBelowHero extends ConsumerWidget {
  const TodayBelowHero({required this.state, super.key});

  final TodayHeroState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return switch (state) {
      HeroPlanned(:final main) => _WithDone(
        QuietLink(
          key: const ValueKey('today_something_else'),
          label: l10n.thDoSomethingElse,
          onPressed: () => showSomethingElse(
            context,
            ref,
            plannedName: upcomingName(l10n, main),
            skippable: main.position != null,
          ),
        ),
      ),
      HeroRest() => QuietLink(
        key: const ValueKey('today_train_anyway'),
        label: l10n.thTrainAnyway,
        onPressed: () => showSomethingElse(context, ref),
      ),
      HeroInProgress(:final session) => _WithDone(
        QuietLink(
          key: const ValueKey('today_end_workout'),
          label: l10n.thEndWorkout,
          isMuted: true,
          onPressed: () =>
              endWorkoutInProgress(context, ref, session.workoutId),
        ),
      ),
      HeroNothingPlanned() => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 16),
          const TodayRoutines(),
          QuietLink(
            key: const ValueKey('today_start_empty'),
            label: l10n.thStartEmpty,
            onPressed: () => startFreeWorkout(context, ref),
          ),
        ],
      ),
      HeroDone() => const _DoneAdvice(),
      _ => const SizedBox.shrink(),
    };
  }
}

/// [link] under the card, then what today already has done, summed up
/// ([DaySummaryCard]): the plan left to do stays first.
class _WithDone extends StatelessWidget {
  const _WithDone(this.link);

  final Widget link;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [link, const DaySummaryCard()],
  );
}

/// One line on a day done: when to lift next and why.
class _DoneAdvice extends ConsumerWidget {
  const _DoneAdvice();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entry = ref.watch(smartEntryProvider);
    if (entry is! SmartForLater) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final done = todayDoneOf(ref, l10n);
    final why = adviceWhyText(
      l10n,
      entry.advice,
      liftedWhat: done.lifting.firstOrNull?.title ?? '',
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 12, 4, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.lightbulb_outline_rounded, size: 18, color: c.mu),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              why,
              key: const ValueKey('today_done_advice'),
              style: AppText.secondary.copyWith(color: c.mu),
            ),
          ),
        ],
      ),
    );
  }
}
