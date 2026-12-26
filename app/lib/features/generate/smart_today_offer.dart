import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../data/recovery_providers.dart';
import '../../data/routine_providers.dart';
import '../../l10n/generated/app_localizations.dart';
import '../program/program.dart';
import 'generate_controller.dart';
import 'smart_labels.dart';
import 'smart_start.dart';
import '../common/notice/notice.dart';

/// Today's Smart workout offered on a day with nothing planned: what it
/// is about, how long, why, and Start. A tap on its title opens the Smart
/// workout screen with the same proposal to change it.
class SmartTodayOffer extends ConsumerStatefulWidget {
  const SmartTodayOffer({super.key});

  @override
  ConsumerState<SmartTodayOffer> createState() => _SmartTodayOfferState();
}

class _SmartTodayOfferState extends ConsumerState<SmartTodayOffer> {
  bool _starting = false;

  Future<void> _start(GenerateState state, StartGeneratedWorkout start) async {
    if (_starting) return;
    setState(() => _starting = true);
    final l10n = AppLocalizations.of(context);
    final notices = Notices.of(context);
    try {
      final id = await startSmartWorkout(context, ref, state, start);
      if (id != null && mounted) await context.push(workoutRoute(id));
    } on Object {
      notices.error(l10n.genStartFailed);
    } finally {
      if (mounted) setState(() => _starting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final state = ref.watch(generateProvider);
    // Starting asks whether a free workout is still open; a provider no
    // one listens to is paused and would never answer.
    ref.watch(openFreeWorkoutProvider);
    final start = ref.watch(startGeneratedWorkoutProvider);
    return Container(
      key: const ValueKey('today_smart'),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      decoration: BoxDecoration(
        color: c.acl,
        borderRadius: BorderRadius.circular(AppRadii.cardSm),
      ),
      child: state == null
          ? const SizedBox(
              height: 96,
              child: Center(child: CircularProgressIndicator()),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Icon(Icons.auto_awesome_rounded, size: 18, color: c.acd),
                    const SizedBox(width: 8),
                    Expanded(child: Eyebrow(l10n.smartTitle, color: c.acd)),
                  ],
                ),
                const SizedBox(height: 8),
                InkWell(
                  key: const ValueKey('today_smart_adjust'),
                  onTap: () => context.push(generateRoute),
                  borderRadius: BorderRadius.circular(AppRadii.option),
                  child: Text(
                    l10n.thSmartAbout(
                      sessionTitle(l10n, state.workout),
                      state.workout.estimatedMinutes,
                    ),
                    style: AppText.cardTitle.copyWith(color: c.tx),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  sessionWhy(l10n, state.choice, state.workout),
                  style: AppText.secondary.copyWith(color: c.mu),
                ),
                if (start != null) ...[
                  const SizedBox(height: 14),
                  FilledButton.icon(
                    key: const ValueKey('today_smart_start'),
                    onPressed: state.workout.picks.isEmpty || _starting
                        ? null
                        : () => _start(state, start),
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: Text(l10n.thStartSmart, textAlign: TextAlign.center),
                  ),
                ],
              ],
            ),
    );
  }
}
