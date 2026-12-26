import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../domain/choices/choice_edit.dart';
import '../../../domain/model/slot.dart';
import '../../../domain/plan/edit/slot_edit.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../common/choices/choice_scale_editor.dart';
import '../../common/stats/stats_widgets.dart';
import '../workout_widgets.dart';

/// Changes how the sets of an exercise of a free workout are logged:
/// weight, text, or a value picked from a list of the lifter's own. Gives
/// back the changed slot, or `null` when the sheet was left.
Future<Slot?> showLoggingSheet(BuildContext context, Slot slot) =>
    showAppSheet<Slot>(context, (context) => _LoggingSheet(slot: slot));

class _LoggingSheet extends StatefulWidget {
  const _LoggingSheet({required this.slot});

  final Slot slot;

  @override
  State<_LoggingSheet> createState() => _LoggingSheetState();
}

class _LoggingSheetState extends State<_LoggingSheet> {
  late Slot _slot = widget.slot;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final mode = _slot.inputMode;
    return SheetFrame(
      title: l10n.actionLogging,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SegmentedPicker<SetInputMode>(
              // Time and distance change what a set is, not only its load;
              // they are set in the routine.
              values: const [
                SetInputMode.numeric,
                SetInputMode.text,
                SetInputMode.choice,
              ],
              selected: mode,
              onChanged: (mode) =>
                  setState(() => _slot = withInputMode(_slot, mode)),
              labelOf: (mode) => switch (mode) {
                SetInputMode.text => l10n.exMeasureText,
                SetInputMode.choice => l10n.exMeasureChoice,
                _ => l10n.exMeasureWeight,
              },
              height: 40,
            ),
            if (mode == SetInputMode.choice) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 8, 4, 12),
                child: Text(
                  l10n.exMeasureChoiceHelp,
                  style: AppText.caption.copyWith(color: c.mu),
                ),
              ),
              ChoiceScaleEditor(
                scale: _slot.choiceScale,
                onChanged: (scale) =>
                    setState(() => _slot = withChoices(_slot, scale)),
              ),
            ],
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(_slot),
              child: Text(l10n.editDone),
            ),
          ],
        ),
      ),
    );
  }
}
