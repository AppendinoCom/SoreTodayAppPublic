import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../app/theme.dart';
import '../../../data/body_weight_providers.dart';
import '../../../data/prefs_provider.dart';
import '../../../data/wellness/check_in_providers.dart';
import '../../../domain/body_weight/body_weight.dart';
import '../../../domain/settings/app_prefs.dart';
import '../../../domain/today/wellness_today.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../body_weight/body_weight.dart';
import '../../common/stats/muscle_labels.dart';
import '../../common/stats/stats_widgets.dart';
import '../check_in/check_in_text.dart';
import '../wellness_providers.dart';
import 'day_providers.dart';

/// Body (docs/APP_FOCUS.md 3.2, 5): the check-in's soreness answer, the
/// muscles the recovery model holds as recovering (only with a session in
/// the last seven days) and the latest body weight with *Log weight*.
class BodyDayCard extends ConsumerWidget {
  const BodyDayCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final prefs = ref.watch(prefsProvider).value ?? const AppPrefs();
    final today = ref.watch(wellnessTodayProvider);
    final checkIn = ref.watch(checkInOfProvider(today));
    final soreness = ref.watch(sorenessProvider);
    final recovering =
        soreness != null &&
        recoveringShown(ref.watch(sessionDaysProvider), today);
    final weighIns = ref.watch(weighInsProvider).value ?? const [];
    final last = latestWeighInChange(weighIns, goal: prefs.bodyWeightGoal);
    final rows = <Widget>[
      if (checkIn != null && prefs.wellness.sorenessOnToday)
        _Row(
          key: const Key('wellness_body_soreness'),
          label: l10n.wtSoreness,
          value: answerText(l10n, checkIn.soreness),
          trailing: Text(
            l10n.wtYourCheckIn,
            style: AppText.secondary.copyWith(color: c.mu),
          ),
        ),
      if (recovering)
        _Row(
          key: const Key('wellness_body_recovering'),
          label: l10n.wlRecovering(
            [
              for (final muscle in soreness.muscles)
                muscleLabel(l10n, muscle.muscle),
            ].join(', '),
          ),
          onTap: () => context.push(recoveryRoute),
          trailing: Icon(Icons.chevron_right_rounded, color: c.li),
        ),
      _Row(
        key: const Key('wellness_body_weight'),
        label: l10n.wtBodyWeight,
        value: last == null
            ? l10n.wtNoWeight
            : bodyWeightLabel(l10n, prefs.weightUnit, last.weighIn.kilograms),
        onTap: () => context.push(bodyWeightRoute),
        trailing: TextButton(
          key: const Key('wellness_body_log_weight'),
          onPressed: () => showWeighInSheet(context),
          child: Text(l10n.bodyLog),
        ),
      ),
    ];
    return StatsCard(
      key: const Key('wellness_body'),
      padding: const EdgeInsets.fromLTRB(14, 12, 6, 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.wtBody, style: AppText.cardTitle.copyWith(color: c.tx)),
          const SizedBox(height: 4),
          ...rows,
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.label,
    required this.trailing,
    this.value,
    this.onTap,
    super.key,
  });

  final String label;
  final String? value;
  final Widget trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final value = this.value;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 44),
        child: Row(
          children: [
            Expanded(
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(text: label),
                    if (value != null) ...[
                      const TextSpan(text: '  '),
                      TextSpan(
                        text: value,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ],
                  ],
                ),
                style: AppText.bodySm.copyWith(color: c.tx),
              ),
            ),
            trailing,
          ],
        ),
      ),
    );
  }
}
