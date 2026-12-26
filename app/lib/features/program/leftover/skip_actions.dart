import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/providers.dart';
import '../../../domain/model/workout.dart';
import '../../../domain/run/run_progress.dart';
import '../../../domain/run/week_leftover.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../common/notice/notice.dart';
import '../../common/option_sheet.dart';
import '../plan_text.dart';
import '../run_state.dart';

/// The names of [days] as the plan names them: "Lower B", "Upper B and
/// Lower B", "Upper B, Lower B and Arms".
String dayNamesOf(
  AppLocalizations l10n,
  RunProgress progress,
  Iterable<ProgramPosition> days,
) {
  final names = [
    for (final day in days) progress.plan(day.weekNumber, day.dayId).name,
  ];
  if (names.length < 2) return names.join();
  return l10n.listAnd(names.take(names.length - 1).join(', '), names.last);
}

/// "Next: Week 7 · Upper A", or that the program ends there.
String nextText(
  AppLocalizations l10n,
  RunProgress progress,
  ProgramPosition? next,
) => next == null
    ? l10n.skipEndsProgram
    : l10n.skipNextIs(
        planUnitOf(progress.run.program),
        progress.plan(next.weekNumber, next.dayId).name,
        next.weekNumber,
      );

/// Skips [days] and says what is skipped and what comes next, with an
/// Undo. [auto] tells that the setting "Start the next week" did it;
/// [carryOnOnUndo] answers the week's leftover question with "carry on"
/// when the skip is undone, so an automatic skip is not made again.
Future<void> skipWithUndo(
  BuildContext context,
  WidgetRef ref,
  RunState state,
  List<ProgramPosition> days, {
  bool auto = false,
  bool carryOnOnUndo = true,
}) async {
  final l10n = AppLocalizations.of(context);
  final notices = Notices.of(context);
  // The card that asked may be gone once the days are skipped: the undo
  // reads through the app's container, not through its ref.
  final container = ProviderScope.containerOf(context, listen: false);
  final controller = container.read(runControllerProvider);
  final skipped = await controller.skip(state, days);
  if (skipped.isEmpty) return;
  final after = await container.read(runStateProvider.future);
  if (after == null) return;
  final names = dayNamesOf(l10n, state.progress, skipped);
  final next = after.progress.next;
  final unit = planUnitOf(state.run.program);
  final text = switch ((auto, next)) {
    (false, null) => l10n.skipNoticeEnd(names),
    (true, null) => l10n.skipNoticeAutoEnd(names),
    (false, final n?) => l10n.skipNoticeNext(
      unit,
      names,
      after.progress.plan(n.weekNumber, n.dayId).name,
      n.weekNumber,
    ),
    (true, final n?) => l10n.skipNoticeAutoNext(
      unit,
      names,
      after.progress.plan(n.weekNumber, n.dayId).name,
      n.weekNumber,
    ),
  };
  notices.show(
    text,
    kind: NoticeKind.info,
    action: NoticeAction(
      onPressed: () async {
        final current = await container.read(runStateProvider.future);
        if (current == null) return;
        await controller.unskip(current, skipped, carryOn: carryOnOnUndo);
      },
    ),
  );
}

/// What a Skip on a day offers: that day alone, or the rest of its week.
enum SkipChoice { day, restOfWeek }

/// Asks whether to skip [day] alone or the rest of its week, each with
/// what would come next, and skips.
Future<void> showSkipSheet(
  BuildContext context,
  WidgetRef ref,
  RunState state,
  ProgramPosition day,
) async {
  final l10n = AppLocalizations.of(context);
  final progress = state.progress;
  final now = ref.read(clockProvider)();
  final rest = restOfWeekFrom(progress, day);
  final chosen = await showOptionSheet<SkipChoice>(
    context,
    title: l10n.skipSheetTitle(progress.plan(day.weekNumber, day.dayId).name),
    groups: [
      SheetOptionGroup([
        SheetOption(
          SkipChoice.day,
          l10n.skipThisDay,
          detail: nextText(
            l10n,
            progress,
            nextAfterSkipping(progress, [day], now),
          ),
        ),
        if (rest.length > 1)
          SheetOption(
            SkipChoice.restOfWeek,
            l10n.skipRestOfWeek(
              planUnitOf(progress.run.program),
              day.weekNumber,
            ),
            detail: nextText(
              l10n,
              progress,
              nextAfterSkipping(progress, rest, now),
            ),
          ),
      ]),
    ],
  );
  final choice = chosen?.firstOrNull;
  if (choice == null || !context.mounted) return;
  await skipWithUndo(
    context,
    ref,
    state,
    choice == SkipChoice.day ? [day] : rest,
    carryOnOnUndo: false,
  );
}

/// Takes the skip of [day] back and makes it the day up next.
Future<void> doAnyway(
  BuildContext context,
  WidgetRef ref,
  RunState state,
  ProgramPosition day,
) async {
  final l10n = AppLocalizations.of(context);
  final notices = Notices.of(context);
  final container = ProviderScope.containerOf(context, listen: false);
  final controller = container.read(runControllerProvider);
  await controller.unskip(state, [day], carryOn: true);
  final after = await container.read(runStateProvider.future);
  if (after == null) return;
  await controller.moveUpNextTo(after, day.weekNumber, day.dayId);
  notices.info(
    l10n.skipAnywayNotice(state.progress.plan(day.weekNumber, day.dayId).name),
  );
}
