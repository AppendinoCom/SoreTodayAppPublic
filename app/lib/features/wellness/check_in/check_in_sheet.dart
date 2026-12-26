import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../data/providers.dart';
import '../../../data/wellness/check_in_providers.dart';
import '../../../domain/week_plan/calendar_day.dart';
import '../../../domain/wellness/check_in.dart';
import '../../../domain/wellness/check_in_rules.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../wellness_text.dart';
import 'check_in_draft.dart';
import 'check_in_heart.dart';
import 'check_in_providers.dart';
import 'check_in_text.dart';
import 'check_in_widgets.dart';

/// Opens the check-in of [day] in a sheet (docs/WELLNESS.md §6.2): new, or
/// the stored answers to change.
Future<void> showCheckInSheet(BuildContext context, CalendarDay day) =>
    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: (context) => CheckInSheet(day: day),
    );

/// The questions: the night when the health store has none, then
/// soreness, rested and stress, then the optional typed heart values.
/// *Save* is active once the three are answered and all is in range.
class CheckInSheet extends ConsumerStatefulWidget {
  const CheckInSheet({required this.day, super.key});

  final CalendarDay day;

  @override
  ConsumerState<CheckInSheet> createState() => _CheckInSheetState();
}

class _CheckInSheetState extends ConsumerState<CheckInSheet> {
  late final CheckIn? _stored = ref.read(checkInOfProvider(widget.day));
  late var _draft = _stored == null
      ? CheckInDraft(day: widget.day)
      : CheckInDraft.of(_stored);

  void _set(CheckInDraft draft) => setState(() => _draft = draft);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final questions = ref.watch(checkInQuestionsProvider(widget.day));
    final now = ref.watch(clockProvider)();
    final isToday = widget.day == CalendarDay.of(now);
    // A night already logged stays to change, whatever the store says.
    final night = questions.night || _draft.bedtime != null;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: SingleChildScrollView(
          key: const Key('check_in_sheet'),
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _header(l10n, c, isToday),
              const SizedBox(height: 16),
              if (night) ...[
                _NightQuestions(draft: _draft, onChanged: _set),
                const Divider(height: 28),
              ],
              ..._feelings(l10n),
              if (questions.restingHr || questions.hrv) ...[
                const SizedBox(height: 16),
                CheckInHeart(
                  draft: _draft,
                  askHr: questions.restingHr || _draft.restingHr.isNotEmpty,
                  askHrv: questions.hrv || _draft.hrv.isNotEmpty,
                  onChanged: _set,
                ),
              ],
              const SizedBox(height: 20),
              FilledButton(
                key: const Key('check_in_save'),
                onPressed: _draft.canSave(now) ? _save : null,
                child: Text(l10n.ciSave),
              ),
              if (isToday && _stored == null) ...[
                const SizedBox(height: 8),
                Text(
                  l10n.ciChangeAnyTime,
                  textAlign: TextAlign.center,
                  style: AppText.caption.copyWith(color: c.mu),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _header(AppLocalizations l10n, AppPalette c, bool isToday) {
    final stored = _stored;
    final changing = stored != null;
    final right = changing
        ? l10n.ciAnsweredAt(clockText(context, stored.answeredAt))
        : DateFormat.MMMEd(l10n.localeName).format(widget.day.at(12, 0));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Expanded(
              child: Text(
                changing && isToday ? l10n.ciTodayTitle : l10n.ciSheetTitle,
                style: AppText.section.copyWith(color: c.tx),
              ),
            ),
            Text(right, style: AppText.secondary.copyWith(color: c.mu)),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          changing ? l10n.ciChangeAnyTime : l10n.ciQuestion,
          style: AppText.bodySm.copyWith(color: c.mu),
        ),
      ],
    );
  }

