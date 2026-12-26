import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../data/health/health_providers.dart';
import '../../data/prefs_provider.dart';
import '../../domain/onboarding/onboarding_flow.dart';
import '../../domain/onboarding/onboarding_wellness.dart';
import '../../domain/settings/app_prefs.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/notice/notice.dart';
import '../common/proposal_day.dart' show healthStoreName;
import '../common/stats/stats_widgets.dart';
import '../wellness/wellness.dart'
    show
        CheckInPage,
        CheckInReminderCard,
        ConnectPage,
        GuideList,
        GuidePageFrame,
        GuideRow,
        goalText;
import 'onboarding_controller.dart';

/// O4: connect Apple Health or Health Connect. In Wellness focus it says
/// what is read and that nothing is written back, and asks for the reads
/// only (docs/APP_FOCUS.md 2.3, decision 7); with Workouts it is the
/// Wellness guide's page.
class ConnectStep extends ConsumerStatefulWidget {
  const ConnectStep({super.key});

  @override
  ConsumerState<ConnectStep> createState() => _ConnectStepState();
}

class _ConnectStepState extends ConsumerState<ConnectStep> {
  var _busy = false;

  @override
  Widget build(BuildContext context) {
    final controller = ref.read(onboardingControllerProvider.notifier);
    final outcome = ref.watch(onboardingControllerProvider).flow.outcome;
    if (outcome != FocusOutcome.wellness) {
      return ConnectPage(
        busy: _busy,
        onConnect: _connect,
        onSkip: controller.next,
      );
    }
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final store = healthStoreName(l10n);
    return GuidePageFrame(
      icon: Icons.favorite_border_rounded,
      iconColor: c.rd,
      iconTint: c.rdl,
      title: l10n.wlConnect(store),
      body: l10n.obConnectWellnessBody,
      primary: l10n.wlConnect(store),
      primaryKey: 'wg_connect',
      onPrimary: _busy ? null : _connect,
      secondary: l10n.obSkip,
      secondaryKey: 'wg_connect_skip',
      onSecondary: _busy ? null : controller.next,
      note: l10n.obConnectNote,
      children: [
        GuideList(
          rows: [
            GuideRow(
              icon: Icons.bedtime_outlined,
              color: c.pu,
              title: l10n.obReadSleep,
              hint: l10n.obReadSleepHint,
            ),
            GuideRow(
              icon: Icons.favorite_border_rounded,
              color: c.rd,
              title: l10n.obReadHeart,
              hint: l10n.obReadHeartHint,
            ),
            GuideRow(
              icon: Icons.directions_walk_rounded,
              color: c.acd,
              title: l10n.obReadActivity,
              hint: l10n.obReadActivityHint,
            ),
            GuideRow(
              icon: Icons.air_rounded,
              color: c.acd,
              title: l10n.obReadBody,
              hint: l10n.obReadBodyHint,
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _connect() async {
    if (_busy) return;
    final l10n = AppLocalizations.of(context);
    final notices = Notices.of(context);
    final denied = l10n.healthDenied(healthStoreName(l10n));
    setState(() => _busy = true);
    try {
      final connected = await ref
          .read(onboardingControllerProvider.notifier)
          .connect();
      if (!connected) notices.error(denied);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
}

/// The check-in reminder switch of O5 (*Remind me at 8:00 AM*, decision
/// 1 of docs/APP_FOCUS.md), off by default, in both paths that reach O5.
List<Widget> checkInReminderRow(BuildContext context) => const [
  SizedBox(height: 12),
  CheckInReminderCard(),
];

/// O5: the morning check-in. In Wellness focus without a health source
/// it is on unless the lifter says *Not now*; skipping the step keeps it
/// on (2.3).
class CheckInStep extends ConsumerWidget {
  const CheckInStep({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final controller = ref.read(onboardingControllerProvider.notifier);
    final outcome = ref.watch(onboardingControllerProvider).flow.outcome;
    // Watched so the default follows the connection made a step before.
    ref.watch(healthEnabledProvider);
    final wellnessFocus = outcome == FocusOutcome.wellness;
    return CheckInPage(
      busy: false,
      body: wellnessFocus ? l10n.obCheckInWellnessBody : null,
      skipLabel: controller.checkInDefault ? l10n.wgNotNow : null,
      onTurnOn: () => controller.checkIn(on: true),
      onSkip: () => controller.checkIn(on: false),
      below: [
        ...checkInReminderRow(context),
        // Workouts + Wellness has no closing page: the guide's last line.
        if (!wellnessFocus) ...[
          const SizedBox(height: 14),
          Text(
            l10n.wgWhere,
            key: const Key('ob_check_in_where'),
            style: AppText.caption.copyWith(color: c.mu),
          ),
        ],
      ],
    );
  }
}

/// O6: the sleep goal, from 6 to 10 hours in 15-minute steps.
class SleepGoalStep extends ConsumerStatefulWidget {
  const SleepGoalStep({super.key});

  @override
  ConsumerState<SleepGoalStep> createState() => _SleepGoalStepState();
}

class _SleepGoalStepState extends ConsumerState<SleepGoalStep> {
  late var _minutes = (ref.read(prefsProvider).value ?? const AppPrefs())
      .wellness
      .sleepGoalMinutes;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    void step({required bool up}) =>
        setState(() => _minutes = steppedSleepGoal(_minutes, up: up));
    return GuidePageFrame(
      title: l10n.obSleepGoalTitle,
      body: l10n.obSleepGoalBody,
      primary: l10n.obContinue,
      primaryKey: 'ob_sleep_goal_continue',
      onPrimary: () =>
          ref.read(onboardingControllerProvider.notifier).sleepGoal(_minutes),
      children: [
        StatsCard(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton.outlined(
                    key: const Key('ob_sleep_goal_less'),
                    tooltip: l10n.obSleepGoalLess,
                    onPressed: () => step(up: false),
                    icon: const Icon(Icons.remove_rounded),
                  ),
                  const SizedBox(width: 24),
                  Flexible(
                    child: FittedBox(
                      child: Text(
                        goalText(l10n, _minutes),
                        key: const Key('ob_sleep_goal_value'),
                        style: AppText.big.copyWith(color: c.tx),
                      ),
                    ),
                  ),
                  const SizedBox(width: 24),
                  IconButton.outlined(
                    key: const Key('ob_sleep_goal_more'),
                    tooltip: l10n.obSleepGoalMore,
                    onPressed: () => step(up: true),
                    icon: const Icon(Icons.add_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                l10n.obSleepGoalSteps,
                style: AppText.caption.copyWith(color: c.mu),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        GuideList(
          rows: [
            GuideRow(
              icon: Icons.bedtime_outlined,
              color: c.pu,
              title: l10n.wlSleepGoal,
              hint: l10n.obSleepGoalNote,
            ),
          ],
        ),
      ],
    );
  }
}
