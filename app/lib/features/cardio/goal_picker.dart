import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../domain/cardio/cardio_modality.dart';
import '../../domain/cardio/session_goal.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/cardio_text.dart';
import '../common/formatting.dart';
import '../common/stats/stats_widgets.dart';
import '../common/unit_text.dart';
import 'goal_text.dart';

/// The quick values of a goal of [kind] on [modality]: seconds for a
/// time, metres for a distance.
List<num> goalPresets(
  SessionGoalKind kind,
  CardioModality modality,
  DistanceUnit unit,
) => switch (kind) {
  SessionGoalKind.none => const [],
  SessionGoalKind.time => [for (final m in timeGoalMinutes) m * 60],
  SessionGoalKind.distance => distanceGoalPresets(modality, unit),
};

/// A goal to set: Time or Distance (where the activity covers one), its
/// quick values side by side and a field for any other value. Tells
/// [onChanged] the goal it stands at, `null` while the typed value is
/// not a number above zero.
class GoalPicker extends StatefulWidget {
  const GoalPicker({
    required this.modality,
    required this.unit,
    required this.initial,
    required this.onChanged,
    super.key,
  });

  final CardioModality modality;
  final DistanceUnit unit;

  /// The goal to open on; no goal opens on the middle time.
  final SessionGoal initial;
  final ValueChanged<SessionGoal?> onChanged;

  @override
  State<GoalPicker> createState() => _GoalPickerState();
}

class _GoalPickerState extends State<GoalPicker> {
  late SessionGoalKind _kind = widget.initial.isOpen
      ? SessionGoalKind.time
      : widget.initial.kind;

  /// The quick value picked; `null` while a typed one counts.
  num? _preset;
  final _field = TextEditingController();

  CardioModality get _modality => widget.modality;

  List<num> get _presets => goalPresets(_kind, _modality, widget.unit);

  bool _opened = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_opened) return;
    _opened = true;
    final goal = widget.initial;
    if (goal.isOpen) {
      _preset = _presets[1];
    } else if (_presets.contains(goal.value)) {
      _preset = goal.value;
    } else {
      _field.text = _typed(goal, AppLocalizations.of(context).localeName);
    }
  }

  @override
  void dispose() {
    _field.dispose();
    super.dispose();
  }

  bool get _inMetres => countsInMetres(_modality);

  /// [goal] as it is typed: minutes, metres or the lifter's unit.
  String _typed(SessionGoal goal, String locale) {
    return switch (goal.kind) {
      SessionGoalKind.none => '',
      SessionGoalKind.time => formatNumber(goal.value / 60, locale),
      SessionGoalKind.distance =>
        _inMetres
            ? '${goal.value.round()}'
            : distanceNumber(goal.value, widget.unit, locale),
    };
  }

  SessionGoal? get _goal {
    final preset = _preset;
    if (preset != null) {
      return _kind == SessionGoalKind.time
          ? SessionGoal.time(preset.round())
          : SessionGoal.distance(preset);
    }
    final typed = parseNumber(_field.text);
    if (typed == null || typed <= 0) return null;
    return _kind == SessionGoalKind.time
        ? SessionGoal.time((typed * 60).round())
        : SessionGoal.distance(
            _inMetres ? typed.round() : widget.unit.toMeters(typed),
          );
  }

  void _changed() => widget.onChanged(_goal);

  void _pickKind(SessionGoalKind kind) {
    setState(() {
      _kind = kind;
      _preset = _presets[1];
      _field.clear();
    });
    _changed();
  }

  void _pickPreset(num? value) {
    setState(() {
      _preset = value;
      _field.clear();
    });
    _changed();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final isTime = _kind == SessionGoalKind.time;
    final kinds = [
      SessionGoalKind.time,
      if (allowsGoal(_modality, SessionGoalKind.distance))
        SessionGoalKind.distance,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (kinds.length > 1) ...[
          SegmentedPicker<SessionGoalKind>(
            key: const Key('cardio_goal_kind'),
            values: kinds,
            selected: _kind,
            labelOf: (k) => k == SessionGoalKind.time
                ? l10n.cardioGoalTime
                : l10n.cardioGoalDistance,
            onChanged: _pickKind,
          ),
          const SizedBox(height: 10),
        ],
        SegmentedPicker<num?>(
          key: const Key('cardio_goal_presets'),
          values: _presets,
          selected: _preset,
          labelOf: (v) => isTime
              ? goalTime(l10n, v!.round())
              : goalDistance(l10n, v!, _modality, widget.unit),
          onChanged: _pickPreset,
        ),
        const SizedBox(height: 10),
        TextField(
          key: const Key('cardio_goal_field'),
          controller: _field,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          onChanged: (_) {
            setState(() => _preset = null);
            _changed();
          },
          decoration: InputDecoration(
            labelText: isTime
                ? l10n.cardioGoalMinutesField
                : l10n.cardioGoalDistanceField(
                    _inMetres
                        ? l10n.unitMeters('').trim()
                        : widget.unit.shownIn(l10n.localeName),
                  ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          l10n.cardioGoalWayLine,
          style: AppText.secondary.copyWith(color: c.mu),
        ),
      ],
    );
  }
}
