import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../app/theme.dart';
import '../../../domain/model/routine.dart';
import '../../../domain/plan/edit/program_edit.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../common/reorder_parts.dart';
import '../../common/stats/stats_widgets.dart';
import '../plan_text.dart';
import '../../common/choices/action_sheet.dart';
import '../../common/choices/value_row.dart';
import '../../common/option_sheet.dart';
import 'edit_session.dart';
import 'editor_parts.dart';
import 'editor_tile.dart';
import '../../common/notice/notice.dart';

enum _DayAction { edit, duplicate, remove }

/// The days of the program in the order they are trained. With weeks they
/// read as they are in [week]; a tap opens a day's exercises.
class ProgramDaysSection extends ConsumerWidget {
  const ProgramDaysSection({
    required this.session,
    required this.week,
    required this.onWeekChanged,
    super.key,
  });

  final EditSession session;
  final int week;
  final ValueChanged<int> onWeekChanged;

  String get _programId => session.program.id;

  EditSessionController _controller(WidgetRef ref) =>
      ref.read(editSessionProvider(_programId).notifier);

  void _open(BuildContext context, String dayId) => context.push(
    dayEditorRoute(_programId, week, dayId, inProgramEditor: true),
  );

  Future<void> _add(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final name = await showNameSheet(
      context,
      title: l10n.editAddDay,
      confirmLabel: l10n.editAdd,
      initial: l10n.dayNumber(session.program.days.length + 1),
    );
    if (name == null) return;
    final id = ref.read(editIdsProvider)();
    _controller(ref).edit((program) => addDay(program, id: id, name: name));
  }

  void _duplicate(BuildContext context, WidgetRef ref, Routine day) {
    final l10n = AppLocalizations.of(context);
    final ids = ref.read(editIdsProvider);
    _controller(ref).edit(
      (program) => duplicateDay(
        program,
        day.id,
        id: ids(),
        name: l10n.editCopyName(day.name),
        newSlotId: ids,
      ),
    );
  }

  void _remove(BuildContext context, WidgetRef ref, Routine day) {
    final l10n = AppLocalizations.of(context);
    if (!session.canRemoveDay(day.id)) {
      return showEditorMessage(
        context,
        l10n.editDayKept,
        kind: NoticeKind.info,
      );
    }
    final controller = _controller(ref)
      ..edit((program) => removeDay(program, day.id));
    showEditorMessage(
      context,
      l10n.editDayRemoved(day.name),
      onUndo: () => controller.restore(session),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final days = session.program.days;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          l10n.editDays,
          trailing: session.hasWeeks
              ? _WeekPicker(
                  session: session,
                  week: week,
                  onChanged: onWeekChanged,
                )
              : null,
        ),
        if (session.hasWeeks)
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 10),
            child: Text(
              l10n.editDaysOfWeek(week),
              style: AppText.caption.copyWith(color: c.mu),
            ),
          ),
        if (days.isEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 4, 4, 14),
            child: Text(
              l10n.editNoDays,
              style: AppText.bodySm.copyWith(color: c.mu),
            ),
          ),
        ReorderableListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          buildDefaultDragHandles: false,
          itemCount: days.length,
          onReorderStart: feelPickUp,
          proxyDecorator: liftDraggedRow,
          onReorderItem: (from, to) =>
              _controller(ref).edit((program) => moveDay(program, from, to)),
          itemBuilder: (context, index) {
            final day = session.day(week, days[index].id);
            return Padding(
              key: ValueKey(day.id),
              padding: const EdgeInsets.only(bottom: 10),
              child: Dismissible(
                key: ValueKey('swipe.${day.id}'),
                direction: session.canRemoveDay(day.id)
                    ? DismissDirection.endToStart
                    : DismissDirection.none,
                background: const SwipeAwayBackground(),
                onDismissed: (_) => _remove(context, ref, day),
                child: EditorTile(
                  index: index,
                  title: day.name,
                  detail: day.isRest ? l10n.restDay : describeDay(l10n, day),
                  isMuted: day.isRest,
                  onTap: () => _open(context, day.id),
                  trailing: ActionSheetButton<_DayAction>(
                    tooltip: l10n.editDayOptions,
                    title: day.name,
                    onSelected: (action) => switch (action) {
                      _DayAction.edit => _open(context, day.id),
                      _DayAction.duplicate => _duplicate(context, ref, day),
                      _DayAction.remove => _remove(context, ref, day),
                    },
                    actions: () => [
                      SheetAction(
                        value: _DayAction.edit,
                        icon: Icons.edit_outlined,
                        label: l10n.editDayExercises,
                      ),
                      SheetAction(
                        value: _DayAction.duplicate,
                        icon: Icons.copy_rounded,
                        label: l10n.editDuplicate,
                      ),
                      SheetAction(
                        value: _DayAction.remove,
                        icon: Icons.delete_outline_rounded,
                        label: l10n.editRemoveDay,
                        isDestructive: true,
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
        OutlinedButton.icon(
          onPressed: () => _add(context, ref),
          icon: const Icon(Icons.add_rounded, size: 20),
          label: Text(l10n.editAddDay),
        ),
      ],
    );
  }
}

/// Picks the week whose version of the days is shown and edited.
class _WeekPicker extends StatelessWidget {
  const _WeekPicker({
    required this.session,
    required this.week,
    required this.onChanged,
  });

  final EditSession session;
  final int week;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    return InkWell(
      borderRadius: BorderRadius.circular(AppRadii.pill),
      onTap: () async {
        final picked = await pickOne<int>(
          context,
          title: l10n.editPickWeek,
          selected: week,
          options: [
            for (final (index, entry) in session.program.weeks.indexed)
              SheetOption(
                index + 1,
                [l10n.weekTitle(index + 1), ?entry.label].join(' · '),
              ),
          ],
        );
        if (picked != null) onChanged(picked);
      },
      child: Container(
        height: 36,
        padding: const EdgeInsets.only(left: 14, right: 8),
        decoration: BoxDecoration(
          color: c.acl,
          borderRadius: BorderRadius.circular(AppRadii.pill),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n.weekTitle(week),
              style: AppText.secondary.copyWith(
                color: c.acd,
                fontWeight: FontWeight.w600,
              ),
            ),
            Icon(Icons.arrow_drop_down_rounded, size: 20, color: c.acd),
          ],
        ),
      ),
    );
  }
}
