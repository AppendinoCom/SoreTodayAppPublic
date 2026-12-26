import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../data/prefs_provider.dart';
import '../../domain/choices/choice_progress.dart';
import '../../domain/model/exercise.dart';
import '../../domain/model/planned_set.dart';
import '../../domain/model/slot.dart';
import '../../domain/model/workout.dart';
import '../../domain/settings/app_prefs.dart';
import '../../domain/settings/weight_unit.dart';
import '../../domain/tips/tip.dart';
import '../../domain/workout_sheet.dart';
import '../../domain/workout_sheet/effort.dart';
import '../../domain/workout_sheet/exercise_completion.dart';
import '../../domain/workout_sheet/sheet_tips.dart';
import '../../domain/workout_sheet/weight_hint.dart';
import '../../domain/library/movement.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/effort_text.dart';
import '../common/formatting.dart';
import '../common/percent_text.dart';
import 'choice_field.dart';
import 'exercise_card_logic.dart';
import '../../domain/stats/live_records.dart';
import 'live_records.dart';
import 'logged_set_line.dart';
import 'entered_sets.dart';
import 'last_time_column.dart';
import 'set_drafts.dart';
import 'set_prefills.dart';
import 'set_fields.dart';
import 'set_row_slots.dart';
import 'set_start.dart';
import 'tips/tip_slots.dart';
import 'tips/tip_providers.dart';
import 'workout_text.dart';
import 'workout_view.dart';
import '../common/effort_shown.dart';

export 'set_fields.dart' show SetColumns;

/// One set: its target, what was done last time, and fields to log it.
///
/// Empty fields show what a tick would log: for a set extension the load
/// carried over from the set before it (a drop set's `-25%` applied),
/// otherwise last time's values.
class SetRow extends ConsumerStatefulWidget {
  const SetRow({
    required this.sheet,
    required this.line,
    required this.label,
    required this.unit,
    required this.onLog,
    required this.onUnlog,
    this.workoutId,
    this.exercise,
    this.hasRirColumn = true,
    this.isReadOnly = false,
    this.isCurrent = false,
    super.key,
  });

  final ExerciseSheet sheet;
  final SetLine line;

  /// The table of the exercise has a column for RIR; a row that does not
  /// ask for one (a warm-up) leaves its place empty.
  final bool hasRirColumn;

  /// The tag of the row: `W1`, `2`, `D1`...
  final String label;
  final WeightUnit unit;

  /// The workout the set is logged in, for what is shown under the row.
  final String? workoutId;
  final Exercise? exercise;
  final ValueChanged<SetEntry> onLog;
  final VoidCallback onUnlog;

  /// A finished workout shows its sets without letting them be changed.
  final bool isReadOnly;

  /// The set the lifter is at: the first of the exercise not logged yet.
  final bool isCurrent;

  @override
  ConsumerState<SetRow> createState() => _SetRowState();
}

class _SetRowState extends ConsumerState<SetRow> {
  late final TextEditingController _weight;
  late final TextEditingController _count;
  late final TextEditingController _rir;

  bool _hasFields = false;

  /// The lifter took the set back with the tick; the fields keep what they
  /// hold. A set that goes away otherwise (a reset) empties them.
  bool _tookBack = false;

  /// A logged set folds to one line until the lifter opens it again.
  bool _isExpanded = false;

  /// Where the row keeps what was typed and not ticked, for "Complete
  /// exercise"; `null` outside a workout.
  SetDrafts? _drafts;

  /// Where the row tells the watch what was typed and not ticked;
  /// `null` outside a workout.
  EnteredSets? _entered;

  SetLine get _line => widget.line;
  SetInputMode get _mode => widget.sheet.inputMode;
  bool get _isText => _mode.isLoadText;
  bool get _isChoice => _mode == SetInputMode.choice;
  bool get _isTime => _mode == SetInputMode.time;

  /// A hold is logged by how long it was kept, not by reps.
  bool get _isHold => _line.type == SetType.hold;
  bool get _isLogged => _line.isLogged;

