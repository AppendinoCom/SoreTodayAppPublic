import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../domain/cardio/block_steps.dart';
import '../../../domain/cardio/cardio_block.dart';
import '../../../domain/cardio/cardio_segment.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../common/cardio_text.dart';
import '../../common/choices/choice_sheet.dart';
import '../../common/formatting.dart';
import '../../common/option_sheet.dart';
import '../../common/stats/stats_widgets.dart';
import '../../common/unit_text.dart';
import 'amount_stepper.dart';
import 'builder_eyebrow.dart';
import 'builder_text.dart';
import 'zone_picker.dart';

/// Opens [block] for editing. Every change reaches [onChanged] at once,
/// so the session behind the sheet follows; *Remove block* calls
/// [onRemove] and closes.
Future<void> showBlockSheet(
  BuildContext context, {
  required CardioBlock block,
  required ValueChanged<CardioBlock> onChanged,
  required VoidCallback onRemove,
  required DistanceUnit unit,
  bool allowDistance = false,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (_) => BlockSheet(
    block: block,
    onChanged: onChanged,
    onRemove: onRemove,
    unit: unit,
    allowDistance: allowDistance,
  ),
);

class BlockSheet extends StatefulWidget {
  const BlockSheet({
    required this.block,
    required this.onChanged,
    required this.onRemove,
    required this.unit,
    this.allowDistance = false,
    super.key,
  });

  final CardioBlock block;
  final ValueChanged<CardioBlock> onChanged;
  final VoidCallback onRemove;
  final DistanceUnit unit;

  /// Whether a steady part may be set by distance (the activity has one).
  final bool allowDistance;

  @override
  State<BlockSheet> createState() => _BlockSheetState();
}

class _BlockSheetState extends State<BlockSheet> {
  late CardioBlock _block = widget.block;

  void _set(CardioBlock block) {
    setState(() => _block = block);
    widget.onChanged(block);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final locale = l10n.localeName;
    return SingleChildScrollView(
      key: const Key('block_sheet'),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SheetHeader(title: blockName(l10n, _block)),
          Text(
            blockLine(l10n, _block, widget.unit, locale),
            key: const Key('block_sheet_line'),
            textAlign: TextAlign.center,
            style: AppText.secondary.copyWith(color: c.mu),
          ),
          const SizedBox(height: 12),
          ...switch (_block) {
            final StepBlock step => _stepFields(l10n, step),
            final IntervalBlock set => _intervalFields(l10n, set),
          },
          const SizedBox(height: 20),
          FilledButton(
            key: const Key('block_done'),
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.builderDone),
          ),
          const SizedBox(height: 6),
          TextButton.icon(
            key: const Key('block_remove'),
            style: TextButton.styleFrom(foregroundColor: c.rd),
            icon: const Icon(Icons.delete_outline_rounded),
            label: Text(l10n.builderRemoveBlock),
            onPressed: () {
              Navigator.of(context).pop();
              widget.onRemove();
            },
          ),
        ],
      ),
    );
  }

  List<Widget> _stepFields(AppLocalizations l10n, StepBlock step) {
    final segment = step.segment;
    final byDistance = segment.seconds == null && segment.meters != null;
    void part(CardioSegment s) => _set(StepBlock(s));
    return [
      if (widget.allowDistance && step.kind == SegmentKind.steady) ...[
        SegmentedPicker<bool>(
          key: const Key('block_by'),
          values: const [false, true],
          selected: byDistance,
          height: 36,
          labelOf: (distance) =>
              distance ? l10n.builderByDistance : l10n.builderByTime,
          onChanged: (distance) => part(
            distance
                ? segment.copyWith(
                    byDistance: true,
                    meters: segment.meters ?? widget.unit.toMeters(1),
                  )
                : segment.copyWith(
                    byTime: true,
                    seconds: segment.seconds ?? 600,
                  ),
          ),
        ),
        const SizedBox(height: 12),
      ],
      if (byDistance)
        _DistanceStepper(
          meters: segment.meters!,
          unit: widget.unit,
          onChanged: (m) => part(segment.copyWith(meters: m)),
        )
      else
        _TimeStepper(
          seconds: segment.seconds ?? 600,
          keyPrefix: 'block_time',
          onChanged: (s) => part(segment.copyWith(seconds: s)),
        ),
      const SizedBox(height: 16),
      BuilderEyebrow(l10n.builderTarget),
      ZonePicker(
        target: segment.target,
        onChanged: (t) => part(segment.copyWith(target: t)),
      ),
    ];
  }

  List<Widget> _intervalFields(AppLocalizations l10n, IntervalBlock set) => [
    BuilderEyebrow(l10n.builderWork),
    _TimeStepper(
      seconds: set.work.seconds ?? 30,
      keyPrefix: 'work_time',
      picks: shortPicks,
      onChanged: (s) =>
          _set(set.copyWith(work: set.work.copyWith(seconds: s, byTime: true))),
    ),
    const SizedBox(height: 8),
    ZonePicker(
      keyPrefix: 'work_zone',
      target: set.work.target,
      onChanged: (t) => _set(set.copyWith(work: set.work.copyWith(target: t))),
    ),
    const SizedBox(height: 18),
    BuilderEyebrow(l10n.builderRest),
    _TimeStepper(
      seconds: set.rest.seconds ?? 30,
      keyPrefix: 'rest_time',
      picks: shortPicks,
      onChanged: (s) =>
          _set(set.copyWith(rest: set.rest.copyWith(seconds: s, byTime: true))),
    ),
    const SizedBox(height: 8),
    ZonePicker(
      keyPrefix: 'rest_zone',
      target: set.rest.target,
      onChanged: (t) => _set(set.copyWith(rest: set.rest.copyWith(target: t))),
    ),
    const SizedBox(height: 18),
    BuilderEyebrow(l10n.builderRounds),
    AmountStepper(
      keyPrefix: 'rounds',
      value: '${set.rounds}',
      lessLabel: l10n.builderFewerRounds,
      moreLabel: l10n.builderMoreRounds,
      onLess: set.rounds <= minRounds
          ? null
          : () => _set(set.copyWith(rounds: set.rounds - 1)),
      onMore: set.rounds >= maxRounds
          ? null
          : () => _set(set.copyWith(rounds: set.rounds + 1)),
    ),
    const SizedBox(height: 8),
    SwitchListTile.adaptive(
      key: const Key('rest_after_last'),
      contentPadding: EdgeInsets.zero,
      title: Text(l10n.builderRestAfterLast),
      value: set.restAfterLast,
      onChanged: (on) => _set(set.copyWith(restAfterLast: on)),
    ),
  ];
}

