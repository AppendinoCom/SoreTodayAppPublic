import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../app/theme.dart';
import '../../data/body_weight_providers.dart';
import '../../data/prefs_provider.dart';
import '../../data/providers.dart';
import '../../domain/body_weight/body_weight.dart';
import '../../domain/settings/app_prefs.dart';
import '../../domain/week_plan/calendar_day.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/proposal_day.dart' show healthStoreName;
import '../common/unit_text.dart';
import 'body_weight_text.dart';

/// Opens the sheet that logs a weigh-in or, given [weighIn], changes or
/// deletes it. Gives back `true` when the weigh-in was deleted. A weight
/// from the health store is not changed here: the sheet logs a typed one
/// for its day, which then wins the day.
Future<bool?> showWeighInSheet(BuildContext context, {WeighIn? weighIn}) =>
    showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useRootNavigator: true,
      useSafeArea: true,
      builder: (context) => _WeighInSheet(weighIn),
    );

class _WeighInSheet extends ConsumerStatefulWidget {
  const _WeighInSheet(this.weighIn);

  final WeighIn? weighIn;

  @override
  ConsumerState<_WeighInSheet> createState() => _WeighInSheetState();
}

class _WeighInSheetState extends ConsumerState<_WeighInSheet> {
  /// A typed weigh-in being changed; `null` for a new one.
  late final WeighIn? _edited = switch (widget.weighIn) {
    final weighIn? when !weighIn.isFromHealth => weighIn,
    _ => null,
  };

  late final CalendarDay _today = CalendarDay.of(ref.read(clockProvider)());
  late CalendarDay _day = widget.weighIn?.day ?? _today;
  late final _weight = TextEditingController(text: _startText());
  var _showError = false;

  /// The weight shown at first: the one edited, else the latest one.
  String _startText() {
    final kilograms =
        widget.weighIn?.kilograms ??
        ref.read(latestBodyWeightProvider)?.kilograms;
    if (kilograms == null) return '';
    final unit = ref.read(prefsProvider).value?.weightUnit;
    return NumberFormat(
      '0.0',
      'en',
    ).format((unit ?? const AppPrefs().weightUnit).fromKg(kilograms));
  }

  @override
  void dispose() {
    _weight.dispose();
    super.dispose();
  }

  Future<void> _pickDay() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _day.at(12, 0),
      firstDate: DateTime(1990),
      lastDate: _today.at(12, 0),
    );
    if (picked != null) setState(() => _day = CalendarDay.of(picked));
  }

  Future<void> _save() async {
    final shown = parseBodyWeight(_weight.text);
    if (shown == null) {
      setState(() => _showError = true);
      return;
    }
    final unit =
        ref.read(prefsProvider).value?.weightUnit ??
        const AppPrefs().weightUnit;
    final weighIn = WeighIn(
      id: _edited?.id ?? ref.read(weighInIdProvider)(),
      day: _day,
      kilograms: unit.toKg(shown),
    );
    await ref.read(bodyWeightRepositoryProvider).save(weighIn);
    if (mounted) Navigator.of(context).pop(false);
  }

  Future<void> _delete() async {
    await ref.read(bodyWeightRepositoryProvider).delete(_edited!.id);
    if (mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final unit =
        (ref.watch(prefsProvider).value ?? const AppPrefs()).weightUnit;
    // Only a typed weigh-in gives way; the store's weight of that day
    // stays in the store, and the typed one wins the day.
    final weighIns = ref.watch(typedWeighInsProvider).value ?? const [];
    final replaces = weighIns.any(
      (other) => other.day == _day && other.id != _edited?.id,
    );
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                _edited == null ? l10n.bodyNewTitle : l10n.bodyEditTitle,
                style: AppText.detailTitle.copyWith(color: c.tx, fontSize: 22),
              ),
              if (widget.weighIn?.isFromHealth ?? false) ...[
                const SizedBox(height: 6),
                Text(
                  l10n.hbSheetFromStore(healthStoreName(l10n)),
                  key: const Key('weigh_in_from_health'),
                  style: AppText.secondary.copyWith(color: c.mu),
                ),
              ],
              const SizedBox(height: 16),
              TextField(
                key: const Key('weigh_in_weight'),
                controller: _weight,
                autofocus: true,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                onSubmitted: (_) => _save(),
                decoration: InputDecoration(
                  labelText: l10n.bodyWeightField(
                    unit.shownIn(l10n.localeName),
                  ),
                  suffixText: unit.shownIn(l10n.localeName),
                  errorText: _showError ? l10n.bodyInvalid : null,
                ),
              ),
              const SizedBox(height: 8),
              ListTile(
                key: const Key('weigh_in_day'),
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.event_rounded, color: c.mu),
                title: Text(
                  l10n.bodyDate,
                  style: AppText.secondary.copyWith(color: c.mu),
                ),
                subtitle: Text(
                  weighInDay(l10n, _day, _today),
                  style: AppText.cardTitleSm.copyWith(color: c.tx),
                ),
                trailing: Icon(Icons.chevron_right_rounded, color: c.li),
                onTap: _pickDay,
              ),
              if (replaces)
                Text(
                  l10n.bodyReplaces,
                  style: AppText.caption.copyWith(color: c.am),
                ),
              const SizedBox(height: 12),
              FilledButton(
                key: const Key('weigh_in_save'),
                onPressed: _save,
                child: Text(l10n.bodySave),
              ),
              if (_edited != null)
                TextButton(
                  key: const Key('weigh_in_delete'),
                  onPressed: _delete,
                  style: TextButton.styleFrom(foregroundColor: c.rd),
                  child: Text(l10n.bodyDelete),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Opens the sheet that sets the lifter's goal weight or takes it away.
Future<void> showGoalSheet(BuildContext context) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  useRootNavigator: true,
  useSafeArea: true,
  builder: (context) => const _GoalSheet(),
);