  /// Whether this set asks for RIR. One that does not keeps the RIR it was
  /// once logged with and takes no new one.
  bool get _asksRir => widget.hasRirColumn && asksForRir(widget.sheet, _line);
  String get _locale => AppLocalizations.of(context).localeName;

  /// The fields start from the logged set; they need the locale, which is
  /// not there yet in `initState`.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_hasFields) return;
    _hasFields = true;
    final workoutId = widget.workoutId;
    _drafts = workoutId == null ? null : ref.read(setDraftsProvider(workoutId));
    _entered = workoutId == null
        ? null
        : ref.read(enteredSetsProvider(workoutId).notifier);
    final logged = _line.logged;
    _weight = TextEditingController(
      text: logged?.weightText ?? _loadText(logged?.weight),
    );
    _count = TextEditingController(
      text: (_isHold ? logged?.seconds : logged?.reps)?.toString() ?? '',
    );
    final rir = logged?.rir;
    _rir = TextEditingController(
      text: rir == null ? '' : _number(ref.read(effortScaleProvider).show(rir)),
    );
    if (workoutId != null && !_isLogged) _takePrefill(workoutId);
  }

  /// A row that comes in as a copy of another set starts from its values,
  /// as if typed.
  void _takePrefill(String workoutId) {
    final entry = ref
        .read(setPrefillsProvider(workoutId))
        .take(widget.sheet.key, _place);
    if (entry == null) return;
    _weight.text = entry.weightText ?? _loadText(entry.weight);
    _count.text = (_isHold ? entry.seconds : entry.reps)?.toString() ?? '';
    _keepDraft();
  }

  @override
  void didUpdateWidget(SetRow old) {
    super.didUpdateWidget(old);
    if (old.line.isLogged && !_isLogged && !_tookBack) {
      _weight.clear();
      _count.clear();
      _rir.clear();
    }
    if (old.line.isLogged && !_isLogged) _isExpanded = false;
    if (!old.line.isLogged && _isLogged) _keepDraft();
    _tookBack = false;
  }

  @override
  void dispose() {
    _drafts?.put(widget.sheet.key, _place, null);
    _entered?.type(widget.sheet.key, _place, null);
    _weight.dispose();
    _count.dispose();
    _rir.dispose();
    super.dispose();
  }

  String _number(num? value) =>
      value == null ? '' : formatNumber(value, _locale);

  /// Whether the exercise is done with the body's own weight: its weight
  /// field is optional added weight.
  bool get _isBodyweight =>
      _mode == SetInputMode.numeric && isBodyweightExercise(widget.exercise);

  /// The weight field's hint: [hint], or `BW` on an empty field of a
  /// bodyweight exercise, so an empty weight reads as bodyweight only.
  String _weightHint(AppLocalizations l10n, String hint) =>
      hint.isEmpty && _isBodyweight ? l10n.bodyweightLoad : hint;

  /// A stored load as the field shows it.
  String _loadText(num? weight) {
    if (weight == null) return '';
    return _isTime
        ? _number(weight)
        : formatWeight(weight, widget.unit, _locale);
  }

  /// The load a set extension carries over from the set before it, in the
  /// lifter's unit and on a weight they can load.
  double? get _carried {
    final carried = carriedWeight(widget.sheet, _line);
    if (carried == null || _isText || _isTime) return null;
    final prefs = ref.read(prefsProvider).value ?? const AppPrefs();
    return carriedShown(carried, widget.unit, prefs.weightStep);
  }

  /// What an empty row starts from when the lifter picked it on the
  /// watch: the watch's own values. `null`: the row's reference. Taken
  /// in [build], so a tick logs what the row showed.
  SetEntry? _picked;

  SetEntry? _watchPicked() {
    final workoutId = widget.workoutId;
    if (workoutId == null || _isLogged) return null;
    return ref.watch(
      pickedStartProvider((
        workoutId: workoutId,
        sheet: widget.sheet,
        line: _line,
      )),
    );
  }

  /// The load a tick on an empty field logs, in kilograms.
  num? get _suggestedWeight {
    final carried = _carried;
    return carried == null ? _line.reference?.weight : _toKg(carried);
  }

  double _toKg(num shown) =>
      (widget.unit.toKg(shown) * 1000).roundToDouble() / 1000;

  /// What the fields hold; with [orSuggested] an empty load, count or time
  /// falls back to what the row suggests.
  SetEntry _entry({bool orSuggested = false}) {
    final picked = orSuggested ? _picked : null;
    final previous = orSuggested ? _line.reference : null;
    final typed = _weight.text.trim();
    num? weight;
    String? weightText;
    if (typed.isEmpty) {
      weight = picked != null
          ? picked.weight
          : orSuggested
          ? _suggestedWeight
          : null;
      weightText = weight == null
          ? (picked != null ? picked.weightText : previous?.weightText)
          : null;
    } else if (_isText) {
      weightText = typed;
    } else {
      final number = parseNumber(typed);
      weight = number == null || _isTime ? number : _toKg(number);
    }
    final count = int.tryParse(_count.text.trim());
    return SetEntry(
      weight: weight,
      weightText: weightText,
      reps: _isHold
          ? null
          : count ?? (picked != null ? picked.reps : previous?.reps),
      seconds: !_isHold
          ? null
          : count ??
                (orSuggested
                    ? picked?.seconds ??
                          _line.planned?.holdSeconds ??
                          previous?.seconds
                    : null),
      rir: _asksRir
          ? ref.read(effortScaleProvider).store(parseNumber(_rir.text))
          : _line.logged?.rir,
    );
  }

  SetPlace get _place => (type: _line.type, index: _line.index);

  /// Keeps what the fields hold for "Complete exercise": only while the
  /// set is not logged and something was entered.
  void _keepDraft() {
    final typed = _entry();
    // Not counted at once: this may run while the tree builds.
    _entered?.type(widget.sheet.key, _place, _isLogged ? null : typed);
    final drafts = _drafts;
    if (drafts == null) return;
    drafts.put(
      widget.sheet.key,
      _place,
      _isLogged || typed.isEmpty
          ? null
          : SetDraft(typed: typed, onTick: _entry(orSuggested: true)),
    );
  }

  void _toggle() {
    if (_isLogged) {
      _tookBack = true;
      return widget.onUnlog();
    }
    final entry = _entry(orSuggested: true);
    if (entry.isEmpty) return;
    if (_weight.text.trim().isEmpty) {
      _weight.text = entry.weightText ?? _loadText(entry.weight);
    }
    if (_count.text.trim().isEmpty) {
      _count.text = (entry.seconds ?? entry.reps)?.toString() ?? '';
    }
    _isExpanded = false;
    _drafts?.put(widget.sheet.key, _place, null);
    _entered?.type(widget.sheet.key, _place, null);
    widget.onLog(entry);
  }

  /// A field of the row was left: what it holds reaches the watch now.
  void _left() {
    if (!_isLogged) _entered?.settle(widget.sheet.key, _place);
  }

  /// A logged set follows its fields.
  void _edited(String _) {
    if (!_isLogged) {
      _keepDraft();
      return setState(() {});
    }
    final entry = _entry();
    if (entry.isEmpty) {
      _tookBack = true;
      widget.onUnlog();
    } else {
      widget.onLog(entry);
    }
  }

  /// Puts a suggestion (a tip, a loadable weight) into the fields, as if
  /// typed. A row that takes no weight or no reps leaves that part out.
  void _fill(SetFill fill) {
    final weight = fill.weight;
    final reps = fill.reps;
    final seconds = fill.seconds;
    if (weight != null && !_isText && !_isTime) {
      _weight.text = _loadText(weight);
    }
    if (seconds != null && _isTime) _weight.text = '$seconds';
    if (reps != null && !_isHold && !_isTime) _count.text = '$reps';
    _edited('');
  }

  bool _isRecord(LoggedSet logged) {
    final workoutId = widget.workoutId;
    if (workoutId == null) return false;
    final key = liveRecordKey(
      widget.sheet.exerciseId,
      widget.sheet.slotId,
      logged,
    );
    return ref.watch(
      liveRecordsProvider(workoutId)
          .select((r) => r?.containsKey(key) ?? false),
    );
  }

  @override
  Widget build(BuildContext context) {
    _picked = _watchPicked();
    final l10n = AppLocalizations.of(context);
    final logged = _line.logged;
    if (logged != null && !_isExpanded) {
      return LoggedSetLine(
        label: widget.label,
        tagColor: setTypeColor(context, _line.type),
        text: loggedSetText(
          l10n,
          logged,
          _mode,
          widget.unit,
          scale: ref.watch(effortScaleProvider),
          isBodyweight: _isBodyweight,
          showEffort: effortShown(context, ref),
        ),
        lastTime: hasLastTimeColumn(context)
            ? lastTimeOfSet(l10n, widget)
            : null,
        onExpand: () => setState(() => _isExpanded = true),
        onUnlog: widget.isReadOnly ? null : _toggle,
        isRecord: _isRecord(logged),
      );
    }
    final canEdit = !widget.isReadOnly;
    return SetRowFrame(
      isLogged: _isLogged,
      isCurrent: widget.isCurrent,
      child: Column(
        children: [
          _fieldsRow(l10n),
          if (_choiceTip case final tip? when !_isLogged)
            ChoiceTipLine(
              tip: tip,
              onUse: canEdit
                  ? () {
                      _weight.text = tip.value.label;
                      _edited('');
                    }
                  : null,
            ),
          _UnderRow(
            row: SetRowContext(
              sheet: widget.sheet,
              line: _line,
              workoutId: widget.workoutId,
              exercise: widget.exercise,
              unit: widget.unit,
              weight: _entry(orSuggested: true).weight,
              enteredWeight: _entry().weight,
              fill: canEdit ? _fill : null,
            ),
            details: unbroken(_details(l10n)),
            color: context.c.mu,
          ),
        ],
      ),
    );
  }

  /// The tag, the target and last time, the fields and the tick. A tap on
  /// the tag of a logged set folds it back to its line.
  Widget _fieldsRow(AppLocalizations l10n) {
    final previous = _line.reference;
    final carried = _carried;
    final picked = _picked;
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
        Expanded(child: _TargetAndLastTime(row: widget)),
        if (_line.logged case final logged? when _isRecord(logged)) ...[
          const RecordMedal(),
          const SizedBox(width: 4),
        ],
        gap,
        if (_isChoice)
          ChoiceField(
            controller: _weight,
            scale: widget.sheet.slot?.choiceScale ?? const ChoiceScale(),
            width: SetColumns.weightFor(hasRir: hasRir),
            hint: previous?.weightText,
            suggested: _choiceTip?.value,
            isEnabled: canEdit,
            isDone: _isLogged,
            onChanged: _edited,
          )
        else
          SetField(
            controller: _weight,
            width: SetColumns.weightFor(hasRir: hasRir),
            hint: _weightHint(
              l10n,
              picked != null
                  ? picked.weightText ?? _loadText(picked.weight)
                  : carried != null
                  ? _number(carried)
                  : previous?.weightText ?? _loadText(previous?.weight),
            ),
            kind: _isText ? SetFieldKind.text : SetFieldKind.decimal,
            isEnabled: canEdit,
            isDone: _isLogged,
            onChanged: _edited,
            onLeft: _left,
          ),
        // An exercise logged by time has no count to type.
        if (!_isTime) ...[
          gap,
          SetField(
            controller: _count,
            width: SetColumns.countFor(hasRir: hasRir),
            hint: _isHold
                ? l10n.secondsShort(
                    _line.planned?.holdSeconds ?? previous?.seconds ?? 0,
                  )
                : (picked != null ? picked.reps : previous?.reps)?.toString() ??
                      '',
            isEnabled: canEdit,
            isDone: _isLogged,
            onChanged: _edited,
            onLeft: _left,
          ),
        ],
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
              onChanged: _edited,
              onLeft: _left,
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

  /// The next harder value of the list, when last time's set reached the
  /// top of its rep range.
  ChoiceTip? get _choiceTip {
    final scale = widget.sheet.slot?.choiceScale;
    if (!_isChoice || scale == null) return null;
    return choiceTipOf(scale, planned: _line.planned, previous: _line.previous);
  }

  /// The plan's details of the set, a percentage of the one-rep max with
  /// what it comes to. It is left out while the tip under the row says it.
  String _planDetails(AppLocalizations l10n, PlannedSet planned) {
    final workoutId = widget.workoutId;
    if (planned.percent == null || workoutId == null) {
      return setDetails(l10n, planned);
    }
    final key = (workoutId: workoutId, sheetKey: widget.sheet.key);
    if (!widget.isReadOnly && isNextLine(widget.sheet, _line)) {
      final tip = tipOfLine(ref.watch(sheetTipsProvider(key)), _line);
      if (tip?.reason == TipReason.percent) {
        return setDetails(l10n, planned, percent: (_) => '');
      }
    }
    final load = ref.watch(sheetPercentLoadProvider(key));
    return setDetails(
      l10n,
      planned,
      percent: (percent) =>
          percentText(l10n, percent, load: load, unit: widget.unit),
    );
  }

  /// What the plan adds about the set, and the rest taken after it.
  String _details(AppLocalizations l10n) {
    final planned = _line.planned;
    final rest = _line.logged?.restSecondsActual;
    return [
      if (planned != null) _planDetails(l10n, planned),
      if (rest != null && rest > 0)
        l10n.restTaken(formatClock(Duration(seconds: rest))),
    ].where((part) => part.isNotEmpty).join(' · ');
  }
}

