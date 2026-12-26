import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../data/providers.dart';
import '../../domain/cardio/cardio_modality.dart';
import '../../domain/cardio/cardio_session.dart';
import '../../domain/week_plan/calendar_day.dart';
import '../../domain/week_planner/activity_picks.dart';
import '../../domain/week_planner/day_planning.dart';
import '../../domain/week_planner/planned_session.dart';
import '../../l10n/generated/app_localizations.dart';
import '../cardio/cardio.dart';
import '../common/stats/stats_widgets.dart';
import 'activity_day_row.dart';
import 'activity_text.dart';
import 'activity_what.dart';
import 'lifting_choice.dart';
import 'planner_providers.dart';
import 'planner_text.dart';
import 'proposal_card.dart';

/// How many days ahead, today included, an activity can be planned.
const activityDays = 8;

/// A sheet to plan an activity of the lifter's own, or to change or
/// remove [existing]: what, when, how far or long and how hard, just that
/// day or every week. A few taps: what, a day, save. What offers first
/// the activities the lifter does (`activityChoices`), the rest behind
/// "More activities". [day] is the day it opens on, else tomorrow,
/// shown in full; a day further than a week out offers the days of its
/// week. Lifting can be a free workout, a Smart workout or one of the
/// lifter's routines. Save stays at the bottom while the rest scrolls.
///
/// Once saved, the first proposal about the program it raises is
/// offered (`offerProposalFor`).
Future<void> showActivitySheet(
  BuildContext context, {
  PlannedSession? existing,
  CalendarDay? day,
}) async {
  final saved = await showModalBottomSheet<PlannedSession>(
    context: context,
    isScrollControlled: true,
    useRootNavigator: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (context) => _ActivitySheet(existing: existing, day: day),
  );
  if (saved == null || !context.mounted) return;
  await offerProposalFor(context, saved.seriesId ?? saved.id);
}

class _ActivitySheet extends ConsumerStatefulWidget {
  const _ActivitySheet({this.existing, this.day});

  final PlannedSession? existing;
  final CalendarDay? day;

  @override
  ConsumerState<_ActivitySheet> createState() => _ActivitySheetState();
}

class _ActivitySheetState extends ConsumerState<_ActivitySheet> {
  late final CalendarDay _today = CalendarDay.of(ref.read(clockProvider)());
  late ActivityPick _pick = switch (widget.existing?.activity) {
    final activity? => ActivityPick.ofPlan(activity),
    null => const ActivityPick.cardio(CardioModality.outdoorRun),
  };
  ActivityType get _type => _pick.plannedType;
  late CalendarDay _day =
      widget.existing?.day ?? widget.day ?? _today.addDays(1);
  late Effort _effort = widget.existing?.activity?.effort ?? Effort.moderate;
  late ActivityImportance _importance =
      widget.existing?.activity?.importance ?? ActivityImportance.routine;

  /// A new one repeats every week; for a week of a series, the change is
  /// for every week.
  bool _weekly = false;
  late StrengthPlan? _lifting = widget.existing?.strength;
  late String? _liftingName = _lifting?.routineId == null
      ? null
      : widget.existing?.title;
  late final List<CalendarDay> _days = plannableDays(
    _today,
    widget.existing?.day ?? widget.day ?? _today.addDays(1),
    ahead: activityDays - 1,
  );
  late final _km = TextEditingController(
    text: _number(widget.existing?.activity?.distanceKm),
  );
  late final _minutes = TextEditingController(
    text: widget.existing?.minutes?.toString() ?? '',
  );
  late final _name = TextEditingController(text: widget.existing?.title);

  /// The session built from blocks on the web, until the lifter lets go of
  /// it; its length is then the blocks'.
  late CardioItem? _built = switch (widget.existing?.cardio) {
    final cardio? when cardio.built != null => cardio,
    _ => null,
  };

  @override
  void dispose() {
    _km.dispose();
    _minutes.dispose();
    _name.dispose();
    super.dispose();
  }

