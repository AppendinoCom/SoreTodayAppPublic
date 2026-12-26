import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import '../../../app/theme.dart';
import '../../../data/coaching/coach_clients_providers.dart';
import '../../../data/coaching/coach_more_providers.dart';
import '../../../domain/coaching/client_calendar.dart';
import '../../../domain/coaching/client_plan.dart';
import '../../../domain/coaching/planned_draft.dart';
import '../../../domain/week_plan/calendar_day.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../common/choices/check_rows.dart';
import '../../common/formatting.dart';
import '../../program/editor/editor_parts.dart';
import '../../settings/account/account_sheets.dart';
import 'client_summary_card.dart';
import 'coach_change.dart';

/// What the coach did in the session sheet.
sealed class PlannedEdit {
  const PlannedEdit();
}

class PlannedKept extends PlannedEdit {
  const PlannedKept(this.draft);
  final PlannedDraft draft;
}

class PlannedRemoved extends PlannedEdit {
  const PlannedRemoved();
}

/// Plans a new session on [day] of a client, or changes or removes [item].
Future<void> editPlannedSession(
  BuildContext context,
  WidgetRef ref, {
  required String clientId,
  required CalendarDay day,
  required CalendarDay today,
  PlannedItem? item,
}) async {
  final l10n = AppLocalizations.of(context);
  final api = ref.read(clientPlanApiProvider);
  final plan = await _planOf(ref, clientId);
  final routines = plan?.routines ?? const <ClientRoutine>[];
  if (!context.mounted) return;
  final edit = await showEditorSheet<PlannedEdit>(
    context,
    (context) => PlannedSessionSheet(
      title: l10n.plannedSheetTitle(dayLabel(l10n, day, today)),
      initial: item == null ? PlannedDraft(day: day) : PlannedDraft.of(item),
      routines: routines,
      folderNames: plan?.folderNames ?? const {},
      removable: item != null,
    ),
  );
  if (edit == null || api == null || !context.mounted) return;
  final changed = await runCoachChange(context, () async {
    switch (edit) {
      case PlannedKept(:final draft):
        final routine = routines
            .where((routine) => routine.id == draft.routineId)
            .firstOrNull;
        await api.putPlanned(
          clientId,
          id: item?.id ?? const Uuid().v4(),
          day: draft.day,
          kind: draft.kind.name,
          document: plannedDocument(
            draft,
            existing: item,
            routineName: routine?.name,
          ),
          sortOrder: item?.sortOrder,
        );
      case PlannedRemoved():
        await api.deletePlanned(clientId, item!.id);
    }
  }, done: edit is PlannedRemoved ? l10n.plannedRemoved : l10n.plannedSaved);
  if (changed) refreshClient(ref, clientId);
}

/// The client's plan with the routines to pick from: as loaded last, or
/// loaded now.
Future<ClientPlan?> _planOf(WidgetRef ref, String clientId) async {
  final kept = ref.read(coachCacheProvider).get<ClientPlan>(('plan', clientId));
  if (kept != null) return kept;
  try {
    final loaded = await ref.read(clientPlanProvider(clientId).future);
    return loaded.value;
  } on Object {
    return null;
  }
}

/// The form of a planned session: strength from one of the client's
/// routines, cardio of a type, or rest; a title and minutes.
class PlannedSessionSheet extends StatefulWidget {
  const PlannedSessionSheet({
    required this.title,
    required this.initial,
    required this.routines,
    required this.removable,
    this.folderNames = const {},
    super.key,
  });

  final String title;
  final PlannedDraft initial;
  final List<ClientRoutine> routines;

  /// The folder of each filed routine by the routine's id.
  final Map<String, String> folderNames;
  final bool removable;

  @override
  State<PlannedSessionSheet> createState() => _PlannedSessionSheetState();
}

class _PlannedSessionSheetState extends State<PlannedSessionSheet> {
  late PlannedDraft _draft = widget.initial;

