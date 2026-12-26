import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../../../domain/cardio/cardio_metrics.dart';
import '../../../domain/cardio/cardio_block.dart';
import '../../../domain/cardio/cardio_progress.dart';
import '../../../domain/cardio/cardio_segment.dart';
import '../../../domain/model/workout.dart';
import '../../../domain/workout_sheet.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../cardio/cardio_labels.dart';
import '../../cardio/cardio_segments_view.dart';
import '../../common/cardio_text.dart';
import '../../common/formatting.dart';
import '../../common/unit_text.dart';
import '../workout_controller.dart';
import '../workout_widgets.dart';
import 'cardio_plan_text.dart';

/// What was done of each phase of a structured cardio session, one line a
/// phase: `Work 3/7 · 0:30 · 0.12 km · 151 bpm`, or *Not run*. Where the
/// workout can be changed, a tap on a phase corrects its time, distance
/// and heart rate. Phases are never set rows: no RIR, no ticks.
class CardioPhaseList extends ConsumerWidget {
  const CardioPhaseList({
    required this.workoutId,
    required this.sheet,
    required this.phases,
    required this.isReadOnly,
    super.key,
  });

  final String workoutId;
  final ExerciseSheet sheet;
  final List<CardioPhase> phases;
  final bool isReadOnly;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lines = [
      for (final line in sheet.lines)
        if (!line.isExtra) line,
    ];
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: CardioPhaseGroups(
        phases: phases,
        keyPrefix: 'cardio_phase',
        onTap: isReadOnly
            ? null
            : (i) => showPhaseEditSheet(
                context,
                phase: phases[i],
                onSave: (entry) => ref
                    .read(workoutProvider(workoutId).notifier)
                    .logSet(sheet, lines[i], entry),
                onClear: () => ref
                    .read(workoutProvider(workoutId).notifier)
                    .removeSet(sheet, lines[i]),
              ),
      ),
    );
  }
}

/// The phases of a session block by block. An interval set folds to one
/// row, `Intervals · 2 of 7 rounds`, that opens to its work and rest
/// lines; every other block is its one line. [onTap] corrects the phase
/// at a place; `null` shows them only.
class CardioPhaseGroups extends StatefulWidget {
  const CardioPhaseGroups({
    required this.phases,
    required this.keyPrefix,
    this.onTap,
    super.key,
  });

  final List<CardioPhase> phases;

  /// Each line is keyed `<keyPrefix>_<place>`; a fold `<keyPrefix>_set_<n>`.
  final String keyPrefix;
  final ValueChanged<int>? onTap;

  @override
  State<CardioPhaseGroups> createState() => _CardioPhaseGroupsState();
}

class _CardioPhaseGroupsState extends State<CardioPhaseGroups> {
  final _open = <int>{};

  @override
  Widget build(BuildContext context) {
    final onTap = widget.onTap;
    Widget line(int i) => CardioPhaseLine(
      key: ValueKey('${widget.keyPrefix}_$i'),
      phase: widget.phases[i],
      onTap: onTap == null ? null : () => onTap(i),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (n, group) in phaseBlocksOf(widget.phases).indexed)
          if (group.block is IntervalBlock) ...[
            _IntervalFold(
              key: ValueKey('${widget.keyPrefix}_set_$n'),
              phases: [for (final i in group.places) widget.phases[i]],
              isOpen: _open.contains(n),
              onToggle: () => setState(
                () => _open.contains(n) ? _open.remove(n) : _open.add(n),
              ),
            ),
            if (_open.contains(n))
              Padding(
                padding: const EdgeInsets.only(left: 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [for (final i in group.places) line(i)],
                ),
              ),
          ] else
            for (final i in group.places) line(i),
      ],
    );
  }
}

/// An interval set in one row: its rounds done of all, and a chevron that
/// opens it.
class _IntervalFold extends StatelessWidget {
  const _IntervalFold({
    required this.phases,
    required this.isOpen,
    required this.onToggle,
    super.key,
  });

  final List<CardioPhase> phases;
  final bool isOpen;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final work = [
      for (final phase in phases)
        if (phase.planned.kind == SegmentKind.work) phase,
    ];
    final done = work.where((phase) => phase.logged != null).length;
    return InkWell(
      onTap: onToggle,
      borderRadius: BorderRadius.circular(AppRadii.field),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 7),
        child: Row(
          children: [
            Container(
              width: 4,
              height: 22,
              decoration: BoxDecoration(
                color: segmentColor(c, SegmentKind.work),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                l10n.cardioIntervalsDone(done, work.length),
                style: AppText.bodySm.copyWith(color: c.tx),
              ),
            ),
            Icon(
              isOpen ? Icons.expand_less_rounded : Icons.expand_more_rounded,
              size: 20,
              color: c.mu,
            ),
          ],
        ),
      ),
    );
  }
}

/// One phase in a line: its colour, name and what was done of it.
class CardioPhaseLine extends ConsumerWidget {
  const CardioPhaseLine({required this.phase, this.onTap, super.key});