  bool get _hasDistance => _pick.hasDistance;

  bool get _named =>
      _type == ActivityType.sport || _type == ActivityType.hardDay;

  bool get _ofSeries => widget.existing?.seriesId != null;

  /// The blocks, on an activity that is done as cardio.
  CardioSession? get _blocks =>
      ActivityPlan(
            type: _type,
            modality: _pick.plannedModality,
          ).cardioModality ==
          null
      ? null
      : _built?.built;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final label = AppText.caption.copyWith(color: c.mu);
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Flexible(
            child: ListView(
              key: const ValueKey('act_sheet'),
              shrinkWrap: true,
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              children: [
                Text(
                  widget.existing == null ? l10n.paAdd : l10n.paEditTitle,
                  style: AppText.section.copyWith(color: c.tx),
                ),
                const SizedBox(height: 14),
                Text(l10n.paWhat, style: label),
                const SizedBox(height: 6),
                ActivityWhat(
                  selected: _pick,
                  onChanged: (pick) => setState(() => _pick = pick),
                ),
                const SizedBox(height: 14),
                Text(l10n.paWhen, style: label),
                const SizedBox(height: 6),
                ActivityDayRow(
                  days: _days,
                  selected: _day,
                  today: _today,
                  onChanged: (day) => setState(() => _day = day),
                ),
                ..._details(l10n, label),
                ..._removeButtons(l10n),
              ],
            ),
          ),
          SafeArea(
            top: false,
            minimum: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
              child: FilledButton(
                key: const ValueKey('act_save'),
                onPressed: _save,
                child: Text(l10n.paSave),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Lifting's workout, how far, how long, how hard, how much it
  /// matters and how often.
  List<Widget> _details(AppLocalizations l10n, TextStyle label) {
    final isRest = _type == ActivityType.rest;
    return [
      if (_type == ActivityType.strength) ...[
        const SizedBox(height: 14),
        LiftingRow(
          plan: _lifting,
          routineName: _liftingName,
          onChanged: (plan, name) => setState(() {
            _lifting = plan;
            _liftingName = name;
          }),
        ),
      ],
      if (!isRest) ...[
        const SizedBox(height: 14),
        Row(
          children: [
            if (_hasDistance) ...[
              Expanded(child: _field('act_km', _km, l10n.paDistance)),
              const SizedBox(width: 12),
            ],
            Expanded(
              child: switch (_blocks) {
                final blocks? => Text(l10n.paByItsBlocks(blocks.minutes)),
                null => _field('act_min', _minutes, l10n.paDuration),
              },
            ),
          ],
        ),
        if (_blocks case final blocks?) ...[
          const SizedBox(height: 14),
          PlannedBlocks(segments: blocks.segments),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              key: const ValueKey('act_remove_blocks'),
              onPressed: () => setState(() => _built = null),
              style: TextButton.styleFrom(padding: EdgeInsets.zero),
              child: Text(l10n.paRemoveBlocks),
            ),
          ),
        ],
        if (_named) ...[
          const SizedBox(height: 12),
          TextField(
            key: const ValueKey('act_name'),
            controller: _name,
            decoration: InputDecoration(labelText: l10n.paName),
          ),
        ],
        ..._effortAndImportance(l10n, label),
      ],
      if (widget.existing == null || _ofSeries) ...[
        const SizedBox(height: 14),
        Text(l10n.paHowOften, style: label),
        const SizedBox(height: 6),
        SegmentedPicker<bool>(
          key: const ValueKey('act_repeat'),
          values: const [false, true],
          selected: _weekly,
          keyOf: (weekly) => ValueKey(weekly ? 'act_weekly' : 'act_once'),
          labelOf: (weekly) => weekly
              ? l10n.paRepeat(plannerWeekdayLong(l10n, _day))
              : _ofSeries
              ? l10n.paThisOne
              : l10n.paOnce,
          onChanged: (weekly) => setState(() => _weekly = weekly),
        ),
      ],
    ];
  }

