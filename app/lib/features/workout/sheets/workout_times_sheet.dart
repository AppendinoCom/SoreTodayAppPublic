import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../app/theme.dart';
import '../../../data/providers.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../common/formatting.dart';
import '../../program/editor/editor_parts.dart';
import '../workout_controller.dart';
import '../../../domain/model/workout_time.dart';

/// Lets the lifter correct when a finished workout took place and how long
/// it lasted.
Future<void> showWorkoutTimesSheet(
  BuildContext context, {
  required String workoutId,
  required WorkoutView view,
}) => showEditorSheet<void>(
  context,
  (context) => _TimesSheet(workoutId: workoutId, view: view),
);

/// The shortest and longest a workout can be made to last.
const _minDuration = Duration(minutes: 1);
const _maxDuration = Duration(hours: 12);
const _step = Duration(minutes: 5);

class _TimesSheet extends ConsumerStatefulWidget {
  const _TimesSheet({required this.workoutId, required this.view});

  final String workoutId;
  final WorkoutView view;

  @override
  ConsumerState<_TimesSheet> createState() => _TimesSheetState();
}

class _TimesSheetState extends ConsumerState<_TimesSheet> {
  late DateTime _start = widget.view.workout.startedAt.toLocal();
  late Duration _duration = _clamp(
    activeTime(
      widget.view.workout,
      widget.view.workout.completedAt ?? widget.view.workout.startedAt,
    ),
  );

  static Duration _clamp(Duration duration) => duration < _minDuration
      ? _minDuration
      : duration > _maxDuration
      ? _maxDuration
      : duration;

  Future<void> _pickDay() async {
    final now = ref.read(clockProvider)();
    final picked = await showDatePicker(
      context: context,
      initialDate: _start,
      firstDate: DateTime(1990),
      lastDate: now,
    );
    if (picked == null) return;
    setState(() {
      _start = DateTime(
        picked.year,
        picked.month,
        picked.day,
        _start.hour,
        _start.minute,
      );
    });
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_start),
    );
    if (picked == null) return;
    setState(() {
      _start = DateTime(
        _start.year,
        _start.month,
        _start.day,
        picked.hour,
        picked.minute,
      );
    });
  }

  void _addToDuration(Duration change) =>
      setState(() => _duration = _clamp(_duration + change));

  Future<void> _save() async {
    await ref
        .read(workoutProvider(widget.workoutId).notifier)
        .setTimes(_start, _duration);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final locale = l10n.localeName;
    return SheetForm(
      title: l10n.workoutTimesTitle,
      subtitle: l10n.workoutTimesHint,
      footer: FilledButton(
        key: const Key('workout_times_save'),
        onPressed: _save,
        child: Text(l10n.actionSave),
      ),
      children: [
        _TimesRow(
          key: const Key('workout_times_day'),
          icon: Icons.event_outlined,
          label: l10n.workoutTimesDay,
          value: formatDay(_start, locale),
          onTap: _pickDay,
        ),
        _TimesRow(
          key: const Key('workout_times_start'),
          icon: Icons.schedule_rounded,
          label: l10n.workoutTimesStart,
          value: DateFormat.jm(locale).format(_start),
          onTap: _pickTime,
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              Icon(Icons.timelapse_rounded, color: c.mu),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  l10n.workoutTimesDuration,
                  style: AppText.bodyLg.copyWith(color: c.tx),
                ),
              ),
              IconButton(
                key: const Key('workout_times_shorter'),
                tooltip: l10n.workoutTimesShorter,
                onPressed: () => _addToDuration(-_step),
                icon: const Icon(Icons.remove_rounded),
              ),
              SizedBox(
                width: 72,
                child: Text(
                  l10n.workoutTimesMinutes(_duration.inMinutes),
                  textAlign: TextAlign.center,
                  style: AppText.cardTitleSm.copyWith(color: c.tx),
                ),
              ),
              IconButton(
                key: const Key('workout_times_longer'),
                tooltip: l10n.workoutTimesLonger,
                onPressed: () => _addToDuration(_step),
                icon: const Icon(Icons.add_rounded),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TimesRow extends StatelessWidget {
  const _TimesRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
    super.key,
  });

  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadii.cardSm),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          children: [
            Icon(icon, color: c.mu),
            const SizedBox(width: 12),
            Expanded(
              child: Text(label, style: AppText.bodyLg.copyWith(color: c.tx)),
            ),
            Text(value, style: AppText.cardTitleSm.copyWith(color: c.ac)),
          ],
        ),
      ),
    );
  }
}
