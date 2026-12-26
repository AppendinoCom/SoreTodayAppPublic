import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../app/theme.dart';
import '../../data/providers.dart';
import '../../data/recovery_providers.dart';
import '../../domain/today/today_hero_state.dart';
import '../../domain/today/week_strip.dart';
import '../../domain/week_plan/calendar_day.dart';
import '../../l10n/generated/app_localizations.dart';
import '../program/program.dart';
import 'hero_frame.dart';
import 'hero_up_next.dart';

/// The program or the plan says rest: why rest matters, how each part of
/// the body recovers, and what comes next. No filled button.
class RestHero extends ConsumerWidget {
  const RestHero({required this.state, super.key});

  final HeroRest state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final compact = isCompactHero(context);
    final parts = partRecovery(ref.watch(recoveryProvider));
    final today = CalendarDay.of(ref.watch(clockProvider)());
    return HeroFrame(
      name: state.name,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HeroHeading(
            eyebrow: l10n.thRestEyebrow,
            eyebrowColor: c.mu,
            title: l10n.thRestTitle,
            tile: IconTile(Icons.bedtime_rounded, color: c.pu, tint: c.pul),
          ),
          if (!compact) ...[
            const SizedBox(height: 10),
            Text(l10n.thRestBody, style: AppText.bodySm.copyWith(color: c.mu)),
          ],
          const SizedBox(height: 8),
          for (final part in parts) _PartBar(part: part, today: today),
          if (state.next case final next?) HeroUpNext(next: next),
        ],
      ),
    );
  }
}

/// One part of the body: its name, when it is ready and a bar.
class _PartBar extends StatelessWidget {
  const _PartBar({required this.part, required this.today});

  final PartRecovery part;
  final CalendarDay today;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final ready = part.readyAt;
    final color = ready != null
        ? c.am
        : part.freshness >= 0.97
        ? c.gr
        : c.ac;
    return Padding(
      key: ValueKey('today_rest_${part.part.name}'),
      padding: const EdgeInsets.only(top: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 8,
            children: [
              Text(
                _partName(l10n, part.part),
                style: AppText.bodySm.copyWith(color: c.tx),
              ),
              Text(
                _readyText(l10n, part, today),
                style: AppText.secondary.copyWith(color: c.mu),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ProgressBar(part.freshness, color: color, height: 8),
        ],
      ),
    );
  }
}

String _partName(AppLocalizations l10n, BodyPart part) => switch (part) {
  BodyPart.legs => l10n.thPartLegs,
  BodyPart.push => l10n.thPartPush,
  BodyPart.pull => l10n.thPartPull,
};

/// "fresh", "almost fresh", "ready tomorrow", "ready Saturday".
String _readyText(AppLocalizations l10n, PartRecovery part, CalendarDay today) {
  final ready = part.readyAt;
  if (ready == null) {
    return part.freshness >= 0.97 ? l10n.thReadyFresh : l10n.thReadyAlmost;
  }
  final day = CalendarDay.of(ready);
  return switch (today.daysUntil(day)) {
    <= 0 => l10n.thReadyToday,
    1 => l10n.thReadyTomorrow,
    _ => l10n.thReadyOn(DateFormat.EEEE(l10n.localeName).format(ready)),
  };
}
