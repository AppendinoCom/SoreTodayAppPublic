import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../data/health/health_providers.dart';
import '../../../domain/health/health_store.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../common/proposal_day.dart' show healthStoreName;
import '../../common/sentence_case.dart';
import '../../common/stats/stats_widgets.dart';
import '../check_in/check_in_sheet.dart';
import '../guide/guide_actions.dart';
import 'day_parts.dart';
import 'day_providers.dart';
import 'first_rows.dart';

/// The hero with no number yet, as a card: an overline, a title, one
/// line, then what follows.
class _HeroFrame extends StatelessWidget {
  const _HeroFrame({
    required this.overline,
    required this.title,
    required this.body,
    required this.children,
    super.key,
  });

  final String overline;
  final String title;
  final String body;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return StatsCard(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(overline, style: AppText.eyebrow.copyWith(color: c.mu)),
          const SizedBox(height: 8),
          Text(title, style: AppText.detailTitle.copyWith(fontSize: 22)),
          const SizedBox(height: 6),
          Text(body, style: AppText.secondary.copyWith(color: c.mu)),
          ...children,
        ],
      ),
    );
  }
}

/// T3, the first day (docs/APP_FOCUS.md 3.4): *Your first morning is
/// tomorrow*, the lines of O7 kept up to date, and *Check in now* while
/// the check-in is on and today's is open (it can log last night).
class FirstMorningHero extends ConsumerWidget {
  const FirstMorningHero({required this.view, super.key});

  final DayHeroView view;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final connected = ref.watch(healthEnabledProvider).value ?? false;
    return _HeroFrame(
      key: const Key('wellness_first_morning'),
      overline: l10n.rdOverline,
      title: l10n.wtFirstTitle,
      body: connected ? l10n.wtFirstBodyWatch : l10n.obReadyBody,
      children: [
        const SizedBox(height: 8),
        const FirstMorningRows(),
        if (view.asksCheckIn) ...[
          const SizedBox(height: 8),
          FilledButton(
            key: const Key('wellness_day_check_in'),
            onPressed: () => showCheckInSheet(context, view.day),
            child: Text(l10n.wtCheckInNow),
          ),
        ],
      ],
    );
  }
}

/// No number for last night yet, on a later day: it fills in when the
/// watch syncs, or with the check-in.
class NoNightHero extends ConsumerWidget {
  const NoNightHero({required this.view, super.key});

  final DayHeroView view;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final connected = ref.watch(healthEnabledProvider).value ?? false;
    return _HeroFrame(
      key: const Key('wellness_no_night'),
      overline: l10n.rdOverline,
      title: l10n.wtNoNightTitle,
      // With the check-in to answer, it is the way to a number: a night
      // without the watch never fills in.
      body: connected && !view.asksCheckIn
          ? l10n.wtNoNightBodyWatch(healthStoreName(l10n))
          : l10n.wtNoNightBodyCheckIn,
      children: [
        if (view.asksCheckIn) ...[
          const SizedBox(height: 14),
          FilledButton(
            key: const Key('wellness_day_check_in'),
            onPressed: () => showCheckInSheet(context, view.day),
            child: Text(l10n.ciCheckIn),
          ),
        ],
      ],
    );
  }
}

/// T5 (3.4): neither a health source nor the check-in. Wellness focus
/// with no input has nothing to show, so it says so and offers both.
class SetupHero extends ConsumerWidget {
  const SetupHero({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final canConnect =
        ref.watch(healthAvailabilityProvider).value ==
        HealthAvailability.available;
    return _HeroFrame(
      key: const Key('wellness_setup'),
      overline: l10n.wtSetupEyebrow.upperIn(context),
      title: l10n.wtSetupTitle,
      body: l10n.wtSetupBody,
      children: [
        const SizedBox(height: 12),
        if (canConnect)
          _Choice(
            key: const Key('wellness_setup_connect'),
            icon: Icons.favorite_rounded,
            color: c.rd,
            tint: c.rdl,
            title: l10n.wtSetupConnect(healthStoreName(l10n)),
            hint: l10n.wtSetupConnectHint,
            onTap: () => connectHealthForWellness(ref),
          ),
        _Choice(
          key: const Key('wellness_setup_check_in'),
          icon: Icons.check_rounded,
          color: c.acd,
          tint: c.acl,
          title: l10n.wtSetupCheckIn,
          hint: l10n.wtSetupCheckInHint,
          onTap: () => ref.read(guideActionsProvider).checkIn(on: true),
        ),
      ],
    );
  }
}

/// Connects the health store (read only in Wellness focus, decision 7)
/// and brings the stored days up to date.
Future<void> connectHealthForWellness(WidgetRef ref) async {
  final sync = ref.read(wellnessSyncProvider);
  if (await ref.read(guideActionsProvider).connect()) await sync.refresh();
}

/// One way to start, as a tappable row.
class _Choice extends StatelessWidget {
  const _Choice({
    required this.icon,
    required this.color,
    required this.tint,
    required this.title,
    required this.hint,
    required this.onTap,
    super.key,
  });

  final IconData icon;
  final Color color;
  final Color tint;
  final String title;
  final String hint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Material(
        color: c.bg,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                DayBadge(icon: icon, color: color, tint: tint),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: AppText.cardTitleSm.copyWith(color: c.tx),
                      ),
                      Text(
                        hint,
                        style: AppText.secondary.copyWith(color: c.mu),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: c.li),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
