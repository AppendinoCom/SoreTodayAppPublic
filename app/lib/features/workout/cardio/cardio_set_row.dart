import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../../../domain/workout_sheet.dart';
import '../../../domain/workout_sheet/effort.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../common/cardio_text.dart';
import '../../common/effort_text.dart';
import '../../common/formatting.dart';
import '../../../domain/model/slot.dart';
import '../../../domain/settings/weight_unit.dart';
import '../../common/unit_text.dart';
import '../exercise_card_logic.dart';
import '../logged_set_line.dart';
import '../set_fields.dart';
import '../workout_text.dart';
import '../workout_view.dart';
import 'cardio_stopwatch.dart';
import '../../common/effort_shown.dart';

/// One set of an exercise logged by time and distance: its target, last
/// time, a time (typed as `25:30` or taken with the stopwatch) and a
/// distance, and the pace and speed they make. No weight, no plates, no
/// tips; effort only where the plan asks for it.
class CardioSetRow extends ConsumerStatefulWidget {
  const CardioSetRow({
    required this.sheet,
    required this.line,
    required this.label,
    required this.onLog,
    required this.onUnlog,
    this.workoutId,
    this.hasRirColumn = false,
    this.isReadOnly = false,
    this.isCurrent = false,
    super.key,
  });

  final ExerciseSheet sheet;
  final SetLine line;
  final String label;
  final String? workoutId;
  final bool hasRirColumn;
  final bool isReadOnly;

  /// The set the lifter is at: the first of the exercise not logged yet.
  final bool isCurrent;
  final ValueChanged<SetEntry> onLog;
  final VoidCallback onUnlog;

  @override
  ConsumerState<CardioSetRow> createState() => _CardioSetRowState();
}

class _CardioSetRowState extends ConsumerState<CardioSetRow> {
  late final TextEditingController _time;
  late final TextEditingController _distance;
  late final TextEditingController _rir;
  bool _hasFields = false;
  bool _tookBack = false;

  /// A logged set folds to one line until the lifter opens it again.
  bool _isExpanded = false;

  SetLine get _line => widget.line;
  bool get _isLogged => _line.isLogged;
  bool get _asksRir => widget.hasRirColumn && asksForRir(widget.sheet, _line);
  String get _locale => AppLocalizations.of(context).localeName;
  DistanceUnit get _unit => ref.read(distanceUnitProvider);
  EffortScale get _scale => ref.read(effortScaleProvider);