  List<Widget> _feelings(AppLocalizations l10n) => [
    RatingRow(
      id: 'soreness',
      label: l10n.ciSoreness,
      low: l10n.ciSorenessLow,
      high: l10n.ciSorenessHigh,
      value: _draft.soreness,
      onChanged: (v) => _set(_draft.copyWith(soreness: v)),
    ),
    const SizedBox(height: 14),
    RatingRow(
      id: 'rested',
      label: l10n.ciRested,
      hint: l10n.ciRestedQuestion,
      low: l10n.ciRestedLow,
      high: l10n.ciRestedHigh,
      value: _draft.rested,
      onChanged: (v) => _set(_draft.copyWith(rested: v)),
    ),
    const SizedBox(height: 14),
    RatingRow(
      id: 'stress',
      label: l10n.ciStress,
      low: l10n.ciStressLow,
      high: l10n.ciStressHigh,
      value: _draft.stress,
      onChanged: (v) => _set(_draft.copyWith(stress: v)),
    ),
  ];

  Future<void> _save() async {
    final checkIn = _draft.toCheckIn(ref.read(clockProvider)());
    if (checkIn == null) return;
    final navigator = Navigator.of(context);
    if (nightNeedsConfirming(checkIn) && !await _confirm(checkIn)) return;
    await ref.read(checkInActionsProvider).save(checkIn);
    if (mounted) navigator.pop();
  }

  /// *Is that right?* for a night under an hour or over 14.
  Future<bool> _confirm(CheckIn checkIn) async {
    final l10n = AppLocalizations.of(context);
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.ciConfirmTitle),
        content: Text(confirmNightText(l10n, context, checkIn)),
        actions: [
          TextButton(
            key: const Key('check_in_confirm_change'),
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.ciChange),
          ),
          TextButton(
            key: const Key('check_in_confirm_save'),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.ciConfirmSave),
          ),
        ],
      ),
    );
    return sure ?? false;
  }
}

/// Last night: bedtime, wake time, the time between, and how well.
class _NightQuestions extends StatelessWidget {
  const _NightQuestions({required this.draft, required this.onChanged});

  final CheckInDraft draft;
  final ValueChanged<CheckInDraft> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final length = draft.nightLength;
    final odd = length != null && nightLengthNeedsConfirming(length);
    final any = draft.bedtime != null || draft.wakeTime != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.ciLastNight,
                style: AppText.cardTitleSm.copyWith(color: c.tx),
              ),
            ),
            if (any)
              TextButton(
                key: const Key('check_in_clear_night'),
                onPressed: () => onChanged(draft.withoutNight()),
                style: TextButton.styleFrom(
                  minimumSize: const Size(0, 32),
                  visualDensity: VisualDensity.compact,
                ),
                child: Text(l10n.ciClear),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: NightTimeField(
                key: const Key('check_in_bedtime'),
                label: l10n.ciBedtime,
                text: clockTimeText(context, l10n, draft.bedtime),
                onTap: () => _pick(context, bedtime: true),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: NightTimeField(
                key: const Key('check_in_wake'),
                label: l10n.ciWakeTime,
                text: clockTimeText(context, l10n, draft.wakeTime),
                warn: odd,
                onTap: () => _pick(context, bedtime: false),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          length == null
              ? l10n.ciNightHint
              : l10n.ciInBed(durationText(l10n, length)),
          key: const Key('check_in_night_length'),
          style: AppText.secondary.copyWith(color: c.mu),
        ),
        if (length != null) ...[
          const SizedBox(height: 14),
          RatingRow(
            id: 'quality',
            label: l10n.ciSleepQuality,
            low: l10n.ciQualityLow,
            high: l10n.ciQualityHigh,
            value: draft.sleepQuality,
            onChanged: (v) => onChanged(draft.copyWith(sleepQuality: v)),
          ),
        ],
      ],
    );
  }

  Future<void> _pick(BuildContext context, {required bool bedtime}) async {
    final current = bedtime ? draft.bedtime : draft.wakeTime;
    final start = current ?? (bedtime ? defaultBedtime : defaultWakeTime);
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: start.hour, minute: start.minute),
    );
    if (picked == null) return;
    final time = ClockTime(picked.hour, picked.minute);
    onChanged(
      bedtime ? draft.copyWith(bedtime: time) : draft.copyWith(wakeTime: time),
    );
  }
}

/// Where the clock starts when a time is first set.
const defaultBedtime = ClockTime(23, 0);
const defaultWakeTime = ClockTime(7, 0);
