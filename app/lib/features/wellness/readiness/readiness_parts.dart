import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../data/prefs_provider.dart';
import '../../../data/wellness/check_in_providers.dart';
import '../../../domain/wellness/readiness.dart';
import '../../../domain/wellness/sleep_score.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../common/stats/stats_widgets.dart';
import '../check_in/check_in_sheet.dart';
import '../sleep/sleep_text.dart';
import 'readiness_providers.dart';

/// *What went into it* (board R1–R4): each part with its weight after the
/// missing ones dropped out, its value against the normal range, its
/// points and what it adds; a missing part with why it is left out; the
/// sum with the warnings and the load penalty.
class ReadinessPartsCard extends ConsumerWidget {
  const ReadinessPartsCard({required this.view, super.key});

  final ReadinessView view;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final readiness = view.readiness!;
    final number = NumberFormat('0.0', l10n.localeName);
    final off = readiness.warnings.total + readiness.loadPenalty;
    return StatsCard(
      key: const Key('readiness_parts'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final kind in ReadinessPartKind.values) ...[
            if (kind != ReadinessPartKind.hrv)
              Divider(height: 24, color: c.divider),
            switch (readiness.part(kind)) {
              final part? => _PartRow(view: view, part: part),
              null => _LeftOut(
                kind: kind,
                reason: _whyLeftOut(context, ref, kind),
              ),
            },
          ],
          Divider(height: 28, color: c.divider),
          Row(
            children: [
              Expanded(
                child: Text(
                  off > 0
                      ? l10n.rdTotalMinus(
                          number.format(readiness.weighted),
                          number.format(off),
                        )
                      : l10n.rdTotalPlain(number.format(readiness.weighted)),
                  style: AppText.bodySm.copyWith(color: c.mu),
                ),
              ),
              Text(
                '= ${readiness.score}',
                key: const Key('readiness_total'),
                style: AppText.cardTitle.copyWith(color: c.tx),
              ),
            ],
          ),
          if (readiness.loadPenalty > 0) ...[
            const SizedBox(height: 6),
            Text(
              l10n.rdPenaltyLine(
                number.format(readiness.loadPenalty),
                (readiness.yesterdayStrain ?? 0).round(),
              ),
              style: AppText.secondary.copyWith(color: c.mu),
            ),
          ],
        ],
      ),
    );
  }

  String _whyLeftOut(
    BuildContext context,
    WidgetRef ref,
    ReadinessPartKind kind,
  ) {
    final l10n = AppLocalizations.of(context);
    final prefs = ref.watch(prefsProvider).value?.wellness;
    return switch (kind) {
      ReadinessPartKind.hrv =>
        view.readiness!.hasHeart ? l10n.rdNoHrvShared : l10n.rdNoHeart,
      ReadinessPartKind.nightHr => l10n.rdNoHeart,
      ReadinessPartKind.sleep => l10n.rdNoSleepScore,
      ReadinessPartKind.body =>
        (prefs?.dailyCheckIn ?? false) ? l10n.rdNoCheckIn : l10n.rdCheckInOff,
    };
  }
}

String partName(AppLocalizations l10n, ReadinessPartKind kind) =>
    switch (kind) {
      ReadinessPartKind.hrv => l10n.rdPartHrv,
      ReadinessPartKind.nightHr => l10n.rdPartNightHr,
      ReadinessPartKind.sleep => l10n.rdPartSleep,
      ReadinessPartKind.body => l10n.rdPartBody,
    };

class _PartRow extends ConsumerWidget {
  const _PartRow({required this.view, required this.part});

  final ReadinessView view;
  final ReadinessPart part;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final readiness = view.readiness!;
    final share = readiness.shareOf(part);
    final adds = part.points * share;
    final color = switch (part.kind) {
      ReadinessPartKind.sleep => c.pu,
      ReadinessPartKind.body => c.bl,
      _ => part.points < 34 ? c.rd : c.ac,
    };
    return Column(
      key: ValueKey('readiness_part_${part.kind.name}'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            // The name and its weight wrap before they push the points out.
            Expanded(
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: partName(l10n, part.kind),
                      style: AppText.cardTitleSm.copyWith(color: c.tx),
                    ),
                    TextSpan(
                      text: '  ${l10n.rdWeight((share * 100).round())}',
                      style: AppText.secondary.copyWith(color: c.mu),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '${part.points.round()}',
              style: AppText.cardTitle.copyWith(color: c.tx),
            ),
            const SizedBox(width: 6),
            Text(l10n.rdPts, style: AppText.secondary.copyWith(color: c.mu)),
          ],
        ),
        const SizedBox(height: 2),
        _ValueLine(view: view, part: part),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: part.points / 100,
            minHeight: 8,
            color: color,
            backgroundColor: c.divider,
          ),
        ),
        const SizedBox(height: 4),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: Text(
            l10n.rdAdds(NumberFormat('0.0', l10n.localeName).format(adds)),
            style: AppText.secondary.copyWith(color: c.mu),
          ),
        ),
      ],
    );
  }
}

/// The value of a part: against the normal range for the heart parts,
/// the Sleep score and band, the check-in's answers with *Change*.
class _ValueLine extends ConsumerWidget {
  const _ValueLine({required this.view, required this.part});

  final ReadinessView view;
  final ReadinessPart part;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final style = AppText.secondary.copyWith(color: c.mu);
    final range = part.baseline?.normalRange;
    final value = part.value;
    final typed = part.source == SignalSource.typed;
    switch (part.kind) {
      case ReadinessPartKind.hrv:
        final kind = typed
            ? l10n.rdTyped
            : (part.baseline?.kind ?? '').toUpperCase();
        return Text(
          l10n.rdHrvValue(
            value!.round(),
            kind,
            range!.low.round(),
            range.high.round(),
          ),
          style: style,
        );
      case ReadinessPartKind.nightHr:
        final line = l10n.rdHrValue(
          value!.round(),
          range!.low.round(),
          range.high.round(),
        );
        return Text(typed ? '$line · ${l10n.rdTyped}' : line, style: style);
      case ReadinessPartKind.sleep:
        final score = value!.round();
        return Text(
          l10n.rdSleepValue(score, sleepBandName(l10n, sleepBandOf(score))),
          style: style,
        );
      case ReadinessPartKind.body:
        final checkIn = ref.watch(checkInOfProvider(view.day));
        if (checkIn == null) return const SizedBox.shrink();
        return Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              l10n.rdBodyValue(
                checkIn.rested,
                checkIn.soreness,
                checkIn.stress,
              ),
              style: style,
            ),
            Text(' · ', style: style),
            InkWell(
              key: const Key('readiness_change_check_in'),
              onTap: () => showCheckInSheet(context, view.day),
              child: Text(
                l10n.rdChange,
                style: style.copyWith(
                  color: c.acd,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        );
    }
  }
}

/// A part that is not there, greyed, with why.
class _LeftOut extends StatelessWidget {
  const _LeftOut({required this.kind, required this.reason});

  final ReadinessPartKind kind;
  final String reason;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    return Row(
      key: ValueKey('readiness_left_out_${kind.name}'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                partName(l10n, kind),
                style: AppText.cardTitleSm.copyWith(color: c.li),
              ),
              Text(reason, style: AppText.secondary.copyWith(color: c.li)),
            ],
          ),
        ),
        Text(l10n.rdLeftOut, style: AppText.secondary.copyWith(color: c.li)),
      ],
    );
  }
}
