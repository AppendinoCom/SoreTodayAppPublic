import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../app/theme.dart';
import '../../../data/plan_offer_providers.dart';
import '../../../data/program_repository.dart';
import '../../../data/routine_folder_providers.dart';
import '../../../data/routine_providers.dart';
import '../../../data/routine_repository.dart';
import '../../../domain/catalogue/name_match.dart';
import '../../../domain/catalogue/plan_offer.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../l10n/plan_texts_delegate.dart';
import '../../coaching/coaching.dart';
import '../../common/glass/glass.dart';
import '../program_library_state.dart';
import '../routines/routine_sheet.dart';
import '../templates/offer_actions.dart';
import '../templates/offer_text.dart';
import '../templates/plan_card.dart' show ownedText;
import 'library_parts.dart';

/// Finds one of the lifter's routines or programs, or a ready-made plan,
/// by name, from the Workouts tab's search.
class WorkoutsSearchScreen extends ConsumerStatefulWidget {
  const WorkoutsSearchScreen({super.key});

  @override
  ConsumerState<WorkoutsSearchScreen> createState() =>
      _WorkoutsSearchScreenState();
}

class _WorkoutsSearchScreenState extends ConsumerState<WorkoutsSearchScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return PageScaffold(
      extendBodyBehindAppBar: true,
      appBar: GlassAppBar(
        title: TextField(
          key: const ValueKey('wk_search_field'),
          autofocus: true,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: l10n.wkSearchHint,
            border: InputBorder.none,
            isDense: true,
          ),
          onChanged: (text) => setState(() => _query = text),
        ),
      ),
      body: Builder(builder: (context) => _results(context)),
    );
  }

  Widget _results(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final routines = [
      for (final r
          in ref.watch(routinesProvider).value ?? const <StoredRoutine>[])
        if (nameMatches(r.routine.name, _query) ||
            nameMatches(l10n.routineName(r.routine.name), _query))
          r.routine,
    ];
    final folders = ref.watch(routineFolderNamesProvider);
    final programs = [
      for (final p
          in ref.watch(programLibraryProvider).value ?? const <StoredProgram>[])
        if (nameMatches(p.program.name, _query) ||
            nameMatches(l10n.plan(p.program.name), _query))
          p,
    ];
    final offers = _readyMade(l10n);
    final nothing = routines.isEmpty && programs.isEmpty && offers.isEmpty;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24).underBars(context),
      children: [
        if (_query.trim().isNotEmpty && nothing)
          Padding(
            padding: const EdgeInsets.all(32),
            child: Text(
              l10n.wkSearchNothing(_query.trim()),
              textAlign: TextAlign.center,
              style: AppText.bodySm.copyWith(color: c.mu),
            ),
          ),
        if (routines.isNotEmpty)
          LibrarySection(
            title: l10n.rtSegmentRoutines,
            child: LibraryList(
              children: [
                for (final routine in routines)
                  LibraryRow(
                    icon: Icons.list_alt_rounded,
                    title: l10n.routineName(routine.name),
                    subtitle: folders[routine.id],
                    onTap: () => openRoutine(context, ref, routine),
                  ),
              ],
            ),
          ),
        if (programs.isNotEmpty)
          LibrarySection(
            title: l10n.programLibrary,
            child: LibraryList(
              children: [
                for (final entry in programs)
                  LibraryRow(
                    icon: Icons.event_note_rounded,
                    title: l10n.plan(entry.program.name),
                    subtitle: entry.isActive ? l10n.wkActiveProgram : null,
                    onTap: () => context.push(
                      entry.isActive ? programRoute : programLibraryRoute,
                    ),
                  ),
              ],
            ),
          ),
        if (offers.isNotEmpty)
          LibrarySection(
            title: l10n.wkReadyMade,
            child: LibraryList(
              children: [for (final offer in offers) _offerRow(l10n, offer)],
            ),
          ),
      ],
    );
  }

  /// The ready-made plans that match; none while a coach brings the plans.
  List<PlanOffer> _readyMade(AppLocalizations l10n) {
    if (watchPlanManager(ref) != null) return const [];
    final offers = ref.watch(planOffersProvider(l10n.localeName)).value;
    return [
      for (final offer in offers ?? const <PlanOffer>[])
        if (nameMatches(offer.name, _query) ||
            nameMatches(l10n.plan(offer.name), _query))
          offer,
    ];
  }

  Widget _offerRow(AppLocalizations l10n, PlanOffer offer) {
    final owned = ref.watch(ownedOffersProvider).value ?? const {};
    return LibraryRow(
      key: ValueKey('wk_found_${offer.id}'),
      icon: Icons.menu_book_rounded,
      title: l10n.plan(offer.name),
      subtitle: owned.contains(offer.id)
          ? ownedText(l10n, offer)
          : offerFacts(l10n, offer),
      onTap: () => openPlanOffer(context, ref, offer),
    );
  }
}
