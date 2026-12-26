import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../data/health/health_providers.dart';
import '../../../data/prefs_provider.dart';
import '../../../domain/onboarding/onboarding_wellness.dart';
import '../../../l10n/generated/app_localizations.dart';

/// What fills in, and when, kept up to date: the health read, the first
/// check-in and the normal (docs/APP_FOCUS.md 2.3, O7). Onboarding's
/// *You're set* and Today's first morning (T3) show the same three lines.
class FirstMorningRows extends ConsumerWidget {
  const FirstMorningRows({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final health = healthReadState(
      connected: ref.watch(healthEnabledProvider).value ?? false,
      backfilled: ref.watch(wellnessBackfilledProvider).value ?? false,
    );
    final checkIn =
        ref.watch(prefsProvider).value?.wellness.dailyCheckIn ?? false;
    return Column(
      children: [
        _healthRow(l10n, c, health),
        const Divider(height: 1),
        _ReadyRow(
          key: const Key('ob_ready_check_in'),
          icon: Icons.check_rounded,
          title: checkIn ? l10n.obReadyCheckIn : l10n.wgMorningCheckIn,
          hint: checkIn ? l10n.obReadyCheckInHint : l10n.wlRowOff,
          color: checkIn ? c.acd : c.li,
        ),
        const Divider(height: 1),
        _ReadyRow(
          icon: Icons.schedule_rounded,
          title: l10n.obReadyNormal,
          hint: l10n.obReadyNormalHint,
          color: c.acd,
        ),
      ],
    );
  }

  Widget _healthRow(
    AppLocalizations l10n,
    AppPalette c,
    HealthReadState state,
  ) => switch (state) {
    HealthReadState.notConnected => _ReadyRow(
      key: const Key('ob_ready_health'),
      icon: Icons.sync_disabled_rounded,
      title: l10n.obReadyHealth,
      hint: l10n.wgNotConnected,
      color: c.li,
    ),
    HealthReadState.reading => _ReadyRow(
      key: const Key('ob_ready_health'),
      icon: Icons.sync_rounded,
      title: l10n.obReadyReading,
      hint: l10n.obReadyReadingHint,
      color: c.acd,
    ),
    HealthReadState.read => _ReadyRow(
      key: const Key('ob_ready_health'),
      icon: Icons.check_rounded,
      title: l10n.obReadyRead,
      hint: l10n.obReadyReadHint,
      color: c.acd,
    ),
  };
}

/// One line: an icon, what happens and when.
class _ReadyRow extends StatelessWidget {
  const _ReadyRow({
    required this.icon,
    required this.title,
    required this.hint,
    required this.color,
    super.key,
  });

  final IconData icon;
  final String title;
  final String hint;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(title, style: AppText.cardTitleSm.copyWith(color: c.tx)),
                const SizedBox(height: 2),
                Text(hint, style: AppText.secondary.copyWith(color: c.mu)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
