import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../data/coaching/client_plan_api.dart';
import '../../../data/coaching/coach_clients_providers.dart';
import '../../../data/coaching/coach_more_providers.dart';
import '../../../data/history_providers.dart';
import '../../../data/routine_folder_providers.dart';
import '../../../data/routine_providers.dart';
import '../../../domain/coaching/coach_overview.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../l10n/plan_texts_delegate.dart';
import '../../common/glass/glass.dart';
import '../../program/run_widgets.dart';
import 'coach_change.dart';
import 'coach_clients_page.dart';

enum _Source { program, routines, folder }

/// Gives one of the coach's programs, some routines or a folder to one or
/// more clients at once (`POST /v1/coach/assign`), then says what each
/// client got. Giving the same again updates the client's copy.
class GivePlanPage extends ConsumerStatefulWidget {
  const GivePlanPage({this.clientId, super.key});

  /// The client chosen first, when opened from a client's page.
  final String? clientId;

  @override
  ConsumerState<GivePlanPage> createState() => _GivePlanPageState();
}

class _GivePlanPageState extends ConsumerState<GivePlanPage> {
  _Source _source = _Source.program;
  String? _program;
  String? _folder;
  final _routines = <String>{};
  late final _clients = <String>{?widget.clientId};
  bool _busy = false;
  List<GivenResult>? _results;

