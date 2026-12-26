import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../data/coaching/coach_more_providers.dart';
import '../../../data/providers.dart';
import '../../../domain/coaching/client_plan.dart';
import '../../../domain/week_plan/calendar_day.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../l10n/plan_texts_delegate.dart';
import '../../common/choices/value_row.dart';
import '../../common/option_sheet.dart';
import '../../common/week_starting_on.dart';
import '../../settings/account/account_sheets.dart';
import '../../program/run_widgets.dart';
import 'coach_change.dart';

/// The exercises of one program day or routine, with their sets.
class PlanDayBlock extends ConsumerWidget {
  const PlanDayBlock({required this.day, this.title, super.key});

  final PlanDayView day;
  final String? title;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final catalogue = ref.watch(exerciseCatalogueProvider).value ?? const {};
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title != null) ...[
          Text(title!, style: AppText.cardTitleSm.copyWith(color: c.tx)),
          const SizedBox(height: 4),
        ],
        if (day.slots.isEmpty)
          Text(
            l10n.clientNoExercises,
            style: AppText.bodySm.copyWith(color: c.mu),
          ),
        for (final slot in day.slots)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    catalogue[slot.exerciseId]?.name ?? l10n.clientExercise,
                    style: AppText.bodySm.copyWith(color: c.tx),
                  ),
                ),
                Text(
                  l10n.clientSets(slot.sets),
                  style: AppText.caption.copyWith(color: c.mu),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Asks before taking [name] out of a client's plan; runs [remove] on yes.
Future<bool> confirmRemove(
  BuildContext context,
  WidgetRef ref, {
  required String clientId,
  required String name,
  required Future<void> Function() remove,
}) async {
  final l10n = AppLocalizations.of(context);
  final yes = await showModalBottomSheet<bool>(
    context: context,
    useRootNavigator: true,
    useSafeArea: true,
    builder: (sheet) => AccountSheet(
      title: l10n.clientRemoveTitle(name),
      body: l10n.clientRemoveBody,
      children: [
        FilledButton(
          key: const ValueKey('client_remove_confirm'),
          style: FilledButton.styleFrom(backgroundColor: sheet.c.rd),
          onPressed: () => Navigator.of(sheet).pop(true),
          child: Text(l10n.clientRemove),
        ),
        const SizedBox(height: 4),
        TextButton(
          onPressed: () => Navigator.of(sheet).pop(false),
          child: Text(l10n.settingsDataConfirmCancel),
        ),
      ],
    ),
  );
  if (yes != true || !context.mounted) return false;
  final done = await runCoachChange(
    context,
    remove,
    done: l10n.clientRemoved(name),
  );
  if (done) refreshClient(ref, clientId);
  return done;
}

/// The program the client follows, with pausing, resuming and stopping.
class RunCard extends ConsumerWidget {
  const RunCard({
    required this.clientId,
    required this.program,
    required this.today,
    required this.readOnly,
    super.key,
  });

  final String clientId;
  final ClientProgram program;
  final CalendarDay today;
  final bool readOnly;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final run = program.run!;
    final api = ref.read(clientPlanApiProvider);
    final day = DateFormat.MMMd(l10n.localeName)
        .format(run.startedAt.toLocal());
    final line = [
      l10n.clientRunCycle(run.cycle),
      if (run.startsAfter(today))
        l10n.clientRunStarts(day)
      else
        l10n.clientRunStarted(day),
      if (run.paused) l10n.clientRunPaused,
    ].join(' · ');
    Future<void> change(Future<void> Function() call, String done) async {
      if (await runCoachChange(context, call, done: done)) {
        refreshClient(ref, clientId);
      }
    }

    return SurfaceCard(
      key: const ValueKey('client_run_card'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.plan(program.name),
            style: AppText.cardTitle.copyWith(color: c.tx),
          ),
          const SizedBox(height: 2),
          Text(line, style: AppText.secondary.copyWith(color: c.mu)),
          if (!readOnly && api != null) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    key: const ValueKey('client_run_pause'),
                    onPressed: () => change(
                      () => api.pauseRun(
                        clientId,
                        program.id,
                        paused: !run.paused,
                      ),
                      run.paused
                          ? l10n.clientRunResumed
                          : l10n.clientRunPausedDone,
                    ),
                    icon: Icon(
                      run.paused
                          ? Icons.play_arrow_rounded
                          : Icons.pause_rounded,
                      size: 18,
                    ),
                    label: Text(
                      run.paused ? l10n.clientRunResume : l10n.clientRunPause,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    key: const ValueKey('client_run_stop'),
                    style: OutlinedButton.styleFrom(foregroundColor: c.rd),
                    onPressed: () => change(
                      () => api.stopRun(clientId, program.id),
                      l10n.clientRunStopped,
                    ),
                    icon: const Icon(Icons.stop_rounded, size: 18),
                    label: Text(l10n.clientRunStop),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Starts one of the client's programs on a day, or switches to it.
class StartRunCard extends ConsumerStatefulWidget {
  const StartRunCard({
    required this.clientId,
    required this.plan,
    required this.today,
    super.key,
  });

  final String clientId;
  final ClientPlan plan;
  final CalendarDay today;

  @override
  ConsumerState<StartRunCard> createState() => _StartRunCardState();
}

class _StartRunCardState extends ConsumerState<StartRunCard> {
  String? _programId;
  late CalendarDay _day = widget.today;
  bool _restart = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final following = widget.plan.following;
    final choices = widget.plan.programs;
    final chosen =
        _programId ??
        (choices.where((p) => p.id != following?.id).firstOrNull ??
                choices.firstOrNull)
            ?.id;
    return SurfaceCard(
      key: const ValueKey('client_start_run'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            following == null
                ? l10n.clientRunStartTitle
                : l10n.clientRunSwitchTitle,
            style: AppText.cardTitleSm.copyWith(color: c.tx),
          ),
          const SizedBox(height: 8),
          ListTile(
            key: const ValueKey('client_run_program'),
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.calendar_view_week_outlined),
            title: Text(l10n.clientRunProgram),
            trailing: Text(
              choices.firstWhere((p) => p.id == chosen).name,
              style: AppText.bodySm.copyWith(color: c.acd),
            ),
            onTap: () => _pickProgram(choices, chosen!),
          ),
          const SizedBox(height: 8),
          ListTile(
            key: const ValueKey('client_run_day'),
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.event_outlined),
            title: Text(l10n.clientRunStartsOn),
            trailing: Text(
              DateFormat.yMMMEd(l10n.localeName)
                  .format(DateTime(_day.year, _day.month, _day.day)),
              style: AppText.bodySm.copyWith(color: c.acd),
            ),
            onTap: _pickDay,
          ),
          SwitchListTile(
            key: const ValueKey('client_run_restart'),
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.clientRunRestart),
            value: _restart,
            onChanged: (value) => setState(() => _restart = value),
          ),
          const SizedBox(height: 4),
          FilledButton(
            key: const ValueKey('client_run_start'),
            onPressed: chosen == null ? null : () => _start(chosen),
            child: Text(
              following == null ? l10n.clientRunStart : l10n.clientRunSwitch,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _pickProgram(List<ClientProgram> choices, String chosen) async {
    final l10n = AppLocalizations.of(context);
    final picked = await pickOne<String>(
      context,
      title: l10n.clientRunProgram,
      selected: chosen,
      options: [
        for (final program in choices)
          SheetOption(program.id, l10n.plan(program.name)),
      ],
    );
    if (picked != null && mounted) setState(() => _programId = picked);
  }

  Future<void> _pickDay() async {
    final today = widget.today;
    // The client's weeks, not the coach's phone, say where a week begins.
    final phone = MaterialLocalizations.of(context).firstDayOfWeekIndex;
    final first = widget.plan.firstWeekday ?? (phone == 0 ? 7 : phone);
    final picked = await showDatePicker(
      context: context,
      builder: (context, child) =>
          WeekStartingOn(first, child: child ?? const SizedBox.shrink()),
      initialDate: DateTime(_day.year, _day.month, _day.day),
      firstDate: DateTime(
        today.year,
        today.month,
        today.day,
      ).subtract(const Duration(days: 28)),
      lastDate: DateTime(today.year + 1, today.month, today.day),
    );
    if (picked != null) {
      setState(() => _day = CalendarDay(picked.year, picked.month, picked.day));
    }
  }

  Future<void> _start(String programId) async {
    final l10n = AppLocalizations.of(context);
    final api = ref.read(clientPlanApiProvider);
    if (api == null) return;
    final started = await runCoachChange(
      context,
      () => api.startRun(
        widget.clientId,
        programId,
        startDay: _day,
        restart: _restart,
      ),
      done: l10n.clientRunStartedDone,
    );
    if (started) refreshClient(ref, widget.clientId);
  }
}