  String get _rowKey =>
      '${widget.workoutId}/${widget.sheet.key}/'
      '${_line.type.name}-${_line.index}';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_hasFields) return;
    _hasFields = true;
    final logged = _line.logged;
    _time = TextEditingController(text: _clock(logged?.seconds));
    _distance = TextEditingController(text: _distanceText(logged?.meters));
    final rir = logged?.rir;
    _rir = TextEditingController(
      text: rir == null ? '' : formatNumber(_scale.show(rir), _locale),
    );
  }

  @override
  void didUpdateWidget(CardioSetRow old) {
    super.didUpdateWidget(old);
    if (old.line.isLogged && !_isLogged && !_tookBack) {
      _time.clear();
      _distance.clear();
      _rir.clear();
    }
    if (old.line.isLogged && !_isLogged) _isExpanded = false;
    // Logged from elsewhere (the segment timer, GPS): show what was
    // logged, to be edited like any typed value.
    final logged = _line.logged;
    if (!old.line.isLogged && logged != null) {
      if (_time.text.isEmpty) _time.text = _clock(logged.seconds);
      if (_distance.text.isEmpty) {
        _distance.text = _distanceText(logged.meters);
      }
    }
    _tookBack = false;
  }

  @override
  void dispose() {
    _time.dispose();
    _distance.dispose();
    _rir.dispose();
    super.dispose();
  }

  String _clock(int? seconds) =>
      seconds == null ? '' : formatStopwatch(seconds);

  String _distanceText(num? meters) =>
      meters == null ? '' : distanceNumber(meters, _unit, _locale);

  /// What the fields hold; with [orSuggested] an empty field falls back to
  /// the plan's target, then to last time.
  SetEntry _entry({bool orSuggested = false}) {
    final planned = orSuggested ? _line.planned : null;
    final previous = orSuggested ? _line.previous : null;
    final typedMeters = parseNumber(_distance.text);
    return SetEntry(
      seconds:
          parseStopwatch(_time.text) ?? planned?.seconds ?? previous?.seconds,
      meters: typedMeters != null && typedMeters > 0
          ? _unit.toMeters(typedMeters)
          : planned?.meters ?? previous?.meters,
      rir: _asksRir ? _scale.store(parseNumber(_rir.text)) : _line.logged?.rir,
    );
  }

  void _toggle() {
    if (_isLogged) {
      _tookBack = true;
      return widget.onUnlog();
    }
    final entry = _entry(orSuggested: true);
    if (entry.isEmpty) return;
    if (_time.text.trim().isEmpty) _time.text = _clock(entry.seconds);
    if (_distance.text.trim().isEmpty) {
      _distance.text = _distanceText(entry.meters);
    }
    _isExpanded = false;
    widget.onLog(entry);
  }

  /// A logged set follows its fields.
  void _edited(String _) {
    if (!_isLogged) return setState(() {});
    final entry = _entry();
    if (entry.isEmpty) {
      _tookBack = true;
      widget.onUnlog();
    } else {
      widget.onLog(entry);
    }
  }

  void _stopwatchTick(int seconds) {
    if (mounted) setState(() => _time.text = formatStopwatch(seconds));
  }

  void _stopwatchStop(int seconds) {
    _time.text = formatStopwatch(seconds);
    _edited('');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final unit = ref.watch(distanceUnitProvider);
    final isTiming = ref.watch(
      cardioStopwatchProvider.select((all) => all.containsKey(_rowKey)),
    );
    final logged = _line.logged;
    if (logged != null && !_isExpanded && !isTiming) {
      return LoggedSetLine(
        label: widget.label,
        tagColor: setTypeColor(context, _line.type),
        text: loggedSetText(
          l10n,
          logged,
          SetInputMode.distance,
          WeightUnit.kg,
          scale: ref.watch(effortScaleProvider),
          distance: unit,
          showEffort: effortShown(context, ref),
        ),
        onExpand: () => setState(() => _isExpanded = true),
        onUnlog: widget.isReadOnly ? null : _toggle,
      );
    }
    final canEdit = !widget.isReadOnly;
    return SetRowFrame(
      isLogged: _isLogged,
      isCurrent: widget.isCurrent,
      child: Column(
        children: [
          _fieldsRow(l10n, unit),
          _UnderRow(
            details: _details(l10n, unit, isTiming: isTiming),
            stopwatch: canEdit
                ? StopwatchButton(
                    rowKey: _rowKey,
                    onTick: _stopwatchTick,
                    onStop: _stopwatchStop,
                  )
                : null,
          ),
        ],
      ),
    );
  }

  /// The tag, the target and last time, time, distance, effort and the
  /// tick. A tap on the tag of a logged set folds it back to its line.
  Widget _fieldsRow(AppLocalizations l10n, DistanceUnit unit) {
    final scale = ref.watch(effortScaleProvider);
    final previous = _line.previous;
    final planned = _line.planned;
    final canEdit = !widget.isReadOnly;
    final hasRir = widget.hasRirColumn;
    const gap = SizedBox(width: SetColumns.gap);
    return Row(
      children: [
        GestureDetector(
          onTap: _isLogged ? () => setState(() => _isExpanded = false) : null,
          child: SetTag(
            label: widget.label,
            color: setTypeColor(context, _line.type),
          ),
        ),
        gap,
        Expanded(
          child: _TargetAndLastTime(
            target: planned == null
                ? ''
                : targetLabel(l10n, planned, scale: scale, distance: unit),
            last: previous == null
                ? ''
                : cardioDone(l10n, previous.seconds, previous.meters, unit),
          ),
        ),
        gap,
        SetField(
          key: const ValueKey('time'),
          controller: _time,
          width: SetColumns.weightFor(hasRir: hasRir),
          hint: _clock(planned?.seconds ?? previous?.seconds).isEmpty
              ? l10n.cardioTimeHint
              : _clock(planned?.seconds ?? previous?.seconds),
          kind: SetFieldKind.clock,
          isEnabled: canEdit,
          isDone: _isLogged,
          semanticLabel: l10n.columnTime,
          onChanged: _edited,
        ),
        gap,
        SetField(
          key: const ValueKey('distance'),
          controller: _distance,
          width: SetColumns.countFor(hasRir: hasRir),
          hint: _distanceText(planned?.meters ?? previous?.meters),
          kind: SetFieldKind.decimal,
          isEnabled: canEdit,
          isDone: _isLogged,
          semanticLabel: unit.shownIn(l10n.localeName),
          onChanged: _edited,
        ),
        if (hasRir) ...[
          gap,
          if (_asksRir)
            SetField(
              key: const ValueKey('rir'),
              controller: _rir,
              width: SetColumns.rir,
              hint: '',
              kind: SetFieldKind.decimal,
              isEnabled: canEdit,
              isDone: _isLogged,
              semanticLabel: effortName(l10n, scale),
              onChanged: _edited,
            )
          else
            const SizedBox(width: SetColumns.rir),
        ],
        gap,
        SetCheckButton(
          isLogged: _isLogged,
          tooltip: _isLogged ? l10n.unlogSet : l10n.logSet,
          onTap: canEdit ? _toggle : null,
        ),
      ],
    );
  }

  /// The pace and speed of what the fields hold (not while the stopwatch
  /// runs: a time still growing makes no pace), what the plan adds about
  /// the set, and the rest taken after it.
  String _details(
    AppLocalizations l10n,
    DistanceUnit unit, {
    required bool isTiming,
  }) {
    final entry = _entry();
    final planned = _line.planned;
    final rest = _line.logged?.restSecondsActual;
    return [
      if (!isTiming) paceAndSpeed(l10n, entry.seconds, entry.meters, unit),
      if (planned != null) setDetails(l10n, planned),
      if (rest != null && rest > 0)
        l10n.restTaken(formatClock(Duration(seconds: rest))),
    ].where((part) => part.isNotEmpty).join(' · ');
  }
}

class _TargetAndLastTime extends StatelessWidget {
  const _TargetAndLastTime({required this.target, required this.last});

  final String target;
  final String last;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (target.isNotEmpty)
          OneLine(
            target,
            style: AppText.bodySm.copyWith(
              color: c.tx,
              fontWeight: FontWeight.w600,
            ),
          ),
        if (last.isNotEmpty)
          OneLine(last, style: AppText.caption.copyWith(color: c.mu)),
      ],
    );
  }
}

/// The line under the fields: pace, speed and the plan's details, with the
/// stopwatch at its end.
class _UnderRow extends StatelessWidget {
  const _UnderRow({required this.details, this.stopwatch});

  final String details;
  final Widget? stopwatch;

  @override
  Widget build(BuildContext context) {
    if (details.isEmpty && stopwatch == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(
        left: SetColumns.tag + SetColumns.gap,
        top: 4,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              details,
              style: AppText.caption.copyWith(color: context.c.mu),
            ),
          ),
          ?stopwatch,
        ],
      ),
    );
  }
}
