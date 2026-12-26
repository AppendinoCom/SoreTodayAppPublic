import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../app/theme.dart';
import '../../../data/health/health_providers.dart';
import '../../../data/prefs_provider.dart';
import '../../../domain/settings/app_prefs.dart';
import '../../../domain/settings/focus_switch.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../shell/workout_in_progress_bar.dart';
import 'focus_cards.dart';
import 'focus_dialogs.dart';

/// The focus sheet (docs/APP_FOCUS.md P2): the two focuses with the
/// current one marked and *Switch*, active only once something changed.
Future<void> showFocusSheet(BuildContext context) => showModalBottomSheet<void>(
  context: context,
  useRootNavigator: true,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (context) => const _FocusSheet(),
);

class _FocusSheet extends ConsumerStatefulWidget {
  const _FocusSheet();

  @override
  ConsumerState<_FocusSheet> createState() => _FocusSheetState();
}

class _FocusSheetState extends ConsumerState<_FocusSheet> {
  /// The choice the app was in when the sheet opened.
  late final FocusChoice _from;
  late FocusChoice _choice;
  var _busy = false;

  @override
  void initState() {
    super.initState();
    final prefs = ref.read(prefsProvider).value ?? const AppPrefs();
    _from = FocusChoice.current(
      focus: prefs.focus,
      wellnessEnabled: prefs.wellness.enabled,
    );
    _choice = _from;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    // Kept up to date while the sheet is open, for the refusal (P5).
    ref.watch(workoutInProgressIdProvider);
    final changed = _choice.differsFrom(_from);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
        child: Column(
          key: const Key('focus_sheet'),
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.fcRow, style: AppText.cardTitle.copyWith(color: c.tx)),
            const SizedBox(height: 4),
            Text(
              l10n.fcSheetBody,
              style: AppText.secondary.copyWith(color: c.mu),
            ),
            const SizedBox(height: 14),
            _workoutsCard(),
            const SizedBox(height: 12),
            WellnessFocusCard(
              selected: _choice.focus == AppFocus.wellness,
              current: _from.focus == AppFocus.wellness,
              onTap: () => _pick(AppFocus.wellness),
            ),
            const SizedBox(height: 16),
            FilledButton(
              key: const Key('focus_switch'),
              onPressed: changed && !_busy ? _switch : null,
              child: Text(l10n.fcSwitch),
            ),
          ],
        ),
      ),
    );
  }

  Widget _workoutsCard() => WorkoutsFocusCard(
    selected: _choice.focus == AppFocus.workouts,
    current: _from.focus == AppFocus.workouts,
    wellness: _choice.wellness,
    // Back from Wellness focus the switch keeps the tab (P4).
    keepWording: _from.focus == AppFocus.wellness,
    onTap: () => _pick(AppFocus.workouts),
    onWellness: (on) =>
        setState(() => _choice = _choice.copyWith(wellness: on)),
  );

  void _pick(AppFocus focus) =>
      setState(() => _choice = _choice.copyWith(focus: focus));

  Future<void> _switch() async {
    final running = await ref.read(workoutInProgressIdProvider.future);
    if (!mounted) return;
    final step = focusSwitchStep(
      from: _from,
      to: _choice,
      workoutInProgress: running != null,
    );
    switch (step) {
      case FocusSwitchStep.unchanged:
        return;
      case FocusSwitchStep.refused:
        return _refuse(running!);
      case FocusSwitchStep.confirm:
        if (!await confirmWellnessFocus(context)) return;
        await _apply();
      case FocusSwitchStep.apply:
        await _apply();
    }
  }

  /// Says why not, and opens the workout when asked.
  Future<void> _refuse(String workoutId) async {
    final router = GoRouter.of(context);
    final navigator = Navigator.of(context);
    if (!await refuseWhileWorkoutRuns(context)) return;
    navigator.pop();
    await router.push(workoutRoute(workoutId));
  }

  Future<void> _apply() async {
    setState(() => _busy = true);
    final navigator = Navigator.of(context);
    final sync = ref.read(wellnessSyncProvider);
    await ref.read(prefsProvider.notifier).setAll(focusSwitchWrites(_choice));
    navigator.pop();
    // Wellness just came on: its stored days catch up now, as with the
    // master switch.
    if (focusSwitchTurnsWellnessOn(_from, _choice)) unawaited(sync.refresh());
  }
}
