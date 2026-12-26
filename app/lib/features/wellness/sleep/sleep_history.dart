import 'dart:math' as math;

import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../app/theme.dart';
import '../../../domain/week_plan/calendar_day.dart';
import '../../../domain/wellness/sleep_day.dart';
import '../../../domain/wellness/sleep_rules.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../common/stats/stats_widgets.dart';
import '../wellness_text.dart';
import 'sleep_text.dart';

/// How many nights the history chart shows.
const sleepHistoryNights = 14;

/// The last 14 nights' time asleep against the goal, oldest on the left,
/// the day looked at darkest. A night without data has no bar.
class NightsChart extends StatelessWidget {
  const NightsChart({
    required this.inputs,
    required this.day,
    required this.isToday,
    super.key,
  });

  final SleepInputs inputs;
  final CalendarDay day;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final days = [
      for (var i = sleepHistoryNights - 1; i >= 0; i--) day.addDays(-i),
    ];
    final asleep = [for (final d in days) inputs.nightOf(d)?.asleepMinutes];
    final top = math.max(
      inputs.goal * 1.25,
      asleep.whereType<int>().fold(0, math.max).toDouble(),
    );
    String short(CalendarDay d) =>
        DateFormat.MMMd(l10n.localeName).format(d.at(12, 0));
    final label = AppText.caption.copyWith(color: c.mu);
    return StatsCard(
      key: const Key('sleep_nights_chart'),
      child: Column(
        children: [
          SizedBox(
            height: 110,
            child: CustomPaint(
              size: Size.infinite,
              painter: _BarsPainter(
                values: asleep,
                top: top,
                goal: inputs.goal.toDouble(),
                bar: c.pul,
                last: c.pu,
                line: c.mu,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Text(short(days.first), style: label),
              const Spacer(),
              Text(short(days[days.length ~/ 2]), style: label),
              const Spacer(),
              Text(isToday ? l10n.slToday : short(day), style: label),
            ],
          ),
        ],
      ),
    );
  }
}

class _BarsPainter extends CustomPainter {
  _BarsPainter({
    required this.values,
    required this.top,
    required this.goal,
    required this.bar,
    required this.last,
    required this.line,
  });

  final List<int?> values;
  final double top;
  final double goal;
  final Color bar;
  final Color last;
  final Color line;

  @override
  void paint(Canvas canvas, Size size) {
    final slot = size.width / values.length;
    for (var i = 0; i < values.length; i++) {
      final value = values[i];
      if (value == null) continue;
      final h = size.height * value / top;
      canvas.drawRRect(
        RRect.fromLTRBR(
          slot * i + slot * 0.18,
          size.height - h,
          slot * (i + 1) - slot * 0.18,
          size.height,
          const Radius.circular(3),
        ),
        Paint()..color = i == values.length - 1 ? last : bar,
      );
    }
    final y = size.height * (1 - goal / top);
    final dash = Paint()
      ..color = line
      ..strokeWidth = 1.2;
    for (var x = 0.0; x < size.width; x += 7) {
      canvas.drawLine(
        Offset(x, y),
        Offset(math.min(x + 4, size.width), y),
        dash,
      );
    }
  }

  @override
  bool shouldRepaint(_BarsPainter old) =>
      old.values != values || old.top != top || old.goal != goal;
}

/// The sleep bank (§2.3): the debt or surplus, and each of the last seven
/// nights against the goal, newest on the right, fainter as it counts less.
class SleepBankCard extends StatelessWidget {
  const SleepBankCard({required this.bank, super.key});

  final SleepBank bank;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final balance = bank.balance.round();
    final headline = balance < 0
        ? l10n.slBankShort(durationText(l10n, -balance))
        : balance > 0
        ? l10n.slBankAhead(durationText(l10n, balance))
        : l10n.slBankEven;
    final nights = bank.nights.reversed.toList();
    const weights = SleepRules.bankWeights;
    final most = nights.whereType<double>().fold(30.0, (a, b) {
      return math.max(a, b.abs());
    });
    return StatsCard(
      key: const Key('sleep_bank'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(headline, style: AppText.cardTitle.copyWith(color: c.tx)),
          const SizedBox(height: 12),
          SizedBox(
            height: 64,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < nights.length; i++)
                  Expanded(
                    child: Opacity(
                      opacity: 0.35 + 0.65 * weights[nights.length - 1 - i],
                      child: _BankBar(value: nights[i], most: most),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              for (final night in nights)
                Expanded(
                  child: Text(
                    night == null ? '–' : _signed(night.round()),
                    textAlign: TextAlign.center,
                    style: AppText.caption.copyWith(color: c.mu),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            l10n.slBankCaption,
            style: AppText.caption.copyWith(color: c.mu),
          ),
        ],
      ),
    );
  }

  static String _signed(int value) => value == 0
      ? '±0'
      : value > 0
      ? '+$value'
      : '−${-value}';
}

class _BankBar extends StatelessWidget {
  const _BankBar({required this.value, required this.most});

  final double? value;
  final double most;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final value = this.value;
    return LayoutBuilder(
      builder: (context, box) {
        final half = box.maxHeight / 2;
        final h = value == null
            ? 0.0
            : math.max(2.0, half * value.abs() / most);
        return Stack(
          children: [
            Positioned(
              left: 0,
              right: 0,
              top: half,
              child: Container(height: 1, color: c.mu.withValues(alpha: 0.5)),
            ),
            if (value != null)
              Positioned(
                left: 8,
                right: 8,
                top: value >= 0 ? half - h : half,
                height: h,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: value >= 0 ? c.pu : c.am,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Sleep needed for the night after the day (§2.2) and its three parts,
/// with a way to the sleep goal.
class SleepNeededCard extends StatelessWidget {
  const SleepNeededCard({required this.needed, super.key});

  final SleepNeeded needed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    String plus(double minutes) => l10n.slPlus(minutesText(l10n, minutes));
    Widget row(String name, String? note, String value) => Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Row(
        children: [
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(text: name),
                  if (note != null)
                    TextSpan(
                      text: '  $note',
                      style: AppText.caption.copyWith(color: c.mu),
                    ),
                ],
              ),
              style: AppText.bodySm.copyWith(color: c.tx),
            ),
          ),
          Text(value, style: AppText.bodySm.copyWith(color: c.tx)),
        ],
      ),
    );
    return StatsCard(
      key: const Key('sleep_needed'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            durationText(l10n, needed.minutes),
            style: AppText.screenTitle.copyWith(color: c.tx),
          ),
          row(l10n.slYourGoal, null, minutesText(l10n, needed.goal)),
          row(
            l10n.slForTraining,
            l10n.slPoints(needed.loadPoints.round()),
            plus(needed.strainExtra),
          ),
          row(
            l10n.slPayingBack,
            l10n.slQuarterOf(minutesText(l10n, needed.debt)),
            plus(needed.debtExtra),
          ),
          const SizedBox(height: 8),
          TextButton(
            key: const Key('sleep_change_goal'),
            style: TextButton.styleFrom(padding: EdgeInsets.zero),
            onPressed: () => context.go(wellnessSettingsRoute),
            child: Text(l10n.slChangeGoal),
          ),
        ],
      ),
    );
  }
}
