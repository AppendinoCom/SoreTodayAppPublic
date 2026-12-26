import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../../../domain/model/program.dart';
import '../../../domain/plan/edit/program_edit.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../common/choices/value_row.dart';
import '../../common/option_sheet.dart';
import '../../common/week_kind_widgets.dart';
import '../../common/stats/stats_widgets.dart';
import '../plan_text.dart';
import '../run_widgets.dart';
import 'edit_session.dart';
import 'editor_parts.dart';
import 'week_sheet.dart';

/// The weeks of the program: each opens for its block name and note, a
/// copy or its removal. A program without weeks offers to get some.
class ProgramWeeksSection extends ConsumerWidget {
  const ProgramWeeksSection({required this.session, super.key});

  final EditSession session;

  EditSessionController _controller(WidgetRef ref) =>
      ref.read(editSessionProvider(session.program.id).notifier);

  Future<void> _open(BuildContext context, WidgetRef ref, int week) async {
    final l10n = AppLocalizations.of(context);
    final action = await showWeekSheet(
      context,
      programId: session.program.id,
      week: week,
    );
    if (action == null || !context.mounted) return;
    final controller = _controller(ref);
    // What the sheet typed is part of the state an undo goes back to.
    final before = ref.read(editSessionProvider(session.program.id)).value;
    switch (action) {
      case WeekAction.duplicate:
        controller.duplicateWeekAt(week);
        showEditorMessage(context, l10n.editWeekDuplicated(week, week + 1));
      case WeekAction.remove:
        controller.removeWeekAt(week);
        showEditorMessage(
          context,
          l10n.editWeekRemoved(week),
          onUndo: before == null ? null : () => controller.restore(before),
        );
    }
  }

  Future<void> _addLayer(BuildContext context, WidgetRef ref) async {
    final count = await showAddWeeksSheet(context);
    if (count == null) return;
    _controller(ref).edit((program) => addWeekLayer(program, count));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final weeks = session.program.weeks;
    if (weeks.isEmpty) {
      return Padding(
        padding: const EdgeInsets.only(top: 24),
        child: SurfaceCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.editPlanByWeeks,
                style: AppText.cardTitle.copyWith(color: c.tx),
              ),
              const SizedBox(height: 4),
              Text(
                l10n.editPlanByWeeksBody,
                style: AppText.bodySm.copyWith(color: c.mu),
              ),
              const SizedBox(height: 4),
              TextButton.icon(
                onPressed: () => _addLayer(context, ref),
                style: TextButton.styleFrom(padding: EdgeInsets.zero),
                icon: const Icon(Icons.add_rounded, size: 20),
                label: Text(l10n.editAddWeeks),
              ),
            ],
          ),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          l10n.weeksTitle(planUnit(isCycle: false)),
          detail: '${weeks.length}',
        ),
        SurfaceCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              for (final (index, week) in weeks.indexed) ...[
                if (index > 0) Divider(color: c.divider, height: 1),
                _WeekRow(
                  number: index + 1,
                  week: week,
                  onTap: () => _open(context, ref, index + 1),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: () => _controller(ref).edit(addWeek),
          icon: const Icon(Icons.add_rounded, size: 20),
          label: Text(l10n.editAddWeek),
        ),
      ],
    );
  }
}

class _WeekRow extends StatelessWidget {
  const _WeekRow({
    required this.number,
    required this.week,
    required this.onTap,
  });

  final int number;
  final ProgramWeek week;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final note = week.note?.trim() ?? '';
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 10, 12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    [l10n.weekTitle(number), ?week.label].join(' · '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.cardTitleSm.copyWith(color: c.tx),
                  ),
                  if (note.isNotEmpty)
                    Text(
                      note,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.caption.copyWith(color: c.mu),
                    ),
                ],
              ),
            ),
            if (week.kind.isEasy) ...[
              WeekKindBadge(week.kind),
              const SizedBox(width: 4),
            ],
            Icon(Icons.chevron_right_rounded, size: 20, color: c.li),
          ],
        ),
      ),
    );
  }
}

/// Which day falls on which weekday. Without a schedule the days are
/// trained in their order, whenever the lifter trains.
class ProgramScheduleSection extends ConsumerWidget {
  const ProgramScheduleSection({required this.session, super.key});

  final EditSession session;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final program = session.program;
    final controller = ref.read(editSessionProvider(program.id).notifier);
    final names = {for (final day in program.days) day.id: day.name};
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(l10n.weeklySchedule),
        if (program.schedule.isEmpty) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 12),
            child: Text(
              l10n.editNoSchedule,
              style: AppText.bodySm.copyWith(color: c.mu),
            ),
          ),
          OutlinedButton.icon(
            onPressed: program.days.any((day) => !day.isRest)
                ? () => controller.edit(withDefaultSchedule)
                : null,
            icon: const Icon(Icons.calendar_month_outlined, size: 20),
            label: Text(l10n.editSetSchedule),
          ),
        ] else ...[
          SurfaceCard(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              children: [
                for (final (index, entry) in program.schedule.indexed) ...[
                  // A schedule longer than a week counts its weeks.
                  if (program.schedule.length > 7 && index % 7 == 0)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 10, 16, 2),
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: Eyebrow(l10n.weekTitle(index ~/ 7 + 1)),
                      ),
                    ),
                  _ScheduleRow(
                    entry: entry,
                    dayNames: names,
                    onChanged: (dayId) => controller.edit(
                      (program) => scheduleDay(program, index, dayId),
                    ),
                  ),
                ],
              ],
            ),
          ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton(
              onPressed: () => controller.edit(withoutSchedule),
              style: TextButton.styleFrom(foregroundColor: c.mu),
              child: Text(l10n.editRemoveSchedule),
            ),
          ),
        ],
      ],
    );
  }
}

class _ScheduleRow extends StatelessWidget {
  const _ScheduleRow({
    required this.entry,
    required this.dayNames,
    required this.onChanged,
  });

  final ScheduleEntry entry;
  final Map<String, String> dayNames;
  final ValueChanged<String?> onChanged;

  // A sheet cannot hand out `null`, so a rest travels as an empty id.
  static const _rest = '';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final name = dayNames[entry.dayId];
    final weekday = weekdayShort(entry.weekday, l10n.localeName);
    return InkWell(
      onTap: () async {
        final picked = await pickOne<String>(
          context,
          title: l10n.editScheduleDay(weekday),
          selected: entry.dayId ?? _rest,
          options: [
            SheetOption(_rest, l10n.restDay),
            for (final MapEntry(key: id, value: name) in dayNames.entries)
              SheetOption(id, name),
          ],
        );
        if (picked != null) onChanged(picked == _rest ? null : picked);
      },
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 10, 12),
        child: Row(
          children: [
            SizedBox(
              width: 48,
              child: Text(
                weekday,
                style: AppText.counter.copyWith(color: c.mu),
              ),
            ),
            Expanded(
              child: Text(
                name ?? l10n.restDay,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.cardTitleSm.copyWith(
                  color: name == null ? c.mu : c.tx,
                ),
              ),
            ),
            Icon(Icons.arrow_drop_down_rounded, color: c.li),
          ],
        ),
      ),
    );
  }
}