  GivenPlan? get _given => switch (_source) {
    _Source.program => _program == null ? null : GivenProgram(_program!),
    _Source.routines =>
      _routines.isEmpty ? null : GivenRoutines(_routines.toList()),
    _Source.folder => _folder == null ? null : GivenFolder(_folder!),
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final overview = shownWhileLoading(
      ref.watch(coachOverviewProvider),
      ref.read(coachCacheProvider).overview,
    );
    final clients = overview?.value?.clients ?? const <ClientSummary>[];
    final offline = overview?.offline ?? false;
    final given = _given;
    return PageScaffold(
      extendBodyBehindAppBar: true,
      appBar: GlassAppBar(title: Text(l10n.coachGivePlan)),
      body: Builder(
        builder: (context) => ListView(
          key: const ValueKey('give_plan_page'),
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24).underBars(context),
          children: [
            if (offline) ...[
              const OfflineNote(empty: false),
              const SizedBox(height: 16),
            ],
            if (_results case final results?)
              ..._done(context, results, clients)
            else ...[
              Eyebrow(l10n.giveWhat),
              const SizedBox(height: 8),
              SegmentedButton<_Source>(
                key: const ValueKey('give_source'),
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(
                    value: _Source.program,
                    label: Text(l10n.giveProgram),
                  ),
                  ButtonSegment(
                    value: _Source.routines,
                    label: Text(l10n.giveRoutines),
                  ),
                  ButtonSegment(
                    value: _Source.folder,
                    label: Text(l10n.giveFolder),
                  ),
                ],
                selected: {_source},
                onSelectionChanged: (source) =>
                    setState(() => _source = source.first),
              ),
              const SizedBox(height: 12),
              ..._library(context),
              const SizedBox(height: 24),
              Eyebrow(l10n.giveTo),
              const SizedBox(height: 8),
              if (clients.isEmpty)
                Text(
                  l10n.coachClientsEmpty,
                  style: AppText.bodySm.copyWith(color: context.c.mu),
                ),
              for (final summary in clients)
                CheckboxListTile(
                  key: ValueKey('give_client_${summary.client.userId}'),
                  contentPadding: EdgeInsets.zero,
                  title: Text(summary.client.name),
                  value: _clients.contains(summary.client.userId),
                  onChanged: (on) => setState(
                    () => on ?? false
                        ? _clients.add(summary.client.userId)
                        : _clients.remove(summary.client.userId),
                  ),
                ),
              const SizedBox(height: 8),
              Text(
                l10n.giveAgainHint,
                style: AppText.caption.copyWith(color: context.c.mu),
              ),
              const SizedBox(height: 16),
              FilledButton(
                key: const ValueKey('give_submit'),
                onPressed: given == null || _clients.isEmpty || _busy || offline
                    ? null
                    : () => _give(given),
                child: Text(l10n.giveToClients(_clients.length)),
              ),
            ],
          ],
        ),
      ),
    );
  }

  List<Widget> _library(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    Widget empty(String text) =>
        Text(text, style: AppText.bodySm.copyWith(color: c.mu));
    Widget radio(
      String key,
      String id,
      String name,
      String? chosen,
      void Function(String) pick,
    ) => ListTile(
      key: ValueKey('give_${key}_$id'),
      contentPadding: EdgeInsets.zero,
      title: Text(name),
      selected: id == chosen,
      trailing: Icon(
        id == chosen
            ? Icons.radio_button_checked_rounded
            : Icons.radio_button_unchecked_rounded,
        color: id == chosen ? c.ac : c.li,
      ),
      onTap: () => setState(() => pick(id)),
    );
    switch (_source) {
      case _Source.program:
        final programs =
            (ref.watch(programsProvider).value ?? const {}).entries.toList()
              ..sort((a, b) => a.value.name.compareTo(b.value.name));
        if (programs.isEmpty) return [empty(l10n.giveNoPrograms)];
        return [
          for (final entry in programs)
            radio(
              'program',
              entry.key,
              entry.value.name,
              _program,
              (id) => _program = id,
            ),
        ];
      case _Source.routines:
        final routines = ref.watch(routinesProvider).value ?? const [];
        if (routines.isEmpty) return [empty(l10n.giveNoRoutines)];
        final folders = ref.watch(routineFolderNamesProvider);
        return [
          for (final stored in routines)
            CheckboxListTile(
              key: ValueKey('give_routine_${stored.routine.id}'),
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.routineName(stored.routine.name)),
              subtitle: switch (folders[stored.routine.id]) {
                final folder? => Text(folder),
                null => null,
              },
              value: _routines.contains(stored.routine.id),
              onChanged: (on) => setState(
                () => on ?? false
                    ? _routines.add(stored.routine.id)
                    : _routines.remove(stored.routine.id),
              ),
            ),
        ];
      case _Source.folder:
        final folders =
            ref.watch(routineShelfProvider).value?.folders ?? const [];
        if (folders.isEmpty) return [empty(l10n.giveNoFolders)];
        return [
          for (final folder in folders)
            radio(
              'folder',
              folder.id,
              l10n.routineName(folder.name),
              _folder,
              (id) => _folder = id,
            ),
        ];
    }
  }

  Future<void> _give(GivenPlan given) async {
    final api = ref.read(clientPlanApiProvider);
    if (api == null) return;
    setState(() => _busy = true);
    List<GivenResult>? results;
    await runCoachChange(context, () async {
      results = await api.give(given, _clients.toList());
    });
    if (!mounted) return;
    setState(() {
      _busy = false;
      _results = results;
    });
    if (results != null) {
      for (final clientId in _clients) {
        refreshClient(ref, clientId);
      }
    }
  }

  List<Widget> _done(
    BuildContext context,
    List<GivenResult> results,
    List<ClientSummary> clients,
  ) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    String name(String id) =>
        clients.where((s) => s.client.userId == id).firstOrNull?.client.name ??
        id;
    return [
      Text(
        l10n.giveDone(results.length),
        key: const ValueKey('give_done'),
        style: AppText.section.copyWith(color: c.tx),
      ),
      const SizedBox(height: 12),
      SurfaceCard(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: Column(
          children: [
            for (final (index, result) in results.indexed) ...[
              if (index > 0) Divider(height: 1, color: c.divider),
              Padding(
                key: ValueKey('give_result_${result.clientId}'),
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Row(
                  children: [
                    Icon(Icons.check_circle_rounded, size: 20, color: c.gr),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        name(result.clientId),
                        style: AppText.bodySm.copyWith(color: c.tx),
                      ),
                    ),
                    Text(
                      [
                        if (result.programs > 0)
                          l10n.givePrograms(result.programs),
                        if (result.routines > 0)
                          l10n.giveRoutinesCount(result.routines),
                        if (result.folders > 0)
                          l10n.giveFolders(result.folders),
                      ].join(' · '),
                      style: AppText.caption.copyWith(color: c.mu),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
      const SizedBox(height: 16),
      FilledButton(
        key: const ValueKey('give_close'),
        onPressed: () => Navigator.of(context).maybePop(),
        child: Text(l10n.giveClose),
      ),
    ];
  }
}
