import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../domain/builtin/program_categories.dart';
import '../../../domain/catalogue/plan_filter.dart';
import '../../../domain/catalogue/plan_offer.dart';
import '../../../domain/profile/training_profile.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../common/choices/check_rows.dart';
import '../../common/choices/choice_group.dart';
import '../../common/choices/choice_sheet.dart';
import '../../common/stats/stats_widgets.dart';
import '../../generate/smart_labels.dart' show levelLabel;
import 'offer_text.dart';

/// Opens the filters of the ready-made plans over [filter] and gives back
/// the filter to show, or `null` when the lifter left without choosing.
/// Its query stays as it is.
Future<PlanFilter?> showPlanFilterSheet(
  BuildContext context, {
  required PlanFilter filter,
  required List<PlanOffer> offers,
}) => showChoiceSheet<PlanFilter>(
  context,
  builder: (context) => _FilterPage(initial: filter, offers: offers),
);

class _FilterPage extends StatefulWidget {
  const _FilterPage({required this.initial, required this.offers});

  final PlanFilter initial;
  final List<PlanOffer> offers;

  @override
  State<_FilterPage> createState() => _FilterPageState();
}

class _FilterPageState extends State<_FilterPage> {
  late var _draft = widget.initial;

  void _set(PlanFilter draft) => setState(() => _draft = draft);

  int _count(PlanFilter filter) => filter.of(widget.offers).length;

  /// Every number of training days a week some plan has.
  late final _days = <int>{
    for (final offer in widget.offers)
      if (offer.daysPerWeek case final days?)
        for (var count = days.fewest; count <= days.most; count++) count,
  }.toList()..sort();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Material(
      type: MaterialType.transparency,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SheetHeader(
            title: l10n.choiceFilter,
            leading: TextButton(
              key: const Key('plan_filter_reset'),
              onPressed: () => _set(PlanFilter(query: _draft.query)),
              child: Text(l10n.choiceReset),
            ),
            trailing: TextButton(
              key: const Key('plan_filter_done'),
              onPressed: () => closeChoiceSheet(context, _draft),
              child: Text(l10n.libDone),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              children: _choices(l10n),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: FilledButton(
                key: const Key('plan_filter_show'),
                onPressed: () => closeChoiceSheet(context, _draft),
                child: Text(l10n.ppShowResults(_count(_draft))),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _choices(AppLocalizations l10n) => [
    ChoiceLabel(l10n.ppType),
    _ticks<ProgramType>(
      'plan_type',
      ProgramType.values,
      selected: _draft.types,
      labelOf: (type) => typeText(l10n, type),
      withPicked: (types) => _draft.copyWith(types: types),
    ),
    ChoiceLabel(l10n.ppDays),
    _ticks<int>(
      'plan_days',
      _days,
      selected: _draft.days,
      labelOf: l10n.rtDayCount,
      withPicked: (days) => _draft.copyWith(days: days),
    ),
    ChoiceLabel(l10n.profileLevel),
    _ticks<ExperienceLevel>(
      'plan_level',
      ExperienceLevel.values,
      selected: _draft.levels,
      labelOf: (level) => levelLabel(l10n, level),
      withPicked: (levels) => _draft.copyWith(levels: levels),
    ),
    ChoiceLabel(l10n.ppFor),
    SegmentedPicker<ProgramAudience>(
      key: const Key('plan_filter_audience'),
      values: ProgramAudience.values,
      selected: _draft.audience ?? ProgramAudience.all,
      height: 36,
      keyOf: (audience) => Key('plan_audience_${audience.name}'),
      labelOf: (audience) => switch (audience) {
        ProgramAudience.all => l10n.ppForAnyone,
        ProgramAudience.women => l10n.ppForWomen,
        ProgramAudience.men => l10n.ppForMen,
      },
      onChanged: (audience) => _set(
        _draft.copyWith(
          audience: () => audience == ProgramAudience.all ? null : audience,
        ),
      ),
    ),
  ];

  /// Values to tick, any number of them. Beside each is how many plans it
  /// finds on its own with the other filters, so the count does not change
  /// with what is ticked next to it.
  Widget _ticks<T extends Object>(
    String key,
    List<T> values, {
    required Set<T> selected,
    required String Function(T value) labelOf,
    required PlanFilter Function(Set<T> picked) withPicked,
  }) => CheckRows<T>(
    keyPrefix: key,
    values: values,
    isOn: selected.contains,
    labelOf: labelOf,
    trailingOf: (value) => Padding(
      padding: const EdgeInsets.only(right: 12),
      child: Text(
        '${_count(withPicked({value}))}',
        style: AppText.bodyLg.copyWith(color: context.c.mu),
      ),
    ),
    onTap: (value) => _set(
      withPicked(
        selected.contains(value)
            ? selected.difference({value})
            : {...selected, value},
      ),
    ),
  );
}
