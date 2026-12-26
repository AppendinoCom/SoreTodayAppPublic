import 'package:material_ui/material_ui.dart';

import '../../domain/generator/session_target.dart';
import '../../domain/generator/workout_focus.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/choices/check_rows.dart';
import '../common/choices/choice_group.dart';
import '../common/choices/choice_sheet.dart';
import '../common/choices/value_row.dart';
import '../common/option_sheet.dart';
import '../common/stats/muscle_labels.dart';
import 'generate_widgets.dart' show focusLabel;
import 'smart_sheets.dart';

/// The split days the lifter can ask for by name.
const smartFocusDays = [
  WorkoutFocus.fullBody,
  WorkoutFocus.upper,
  WorkoutFocus.lower,
  WorkoutFocus.push,
  WorkoutFocus.pull,
  WorkoutFocus.legs,
];

/// What the session trains, as the "Today" row shows it: Recommended,
/// a split day, or the muscles picked (`Chest, Biceps +1`).
String sessionChoiceLabel(AppLocalizations l10n, SessionChoice choice) =>
    switch (choice) {
      AutoSession() => l10n.smartChoiceAuto,
      SplitSession(:final focus) => focusLabel(l10n, focus),
      MuscleSession(:final muscles) => musclesSummary(l10n, muscles),
    };

/// Up to two muscles by name, then how many more.
String musclesSummary(AppLocalizations l10n, List<String> muscles) {
  if (muscles.isEmpty) return l10n.smartMusclesNone;
  final names = [for (final m in muscles.take(2)) muscleLabel(l10n, m)];
  final more = muscles.length - names.length;
  return more == 0
      ? names.join(', ')
      : l10n.smartMusclesMore(names.join(', '), more);
}

/// Asks what to train today: Recommended or a split day (one tap
/// chooses), or muscles picked in a pushed list (Done chooses).
/// `null` when the sheet is left.
Future<SessionChoice?> showSmartFocusSheet(
  BuildContext context,
  SessionChoice current,
) => showChoiceSheet<SessionChoice>(
  context,
  heightFactor: 0.7,
  builder: (_) => _FocusPage(current: current),
);

/// `auto` or a [WorkoutFocus] name: the rows of the first page.
const _auto = 'auto';

class _FocusPage extends StatelessWidget {
  const _FocusPage({required this.current});

  final SessionChoice current;

  bool _isOn(String id) => switch (current) {
    AutoSession() => id == _auto,
    SplitSession(:final focus) => id == focus.name,
    MuscleSession() => false,
  };

  SessionChoice _choiceOf(String id) => id == _auto
      ? const AutoSession()
      : SplitSession(WorkoutFocus.values.byName(id));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final muscles = switch (current) {
      MuscleSession(:final muscles) => muscles,
      _ => const <String>[],
    };
    return Material(
      type: MaterialType.transparency,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SheetHeader(title: l10n.smartChoice),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              children: [
                CheckRows<String>(
                  values: [_auto, for (final d in smartFocusDays) d.name],
                  isOn: _isOn,
                  labelOf: (id) => id == _auto
                      ? l10n.smartChoiceAuto
                      : focusLabel(l10n, WorkoutFocus.values.byName(id)),
                  onTap: (id) => closeChoiceSheet(context, _choiceOf(id)),
                  keyPrefix: 'gen_focus',
                ),
                const SizedBox(height: 16),
                ChoiceGroup(
                  children: [
                    ValueRow(
                      key: const Key('gen_choice_muscles'),
                      label: l10n.smartChoiceMuscles,
                      value: musclesSummary(l10n, muscles),
                      isPlaceholder: muscles.isEmpty,
                      onTap: () => _pickMuscles(context, muscles),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _pickMuscles(BuildContext context, List<String> current) {
    final l10n = AppLocalizations.of(context);
    return pushChoiceList<String>(
      context,
      title: l10n.smartMusclesTitle,
      backLabel: l10n.smartChoice,
      multiple: true,
      selected: current.toSet(),
      onChanged: (_) {},
      doneLabel: l10n.smartMusclesDone,
      onDone: (picked) => closeChoiceSheet(
        context,
        MuscleSession([
          for (final muscle in pickableMuscles)
            if (picked.contains(muscle)) muscle,
        ]),
      ),
      groups: [
        SheetOptionGroup([
          for (final muscle in pickableMuscles)
            SheetOption(muscle, muscleLabel(l10n, muscle)),
        ]),
      ],
    );
  }
}