  void _set(PlannedDraft draft) => setState(() => _draft = draft);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final navigator = Navigator.of(context);
    return SheetForm(
      title: widget.title,
      footer: FilledButton(
        key: const ValueKey('planned_save'),
        onPressed: _draft.complete
            ? () => navigator.pop(PlannedKept(_draft))
            : null,
        child: Text(l10n.sheetSave),
      ),
      children: [
        SegmentedButton<PlannedKind>(
          key: const ValueKey('planned_kind'),
          showSelectedIcon: false,
          segments: [
            ButtonSegment(
              value: PlannedKind.strength,
              label: Text(l10n.plannedStrength),
            ),
            ButtonSegment(
              value: PlannedKind.cardio,
              label: Text(l10n.plannedCardio),
            ),
            ButtonSegment(value: PlannedKind.rest, label: Text(l10n.restDay)),
          ],
          selected: {_draft.kind},
          onSelectionChanged: (kinds) =>
              _set(_draft.copyWith(kind: kinds.first)),
        ),
        const SizedBox(height: 16),
        ..._kindFields(context),
        DraftField(
          key: const ValueKey('planned_title'),
          value: _draft.title,
          label: l10n.plannedTitle,
          onChanged: (text) => _set(_draft.copyWith(title: text)),
        ),
        const SizedBox(height: 12),
        if (_draft.kind != PlannedKind.rest)
          DraftField(
            key: const ValueKey('planned_minutes'),
            value: _draft.minutes?.toString() ?? '',
            label: l10n.plannedMinutes,
            isNumber: true,
            onChanged: (text) => _set(
              _draft.copyWith(minutes: () => parseNumber(text)?.round()),
            ),
          ),
        if (widget.removable) ...[
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              key: const ValueKey('planned_remove'),
              style: TextButton.styleFrom(foregroundColor: context.c.rd),
              onPressed: () async {
                if (await _confirmRemove(context)) {
                  navigator.pop(const PlannedRemoved());
                }
              },
              child: Text(l10n.plannedRemove),
            ),
          ),
        ],
      ],
    );
  }

  List<Widget> _kindFields(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    Widget options<T>(
      String label,
      List<(T, String)> options,
      T? selected,
      void Function(T?) pick, {
      String? Function(T)? detailOf,
    }) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppText.caption.copyWith(color: c.mu)),
        const SizedBox(height: 6),
        CheckRows<T>(
          values: [for (final (value, _) in options) value],
          isOn: (value) => value == selected,
          labelOf: (value) => options.firstWhere((o) => o.$1 == value).$2,
          detailOf: detailOf,
          onTap: (value) => pick(value == selected ? null : value),
          keyPrefix: 'planned_option',
        ),
        const SizedBox(height: 16),
      ],
    );
    return switch (_draft.kind) {
      PlannedKind.strength when widget.routines.isEmpty => [
        Text(
          l10n.plannedNoRoutines,
          style: AppText.caption.copyWith(color: c.mu),
        ),
        const SizedBox(height: 16),
      ],
      PlannedKind.strength => [
        options(
          l10n.plannedRoutine,
          [for (final routine in widget.routines) (routine.id, routine.name)],
          _draft.routineId,
          (id) => _set(_draft.copyWith(routineId: () => id)),
          detailOf: (id) => widget.folderNames[id],
        ),
      ],
      PlannedKind.cardio => [
        options(
          l10n.plannedCardioType,
          [
            for (final type in plannedCardioTypes)
              (type, _cardioName(l10n, type)),
          ],
          _draft.cardioType,
          (type) => _set(_draft.copyWith(cardioType: () => type)),
        ),
      ],
      PlannedKind.rest => const [],
    };
  }
}

String _cardioName(AppLocalizations l10n, String type) => switch (type) {
  'easy' => l10n.cardioTypeEasy,
  'long' => l10n.cardioTypeLong,
  'tempo' => l10n.cardioTypeTempo,
  'intervals' => l10n.cardioTypeIntervals,
  'hills' => l10n.cardioTypeHills,
  'hiit' => l10n.cardioTypeHiit,
  'recoveryWalk' => l10n.cardioTypeRecoveryWalk,
  _ => l10n.cardioTypeRunWalk,
};

/// Asks before a planned session leaves the client's week.
Future<bool> _confirmRemove(BuildContext context) async {
  final l10n = AppLocalizations.of(context);
  final yes = await showModalBottomSheet<bool>(
    context: context,
    useRootNavigator: true,
    useSafeArea: true,
    builder: (sheet) => AccountSheet(
      title: l10n.plannedRemoveTitle,
      body: l10n.plannedRemoveBody,
      children: [
        FilledButton(
          key: const ValueKey('planned_remove_confirm'),
          style: FilledButton.styleFrom(backgroundColor: sheet.c.rd),
          onPressed: () => Navigator.of(sheet).pop(true),
          child: Text(l10n.plannedRemove),
        ),
        const SizedBox(height: 4),
        TextButton(
          onPressed: () => Navigator.of(sheet).pop(false),
          child: Text(l10n.settingsDataConfirmCancel),
        ),
      ],
    ),
  );
  return yes == true;
}