/// The line under a set's fields: the plan's details of the set, and the
/// two places other features fill in ([SetRowSlots]) — a tip above the
/// details and a button at the end.
class _UnderRow extends ConsumerWidget {
  const _UnderRow({
    required this.row,
    required this.details,
    required this.color,
  });

  final SetRowContext row;
  final String details;
  final Color color;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final slots = ref.watch(setRowSlotsProvider);
    final tip = slots.tip?.call(context, row);
    final plates = slots.plates?.call(context, row);
    if (tip == null && plates == null && details.isEmpty) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.only(
        left: SetColumns.tag + SetColumns.gap,
        top: 4,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ?tip,
                if (details.isNotEmpty)
                  Text(details, style: AppText.caption.copyWith(color: color)),
              ],
            ),
          ),
          ?plates,
        ],
      ),
    );
  }
}

class _TargetAndLastTime extends ConsumerWidget {
  const _TargetAndLastTime({required this.row});

  final SetRow row;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final scale = ref.watch(effortScaleProvider);
    final c = context.c;
    final planned = row.line.planned;
    final target = planned == null
        ? ''
        : targetLabel(
            l10n,
            planned,
            scale: scale,
            effortIsLimit: _isEasyWeek(ref, row),
          );
    final last = lastTimeOfSet(l10n, row);
    final targetLine = OneLine(
      target,
      style: AppText.bodySm.copyWith(color: c.tx, fontWeight: FontWeight.w600),
    );
    final lastLine = OneLine(
      last,
      style: AppText.caption.copyWith(color: c.mu),
    );
    if (hasLastTimeColumn(context)) {
      return Row(
        children: [
          Expanded(child: targetLine),
          Expanded(child: lastLine),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (target.isNotEmpty) targetLine,
        if (last.isNotEmpty) lastLine,
      ],
    );
  }
}

/// What was done in the set of [row] last time; empty without one.
String lastTimeOfSet(AppLocalizations l10n, SetRow row) {
  final previous = row.line.previous;
  if (previous == null) return '';
  return doneLabel(
    l10n,
    previous,
    row.sheet.inputMode,
    row.unit,
    isBodyweight: isBodyweightExercise(row.exercise),
  );
}

/// The row is in an intro or a deload week, marked or (with tips on)
/// guessed: its effort target reads as a limit.
bool _isEasyWeek(WidgetRef ref, SetRow row) {
  final workoutId = row.workoutId;
  if (workoutId == null) return false;
  if (ref.watch(workoutWeekKindProvider(workoutId)).isEasy) return true;
  final key = (workoutId: workoutId, sheetKey: row.sheet.key);
  return ref.watch(sheetTipsProvider(key)).easyWeek != null;
}