  List<Widget> _effortAndImportance(AppLocalizations l10n, TextStyle label) => [
    const SizedBox(height: 14),
    Text(l10n.paHowHard, style: label),
    const SizedBox(height: 6),
    SegmentedButton<Effort>(
      key: const ValueKey('act_effort'),
      showSelectedIcon: false,
      segments: [
        for (final effort in Effort.values)
          ButtonSegment(
            value: effort,
            label: Text(
              effortText(l10n, effort),
              key: ValueKey('act_effort_${effort.name}'),
            ),
          ),
      ],
      selected: {_effort},
      onSelectionChanged: (picked) => setState(() => _effort = picked.first),
    ),
    const SizedBox(height: 14),
    Text(l10n.paMatters, style: label),
    const SizedBox(height: 6),
    SegmentedPicker<ActivityImportance>(
      key: const ValueKey('act_importance'),
      values: ActivityImportance.values,
      selected: _importance,
      labelOf: (value) => importanceText(l10n, value),
      onChanged: (value) => setState(() => _importance = value),
    ),
    const SizedBox(height: 4),
    Text(importanceHint(l10n, _importance), style: label),
  ];

  List<Widget> _removeButtons(AppLocalizations l10n) {
    final existing = widget.existing;
    if (existing == null) return const [];
    final actions = ref.read(plannerActionsProvider);
    return [
      const SizedBox(height: 12),
      TextButton(
        key: const ValueKey('act_remove'),
        onPressed: () async {
          Navigator.of(context).pop();
          await actions.removeActivity(existing);
        },
        child: Text(_ofSeries ? l10n.paRemoveOnce : l10n.paRemove),
      ),
      if (_ofSeries)
        TextButton(
          key: const ValueKey('act_remove_series'),
          onPressed: () async {
            Navigator.of(context).pop();
            await actions.removeActivity(existing, everyWeek: true);
          },
          child: Text(l10n.paRemoveSeries),
        ),
    ];
  }

  Widget _field(String key, TextEditingController controller, String label) =>
      TextField(
        key: ValueKey(key),
        controller: controller,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(labelText: label),
      );

  Future<void> _save() async {
    final actions = ref.read(plannerActionsProvider);
    final isRest = _type == ActivityType.rest;
    final name = _name.text.trim();
    final existing = widget.existing;
    final activity = ActivityPlan(
      type: _type,
      modality: _pick.plannedModality,
      distanceKm: isRest || !_hasDistance ? null : _parseKm(_km.text),
      effort: isRest ? Effort.easy : _effort,
      importance: isRest ? ActivityImportance.routine : _importance,
      repeat: existing == null && _weekly ? const ActivityRepeat() : null,
      answers: existing?.activity?.answers ?? const {},
    );
    final blocks = _blocks;
    final session = PlannedSession.ofActivity(
      id: existing?.id ?? actions.newId(),
      day: _day,
      order: existing?.day == _day ? existing!.order : 0,
      minutes: isRest
          ? null
          : blocks?.minutes ?? int.tryParse(_minutes.text.trim()),
      title: _named && name.isNotEmpty
          ? name
          : _type == ActivityType.strength
          ? _liftingName
          : null,
      seriesId: existing?.seriesId,
      strength: _lifting,
      cardio: blocks == null
          ? null
          : _built!.copyWith(modality: activity.cardioModality),
      activity: activity,
    );
    Navigator.of(context).pop(session);
    await actions.saveActivity(session, everyWeek: _ofSeries && _weekly);
  }
}

double? _parseKm(String text) {
  final km = double.tryParse(text.trim().replaceAll(',', '.'));
  return km == null || km <= 0 ? null : km;
}

String _number(double? km) => switch (km) {
  null => '',
  final km when km == km.roundToDouble() => km.toInt().toString(),
  final km => km.toString(),
};