  final CardioPhase phase;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final logged = phase.logged;
    final unit = ref.watch(distanceUnitProvider);
    final done = logged == null
        ? l10n.phaseNotRun
        : loggedPhaseText(l10n, logged, unit);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadii.field),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 7),
        child: Row(
          children: [
            Container(
              width: 4,
              height: 22,
              decoration: BoxDecoration(
                color: segmentColor(c, phase.planned.kind),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 10),
            Text(
              phaseName(l10n, phase),
              style: AppText.bodySm.copyWith(color: c.tx),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                done,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.end,
                style: AppText.counter.copyWith(
                  color: logged == null ? c.li : c.mu,
                ),
              ),
            ),
            if (onTap != null) ...[
              const SizedBox(width: 4),
              Icon(Icons.chevron_right_rounded, size: 18, color: c.li),
            ],
          ],
        ),
      ),
    );
  }
}

/// A logged phase: `0:30 · 0.12 km · 151 bpm`.
String loggedPhaseText(
  AppLocalizations l10n,
  LoggedSet logged,
  DistanceUnit unit,
) => [
  cardioDone(l10n, logged.seconds, logged.meters, unit),
  if (logged.cardio?.heartRate case final bpm?) l10n.devicesBpm(bpm),
].where((part) => part.isNotEmpty).join(' · ');

/// Corrects one phase: its time, distance and average heart rate.
Future<void> showPhaseEditSheet(
  BuildContext context, {
  required CardioPhase phase,
  required ValueChanged<SetEntry> onSave,
  required VoidCallback onClear,
}) => showAppSheet<void>(
  context,
  (context) => _PhaseSheet(phase: phase, onSave: onSave, onClear: onClear),
);

class _PhaseSheet extends ConsumerStatefulWidget {
  const _PhaseSheet({
    required this.phase,
    required this.onSave,
    required this.onClear,
  });

  final CardioPhase phase;
  final ValueChanged<SetEntry> onSave;
  final VoidCallback onClear;

  @override
  ConsumerState<_PhaseSheet> createState() => _PhaseSheetState();
}

class _PhaseSheetState extends ConsumerState<_PhaseSheet> {
  late final _time = TextEditingController();
  late final _distance = TextEditingController();
  late final _heart = TextEditingController();
  bool _hasText = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_hasText) return;
    _hasText = true;
    final logged = widget.phase.logged;
    final unit = ref.read(distanceUnitProvider);
    final locale = AppLocalizations.of(context).localeName;
    final seconds = logged?.seconds ?? widget.phase.planned.seconds;
    _time.text = seconds == null ? '' : formatStopwatch(seconds);
    if (logged?.meters case final meters?) {
      _distance.text = distanceNumber(meters, unit, locale);
    }
    if (logged?.cardio?.heartRate case final bpm?) _heart.text = '$bpm';
  }

  @override
  void dispose() {
    _time.dispose();
    _distance.dispose();
    _heart.dispose();
    super.dispose();
  }

  void _save() {
    final unit = ref.read(distanceUnitProvider);
    final meters = parseNumber(_distance.text);
    final heart = parseNumber(_heart.text)?.round();
    final entry = SetEntry(
      seconds: parseStopwatch(_time.text),
      meters: meters != null && meters > 0 ? unit.toMeters(meters) : null,
      cardio: heart == null ? null : CardioMetrics(heartRate: heart),
    );
    Navigator.of(context).pop();
    if (entry.isEmpty) return widget.onClear();
    widget.onSave(entry);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final unit = ref.watch(distanceUnitProvider);
    final planned = widget.phase.planned;
    return SheetFrame(
      title: l10n.phaseEditTitle(
        phaseName(l10n, widget.phase),
        segmentAmount(l10n, planned, unit),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              _field(
                _time,
                l10n.columnTime,
                'phase_time',
                // The number pad has no colon; this keyboard has both.
                keyboard: TextInputType.datetime,
              ),
              const SizedBox(width: 10),
              _field(
                _distance,
                unit.shownIn(l10n.localeName),
                'phase_distance',
              ),
              const SizedBox(width: 10),
              _field(
                _heart,
                l10n.phaseHeartField,
                'phase_heart',
                keyboard: TextInputType.number,
              ),
            ],
          ),
          const SizedBox(height: 18),
          FilledButton(
            key: const Key('phase_save'),
            onPressed: _save,
            child: Text(l10n.phaseSave),
          ),
          if (widget.phase.logged != null) ...[
            const SizedBox(height: 8),
            TextButton(
              key: const Key('phase_clear'),
              onPressed: () {
                Navigator.of(context).pop();
                widget.onClear();
              },
              child: Text(l10n.phaseClear),
            ),
          ],
        ],
      ),
    );
  }

  Widget _field(
    TextEditingController controller,
    String label,
    String key, {
    TextInputType keyboard = const TextInputType.numberWithOptions(
      decimal: true,
    ),
  }) => Expanded(
    child: TextField(
      key: Key(key),
      controller: controller,
      keyboardType: keyboard,
      decoration: InputDecoration(labelText: label),
    ),
  );
}
