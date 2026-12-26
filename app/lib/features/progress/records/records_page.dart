import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../../../data/history_providers.dart';
import '../../../data/providers.dart';
import '../../../domain/stats/records_board.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../cardio/cardio.dart' show modalityLabel;
import '../../common/glass/glass.dart';
import '../../common/stats/stats_widgets.dart';
import 'records_cards.dart';

/// Every best of the log; `null` while the log or the exercises load.
final recordsBoardProvider = Provider<RecordsBoard?>((ref) {
  final log = ref.watch(trainingLogProvider).value;
  final exercises = ref.watch(exerciseCatalogueProvider).value;
  if (log == null || exercises == null) return null;
  return recordsBoard(workouts: log, exercises: exercises);
});

/// The best lifts of each exercise and the cardio bests of each activity,
/// newest records first, with a search by exercise. A card opens the
/// exercise's history.
class RecordsPage extends ConsumerStatefulWidget {
  const RecordsPage({super.key});

  @override
  ConsumerState<RecordsPage> createState() => _RecordsPageState();
}

class _RecordsPageState extends ConsumerState<RecordsPage> {
  final _search = TextEditingController();
  var _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final board = ref.watch(recordsBoardProvider);
    return PageScaffold(
      extendBodyBehindAppBar: true,
      appBar: GlassAppBar(title: Text(l10n.pvRecords)),
      body: Builder(
        builder: (context) => board == null
            ? const Center(child: CircularProgressIndicator())
            : CustomScrollView(
                key: const Key('progress_records'),
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                slivers: [
                  SliverPadding(
                    padding: EdgeInsets.only(
                      top: MediaQuery.paddingOf(context).top,
                    ),
                  ),
                  if (!board.isEmpty)
                    PinnedFilterBar(
                      key: const Key('records_filter_bar'),
                      resetKey: _query,
                      child: RecordsSearchField(
                        controller: _search,
                        onChanged: (text) => setState(() => _query = text),
                      ),
                    ),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(
                      16,
                      0,
                      16,
                      28,
                    ).underBottomBar(context),
                    sliver: SliverList.list(children: _children(l10n, board)),
                  ),
                  if (!board.isEmpty) const PinnedBarRoom(),
                ],
              ),
      ),
    );
  }

  List<Widget> _children(AppLocalizations l10n, RecordsBoard board) {
    if (board.isEmpty) return [_note(l10n.pvRecordsEmpty)];
    final lifts = [
      for (final l in board.lifts)
        if (matchesRecordQuery(l.name, _query)) l,
    ];
    final cardio = [
      for (final c in board.cardio)
        if (matchesRecordQuery(modalityLabel(l10n, c.modality), _query)) c,
    ];
    return [
      if (lifts.isEmpty && cardio.isEmpty)
        _note(l10n.recNoMatch(_query.trim())),
      if (lifts.isNotEmpty) ...[
        SectionHeader(l10n.recLifts),
        for (final lift in lifts) ...[
          LiftRecordsCard(bests: lift),
          const SizedBox(height: 10),
        ],
      ],
      if (cardio.isNotEmpty) ...[
        SectionHeader(l10n.recCardio),
        for (final bests in cardio) ...[
          CardioRecordsCard(bests: bests),
          const SizedBox(height: 10),
        ],
      ],
    ];
  }

  Widget _note(String text) => Padding(
    padding: const EdgeInsets.only(top: 40),
    child: Text(
      text,
      key: const Key('records_note'),
      textAlign: TextAlign.center,
      style: AppText.secondary.copyWith(color: context.c.mu),
    ),
  );
}