class _GoalSheet extends ConsumerStatefulWidget {
  const _GoalSheet();

  @override
  ConsumerState<_GoalSheet> createState() => _GoalSheetState();
}

class _GoalSheetState extends ConsumerState<_GoalSheet> {
  late final AppPrefs _prefs =
      ref.read(prefsProvider).value ?? const AppPrefs();
  late final _goal = TextEditingController(
    text: _prefs.bodyWeightGoal == null
        ? ''
        : NumberFormat(
            '0.0',
            'en',
          ).format(_prefs.weightUnit.fromKg(_prefs.bodyWeightGoal!)),
  );
  var _showError = false;

  @override
  void dispose() {
    _goal.dispose();
    super.dispose();
  }

  Future<void> _set(double? kilograms) async {
    await ref
        .read(prefsProvider.notifier)
        .set(AppPrefs.keyBodyWeightGoal, kilograms);
    if (mounted) Navigator.of(context).pop();
  }

  void _save() {
    final shown = parseBodyWeight(_goal.text);
    if (shown == null) {
      setState(() => _showError = true);
    } else {
      _set(_prefs.weightUnit.toKg(shown));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final unit = _prefs.weightUnit;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.bodyGoalTitle,
                style: AppText.detailTitle.copyWith(color: c.tx, fontSize: 22),
              ),
              const SizedBox(height: 6),
              Text(
                l10n.bodyGoalHint,
                style: AppText.bodySm.copyWith(color: c.mu),
              ),
              const SizedBox(height: 16),
              TextField(
                key: const Key('body_goal_field'),
                controller: _goal,
                autofocus: true,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                onSubmitted: (_) => _save(),
                decoration: InputDecoration(
                  labelText: l10n.bodyWeightField(
                    unit.shownIn(l10n.localeName),
                  ),
                  suffixText: unit.shownIn(l10n.localeName),
                  errorText: _showError ? l10n.bodyInvalid : null,
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                key: const Key('body_goal_save'),
                onPressed: _save,
                child: Text(l10n.bodySave),
              ),
              if (_prefs.bodyWeightGoal != null)
                TextButton(
                  onPressed: () => _set(null),
                  style: TextButton.styleFrom(foregroundColor: c.rd),
                  child: Text(l10n.bodyGoalClear),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