/// Quick times for a long part, in seconds.
const longPicks = [300, 600, 900, 1200, 1800, 2700, 3600, 5400];

/// Quick times for a part of an interval set, in seconds.
const shortPicks = [10, 15, 20, 30, 40, 45, 60, 90, 120, 180, 240, 300];

class _TimeStepper extends StatelessWidget {
  const _TimeStepper({
    required this.seconds,
    required this.onChanged,
    required this.keyPrefix,
    this.picks = longPicks,
  });

  final int seconds;
  final ValueChanged<int> onChanged;
  final String keyPrefix;

  /// Times one tap on the value away.
  final List<int> picks;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AmountStepper(
      keyPrefix: keyPrefix,
      value: formatStopwatch(seconds),
      lessLabel: l10n.cardioGuidedShorter,
      moreLabel: l10n.cardioGuidedLonger,
      onValueTap: () async {
        final picked = await showOptionSheet<int>(
          context,
          title: l10n.builderByTime,
          groups: [
            SheetOptionGroup([
              for (final pick in picks)
                SheetOption(pick, formatStopwatch(pick)),
            ]),
          ],
          selected: {seconds},
        );
        final value = picked?.firstOrNull;
        if (value != null) onChanged(value);
      },
      onLess: seconds <= minPartSeconds
          ? null
          : () => onChanged(stepDuration(seconds, up: false)),
      onMore: seconds >= maxPartSeconds
          ? null
          : () => onChanged(stepDuration(seconds, up: true)),
    );
  }
}

class _DistanceStepper extends StatelessWidget {
  const _DistanceStepper({
    required this.meters,
    required this.unit,
    required this.onChanged,
  });

  final num meters;
  final DistanceUnit unit;
  final ValueChanged<num> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final shown = unit.fromMeters(meters);
    void step({required bool up}) =>
        onChanged(unit.toMeters(stepDistance(shown, up: up)));
    return AmountStepper(
      keyPrefix: 'block_distance',
      value:
          '${formatNumber(shown, l10n.localeName)} ${unit.shownIn(l10n.localeName)}',
      lessLabel: l10n.cardioGuidedShorter,
      moreLabel: l10n.cardioGuidedLonger,
      onLess: shown <= minPartDistance ? null : () => step(up: false),
      onMore: shown >= maxPartDistance ? null : () => step(up: true),
    );
  }
}
