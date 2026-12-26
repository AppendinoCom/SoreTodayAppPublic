import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../data/cardio_providers.dart';
import '../../domain/cardio/cardio_modality.dart';
import '../../domain/cardio/cardio_prefs.dart';
import '../../domain/cardio/session_builder.dart';
import '../common/choices/choice_group.dart';
import '../common/choices/stepper_row.dart';
import '../common/sentence_case.dart';
import '../common/unsaved_changes.dart';
import '../../l10n/generated/app_localizations.dart';
import 'cardio_activities_row.dart';
import 'cardio_choice.dart';
import 'cardio_labels.dart';
import 'cardio_shape_rows.dart';

/// Opens the sheet with the cardio settings: goal, running focus, the
/// weekly target, the two kinds of cardio (after lifting, on its own)
/// and the activities the lifter does.
Future<void> showCardioSettingsSheet(BuildContext context) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useRootNavigator: true,
      useSafeArea: true,
      builder: (context) => const _CardioSettingsSheet(),
    );

class _CardioSettingsSheet extends ConsumerStatefulWidget {
  const _CardioSettingsSheet();

  @override
  ConsumerState<_CardioSettingsSheet> createState() => _SheetState();
}

class _SheetState extends ConsumerState<_CardioSettingsSheet> {
  late final CardioPrefs _saved =
      ref.read(cardioPrefsProvider).value ?? const CardioPrefs();
  late CardioPrefs _prefs = _saved;

  void _change(CardioPrefs prefs) => setState(() => _prefs = prefs);

  var _saving = false;

  Future<void> _save() async {
    _saving = true;
    await ref.read(cardioPrefsProvider.notifier).save(_prefs);
    if (mounted) Navigator.of(context).pop();
  }

  /// Swiped down with changes: they are kept, as a tap on Save would.
  Future<void> _keep() async {
    if (_saving) return;
    await ref.read(cardioPrefsProvider.notifier).save(_prefs);
  }

  /// Turning an activity off clears it as a preference.
  void _skip(Set<CardioModality> skipped) {
    CardioShape clear(CardioShape shape) => skipped.contains(shape.activity)
        ? shape.copyWith(activity: () => null)
        : shape;
    _change(
      _prefs.copyWith(
        skipped: skipped,
        afterLifting: clear(_prefs.afterLifting),
        standalone: clear(_prefs.standalone),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final available = _prefs.doneOf(ref.watch(gymCardioProvider));
    final activities = [
      for (final m in CardioModality.values)
        if (available.contains(m)) m,
    ];
    return UnsavedChangesGuard(
      isDirty: _prefs != _saved,
      onSave: _save,
      onSwipedAway: _keep,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.cardioSettingsTitle,
              style: AppText.section.copyWith(color: c.tx),
            ),
            _Label(l10n.cardioGoal),
            CardioChoice<CardioGoal>(
              title: l10n.cardioGoal,
              values: CardioGoal.values,
              selected: _prefs.goal,
              labelOf: (g) => goalLabel(l10n, g),
              onChanged: (g) => _change(_prefs.copyWith(goal: g)),
            ),
            _Label(l10n.cardioFocus),
            CardioChoice<RunFocus>(
              title: l10n.cardioFocus,
              values: RunFocus.values,
              selected: _prefs.focus,
              labelOf: (f) => focusLabel(l10n, f),
              onChanged: (f) => _change(_prefs.copyWith(focus: f)),
            ),
            _Label(l10n.cardioYourWeek),
            ..._week(l10n, activities),
            _Label(l10n.cardioActivitiesIDo),
            CardioActivitiesRow(skipped: _prefs.skipped, onChanged: _skip),
            Padding(
              padding: const EdgeInsets.fromLTRB(2, 6, 0, 0),
              child: Text(
                l10n.cardioActivitiesIDoLine,
                style: AppText.caption.copyWith(color: c.mu),
              ),
            ),
            const SizedBox(height: 20),
            FilledButton(
              key: const Key('cardio_settings_save'),
              onPressed: _save,
              child: Text(l10n.cardioSave),
            ),
          ],
        ),
      ),
    );
  }

  /// The weekly target and the two kinds of cardio that make it.
  List<Widget> _week(AppLocalizations l10n, List<CardioModality> activities) {
    final none = !_prefs.plansCardio;
    return [
      ChoiceGroup(
        children: [
          StepperRow<int>(
            key: const ValueKey('cs_target'),
            label: l10n.cardioWeeklyTarget,
            hint: none ? l10n.cardioNoCardioPlanned : null,
            values: weeklyTargets,
            value: _prefs.weeklyMinutes,
            labelOf: (m) =>
                m == 0 ? l10n.cardioTargetNone : l10n.cardioMinutes(m),
            onChanged: (m) => _change(_prefs.copyWith(weeklyMinutes: m)),
          ),
        ],
      ),
      if (_prefs.weeklyMinutes > 0) ...[
        const SizedBox(height: 12),
        CardioShapeRows(
          keyName: 'cs_after',
          title: l10n.cardioAfterLifting,
          hint: l10n.cardioAfterLiftingHint,
          shape: _prefs.afterLifting,
          lengths: afterLiftingLengths,
          activities: activities,
          onChanged: (s) => _change(_prefs.copyWith(afterLifting: s)),
        ),
        const SizedBox(height: 12),
        CardioShapeRows(
          keyName: 'cs_standalone',
          title: l10n.cardioStandalone,
          hint: l10n.cardioStandaloneHint,
          shape: _prefs.standalone,
          lengths: standaloneLengths,
          activities: activities,
          onChanged: (s) => _change(_prefs.copyWith(standalone: s)),
        ),
      ],
    ];
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(2, 16, 0, 8),
    child: Text(
      text.upperIn(context),
      style: AppText.eyebrow.copyWith(color: context.c.mu),
    ),
  );
}
