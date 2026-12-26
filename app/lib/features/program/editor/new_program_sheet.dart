import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../app/theme.dart';
import '../../../data/providers.dart';
import '../../../domain/model/program.dart';
import '../../../domain/model/routine.dart';
import '../../../domain/plan/edit/program_factory.dart';
import '../../../l10n/generated/app_localizations.dart';
import 'edit_session.dart';
import 'editor_parts.dart';

/// Asks what a new program should start as, stores it and opens it in the
/// editor. Its days are rest days until they get exercises.
Future<void> createProgram(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context);
  final plan = await showEditorSheet<_NewPlan>(
    context,
    (context) => const _NewProgramSheet(),
  );
  if (plan == null) return;
  final ids = ref.read(editIdsProvider);
  final program = newProgram(
    id: 'own.${ids()}',
    name: plan.name,
    weekCount: plan.weekCount,
    days: [
      for (var number = 1; number <= plan.dayCount; number++)
        Routine(id: ids(), name: l10n.dayNumber(number)),
    ],
  );
  await _store(ref, program);
  if (context.mounted) await context.push(programEditorRoute(program.id));
}

/// Stores a copy of [program] as a program of the lifter's own. It starts
/// with no log and no cycle.
Future<void> duplicateStoredProgram(
  BuildContext context,
  WidgetRef ref,
  Program program,
) async {
  final l10n = AppLocalizations.of(context);
  final copy = duplicateProgram(
    program,
    id: 'own.${ref.read(editIdsProvider)()}',
    name: l10n.editCopyName(program.name),
  );
  await _store(ref, copy);
  if (context.mounted) {
    showEditorMessage(context, l10n.programAdded(copy.name));
  }
}

Future<void> _store(WidgetRef ref, Program program) async {
  await ref.read(programRepositoryProvider).create(program);
  // The library changed for every screen that lists it.
  ref.read(dataEpochProvider.notifier).bump();
}

class _NewPlan {
  const _NewPlan(this.name, this.dayCount, this.weekCount);

  final String name;
  final int dayCount;

  /// 0 for a plain set of routines.
  final int weekCount;
}

class _NewProgramSheet extends StatefulWidget {
  const _NewProgramSheet();

  @override
  State<_NewProgramSheet> createState() => _NewProgramSheetState();
}

class _NewProgramSheetState extends State<_NewProgramSheet> {
  var _name = '';
  var _days = 3;
  var _byWeeks = false;
  var _weeks = 8;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    Widget counted(String label, Widget stepper) => Row(
      children: [
        Expanded(
          child: Text(label, style: AppText.bodyLg.copyWith(color: c.tx)),
        ),
        stepper,
      ],
    );
    return SheetForm(
      title: l10n.editNewProgram,
      footer: FilledButton(
        onPressed: _name.trim().isEmpty
            ? null
            : () => Navigator.of(context)
                  .pop(_NewPlan(_name.trim(), _days, _byWeeks ? _weeks : 0)),
        child: Text(l10n.editCreate),
      ),
      children: [
        DraftField(
          label: l10n.editProgramName,
          value: _name,
          hint: l10n.editProgramNameHint,
          autofocus: true,
          onChanged: (text) => setState(() => _name = text),
        ),
        const SizedBox(height: 18),
        counted(
          l10n.editDaysCount,
          CountStepper(
            value: _days,
            min: 1,
            max: 7,
            semanticLabel: l10n.editDaysCount,
            onChanged: (count) => setState(() => _days = count),
          ),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(
            l10n.editPlanByWeeks,
            style: AppText.bodyLg.copyWith(color: c.tx),
          ),
          subtitle: Text(
            l10n.editPlanByWeeksBody,
            style: AppText.caption.copyWith(color: c.mu),
          ),
          value: _byWeeks,
          onChanged: (on) => setState(() => _byWeeks = on),
        ),
        if (_byWeeks)
          counted(
            l10n.editWeeksCount,
            CountStepper(
              value: _weeks,
              min: 2,
              max: 52,
              semanticLabel: l10n.editWeeksCount,
              onChanged: (count) => setState(() => _weeks = count),
            ),
          ),
      ],
    );
  }
}
