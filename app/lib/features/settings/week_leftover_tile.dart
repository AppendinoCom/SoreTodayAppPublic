import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../domain/run/leftover_behavior.dart';
import '../../l10n/generated/app_localizations.dart';
import '../program/leftover/leftover_providers.dart';
import 'choice_tile.dart';

/// What happens when a program week ends with days left (ADR 0007): ask
/// on Today, carry on with them, or skip them and start the next week.
class WeekLeftoverTile extends ConsumerWidget {
  const WeekLeftoverTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final behavior =
        ref.watch(leftoverSettingsProvider).value?.behavior ??
        LeftoverBehavior.ask;
    return ChoiceTile<LeftoverBehavior>(
      key: const ValueKey('settings_week_leftover'),
      icon: Icons.event_repeat_rounded,
      color: c.pu,
      tint: c.pul,
      title: l10n.settingsWeekLeftover,
      values: LeftoverBehavior.values,
      selected: behavior,
      labelOf: (value) => switch (value) {
        LeftoverBehavior.ask => l10n.settingsWeekLeftoverAsk,
        LeftoverBehavior.carryOn => l10n.settingsWeekLeftoverCarryOn,
        LeftoverBehavior.nextWeek => l10n.settingsWeekLeftoverNextWeek,
      },
      hint: switch (behavior) {
        LeftoverBehavior.ask => l10n.settingsWeekLeftoverAskHint,
        LeftoverBehavior.carryOn => l10n.settingsWeekLeftoverCarryOnHint,
        LeftoverBehavior.nextWeek => l10n.settingsWeekLeftoverNextWeekHint,
      },
      onChanged: (value) => setLeftoverBehavior(ref, value),
    );
  }
}
