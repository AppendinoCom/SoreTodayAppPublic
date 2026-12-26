import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../../../data/built_in_programs.dart';
import '../../../data/providers.dart';
import '../../../domain/catalogue/plan_offer.dart';
import '../../../domain/model/exercise.dart';
import '../../../domain/model/program.dart';
import '../../../domain/program_resolver.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../l10n/plan_texts_delegate.dart';
import '../../common/choices/choice_pager.dart';
import '../about_program.dart';
import '../editor/editor_parts.dart';
import '../plan_text.dart';
import 'day_preview.dart';
import 'template_sheet.dart' show OfferFactsLine;

/// What the lifter chose on the sheet of a built-in program.
enum BuiltInChoice {
  /// Make it their own (and start it when they follow none).
  add,

  /// Follow their copy of it.
  useOwned,

  /// Look at their copy, the program they follow.
  openOwned,
}

/// A built-in program week by week: the weeks to pick from, then every
/// day of the picked week with its exercises and sets. Pops with what the
/// lifter chose.
class BuiltInProgramSheet extends ConsumerStatefulWidget {
  const BuiltInProgramSheet({
    required this.offer,
    required this.ownedIsActive,
    required this.followsProgram,
    super.key,
  });

  final BuiltInOffer offer;

  /// `null` when the lifter does not have the program; otherwise whether
  /// their copy is the program they follow.
  final bool? ownedIsActive;

  /// Whether the lifter follows any program now.
  final bool followsProgram;

  @override
  ConsumerState<BuiltInProgramSheet> createState() => _BuiltInSheetState();
}

class _BuiltInSheetState extends ConsumerState<BuiltInProgramSheet> {
  int _week = 1;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final entry = widget.offer.entry;
    final program = ref.watch(builtInProgramProvider(entry.asset));
    final catalogue = ref.watch(exerciseCatalogueProvider).value ?? const {};
    return SheetForm(
      title: l10n.plan(entry.name),
      subtitle: l10n.plan(entry.summary ?? ''),
      footer: _footer(l10n),
      // Several weeks: the pager stays at the top while the days scroll.
      pinned: switch (program.value) {
        final p? when p.weeks.length > 1 => _pager(l10n, p),
        _ => null,
      },
      pinnedKey: _week,
      below: switch (program.value) {
        final p? when p.weeks.length > 1 => _weekView(l10n, p, catalogue),
        _ => const [],
      },
      children: [
        OfferFactsLine(widget.offer),
        if (program.value case final program?)
          AboutProgramButton(program, label: l10n.aboutProgram),
        if (widget.ownedIsActive != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              l10n.bpOwnedNote,
              style: AppText.bodySm.copyWith(color: context.c.acd),
            ),
          ),
        ...program.when(
          loading: () => const [
            Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: CircularProgressIndicator()),
            ),
          ],
          error: (error, stackTrace) => [Text(l10n.bpLoadFailed)],
          data: (program) => program.weeks.length > 1
              ? const []
              : _weekView(l10n, program, catalogue),
        ),
      ],
    );
  }

  Widget _pager(AppLocalizations l10n, Program program) => ChoicePager(
    key: const Key('bp_week_pager'),
    title: l10n.bpWeekPager(planUnitOf(program), _week, program.weeks.length),
    subtitle: switch (program.weeks[_week - 1].label) {
      final label? => l10n.plan(label),
      null => null,
    },
    subtitleColor: context.c.pu,
    onPrevious: _week > 1 ? () => setState(() => _week--) : null,
    onNext: _week < program.weeks.length ? () => setState(() => _week++) : null,
  );

  Widget _footer(AppLocalizations l10n) {
    final (label, choice) = switch (widget.ownedIsActive) {
      true => (l10n.bpOpen, BuiltInChoice.openOwned),
      false => (l10n.useProgram, BuiltInChoice.useOwned),
      null when widget.followsProgram => (
        l10n.rtAddToPrograms,
        BuiltInChoice.add,
      ),
      null => (l10n.bpStart, BuiltInChoice.add),
    };
    return FilledButton(
      onPressed: () => Navigator.of(context).pop(choice),
      child: Text(label),
    );
  }

  List<Widget> _weekView(
    AppLocalizations l10n,
    Program program,
    Map<String, Exercise> catalogue,
  ) {
    final c = context.c;
    final exercises = {
      ...catalogue,
      for (final exercise in program.exercises) exercise.id: exercise,
    };
    final week = program.weeks.isEmpty ? null : program.weeks[_week - 1];
    return [
      if (program.weeks.length > 1)
        const SizedBox(height: 4)
      else if (week != null)
        Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Text(
            week.label == null
                ? l10n.planWeek(planUnitOf(program), _week)
                : l10n.bpWeekOf(
                    planUnitOf(program),
                    _week,
                    l10n.plan(week.label!),
                  ),
            style: AppText.cardTitle.copyWith(color: c.tx),
          ),
        ),
      if (week?.note != null)
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            l10n.plan(week!.note!),
            style: AppText.bodySm.copyWith(color: c.mu),
          ),
        ),
      for (final base in program.days)
        if (resolveProgramDay(program, _week, base.id) case final day
            when !day.isRest)
          DayPreview(day: day, exercises: exercises),
    ];
  }
}
