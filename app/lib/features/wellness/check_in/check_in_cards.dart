import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../data/wellness/check_in_providers.dart';
import '../../../domain/week_plan/calendar_day.dart';
import '../../../domain/wellness/check_in.dart';
import '../../../domain/wellness/check_in_prompt.dart';
import '../../../domain/wellness/stress_line.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../common/stats/stats_widgets.dart';
import '../energy/energy_providers.dart';
import '../energy/stress_line_chart.dart';
import '../wellness_providers.dart';
import '../readiness/readiness_providers.dart';
import 'check_in_providers.dart';
import 'check_in_sheet.dart';
import 'check_in_text.dart';
import '../wellness_text.dart';

/// The check-in card on Today (board C1·0): *How do you feel this
/// morning?* with *Check in* and *Not today*, while today's check-in is
/// unanswered. Gone once answered.
class TodayCheckInCard extends ConsumerWidget {
  const TodayCheckInCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(todayCheckInCardProvider) != CheckInCard.ask) {
      return const SizedBox.shrink();
    }
    // A number the watch gave carries *Check in* under it (§3.3).
    if (ref.watch(todayReadinessProvider) != null) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: CheckInAskCard(
        key: const Key('today_check_in'),
        day: ref.watch(wellnessTodayProvider),
        isToday: true,
      ),
    );
  }
}

/// The check-in on the Wellness tab for the day it shows: the card that
/// asks (C4), or the answers with *Change*.
class TabCheckInCard extends ConsumerWidget {
  const TabCheckInCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final day = ref.watch(wellnessShownDayProvider);
    final isToday = day == ref.watch(wellnessTodayProvider);
    return switch (ref.watch(tabCheckInCardProvider)) {
      CheckInCard.none => const SizedBox.shrink(),
      CheckInCard.ask => CheckInAskCard(
        key: const Key('wellness_check_in'),
        day: day,
        isToday: isToday,
      ),
      CheckInCard.answers => CheckInAnswersCard(
        checkIn: ref.watch(checkInOfProvider(day))!,
        isToday: isToday,
        stress: ref.watch(stressLineProvider(day)),
      ),
    };
  }
}

/// *How do you feel this morning?* and its two buttons; for a past day
/// *Add check-in* and *Leave empty*.
class CheckInAskCard extends ConsumerWidget {
  const CheckInAskCard({required this.day, required this.isToday, super.key});

  final CalendarDay day;
  final bool isToday;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final night = ref.watch(checkInQuestionsProvider(day)).night;
    final weekday = DateFormat.EEEE(l10n.localeName).format(day.at(12, 0));
    return StatsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  isToday ? l10n.ciOverline : l10n.ciPastOverline,
                  style: AppText.eyebrow.copyWith(color: c.acd),
                ),
              ),
              // With the night asked too, there are more than three.
              if (!night)
                Text(
                  l10n.ciThreeQuestions,
                  style: AppText.secondary.copyWith(color: c.mu),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            isToday ? l10n.ciQuestion : l10n.ciPastQuestion(weekday),
            style: AppText.cardTitle.copyWith(color: c.tx),
          ),
          const SizedBox(height: 4),
          Text(
            night ? l10n.ciBodyNight : l10n.ciBody,
            style: AppText.bodySm.copyWith(color: c.mu),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                flex: 3,
                child: FilledButton(
                  key: const Key('check_in_open'),
                  onPressed: () => showCheckInSheet(context, day),
                  child: Text(isToday ? l10n.ciCheckIn : l10n.ciAdd),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 2,
                child: TextButton(
                  key: const Key('check_in_skip'),
                  onPressed: () => ref.read(checkInActionsProvider).skip(day),
                  child: Text(isToday ? l10n.ciNotToday : l10n.ciLeaveEmpty),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// The answers of a day with *Change*, which opens the same sheet, and
/// the 14-day stress line under them.
class CheckInAnswersCard extends StatelessWidget {
  const CheckInAnswersCard({
    required this.checkIn,
    required this.isToday,
    this.stress,
    super.key,
  });

  final CheckIn checkIn;
  final bool isToday;

  /// The stress answers of the 14 days that end on the check-in's day
  /// (§7.1).
  final StressLine? stress;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final lines = [?_night(context, l10n), ?_typed(l10n)];
    return StatsCard(
      key: const Key('wellness_check_in_answers'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  isToday ? l10n.ciAnswersTitle : l10n.ciPastAnswersTitle,
                  style: AppText.cardTitle.copyWith(color: c.tx),
                ),
              ),
              TextButton(
                key: const Key('check_in_change'),
                onPressed: () => showCheckInSheet(context, checkIn.day),
                style: TextButton.styleFrom(
                  minimumSize: const Size(0, 32),
                  visualDensity: VisualDensity.compact,
                ),
                child: Text(l10n.ciChange),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              _Answer(label: l10n.ciSoreness, value: checkIn.soreness),
              const SizedBox(width: 8),
              _Answer(label: l10n.ciRested, value: checkIn.rested),
              const SizedBox(width: 8),
              _Answer(label: l10n.ciStress, value: checkIn.stress),
            ],
          ),
          for (final line in lines) ...[
            const SizedBox(height: 10),
            Text(line, style: AppText.secondary.copyWith(color: c.mu)),
          ],
          if (stress case final stress? when stress.answered > 0) ...[
            const SizedBox(height: 14),
            StressLineSection(line: stress, isToday: isToday),
          ],
        ],
      ),
    );
  }

  String? _night(BuildContext context, AppLocalizations l10n) {
    final length = checkIn.nightLength;
    if (length == null) return null;
    final night = l10n.ciNightLine(
      clockTimeText(context, l10n, checkIn.bedtime),
      clockTimeText(context, l10n, checkIn.wakeTime),
      durationText(l10n, length),
    );
    final quality = checkIn.sleepQuality;
    return quality == null
        ? night
        : '$night · ${l10n.ciQualityLine(answerText(l10n, quality))}';
  }

  String? _typed(AppLocalizations l10n) {
    final hr = checkIn.restingHr;
    final hrv = checkIn.hrv;
    final parts = [
      if (hr != null) l10n.ciTypedHr(hr),
      if (hrv != null) l10n.ciTypedHrv(hrv.round()),
    ];
    return parts.isEmpty ? null : parts.join(' · ');
  }
}

/// One answer: its question and `2 of 5`.
class _Answer extends StatelessWidget {
  const _Answer({required this.label, required this.value});

  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
        decoration: BoxDecoration(
          color: c.seg,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Semantics(
          label: '$label ${answerText(l10n, value)}',
          excludeSemantics: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: AppText.caption.copyWith(color: c.mu)),
              Text.rich(
                TextSpan(
                  text: '$value',
                  style: AppText.section.copyWith(color: c.tx),
                  children: [
                    TextSpan(
                      text: l10n.ciOfFiveSuffix,
                      style: AppText.caption.copyWith(color: c.mu),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
