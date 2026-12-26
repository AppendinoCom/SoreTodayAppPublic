import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../data/recovery_providers.dart';
import '../../domain/recovery/recovery.dart';
import '../../domain/recovery/recovery_summary.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/recovery/body_figure.dart';
import '../common/recovery/recovery_format.dart';
import '../common/stats/muscle_labels.dart';
import '../common/stats/stats_widgets.dart';
import 'recovery_widgets.dart';
import '../common/glass/glass.dart';

/// The recovery map: the body front and back with every muscle in the
/// colour of how recovered it is, the muscles listed by part of the
/// body, and the way to a workout generated from it.
class RecoveryScreen extends ConsumerStatefulWidget {
  const RecoveryScreen({super.key});

  @override
  ConsumerState<RecoveryScreen> createState() => _RecoveryScreenState();
}

class _RecoveryScreenState extends ConsumerState<RecoveryScreen> {
  String? _selected;

  void _select(String muscle) =>
      setState(() => _selected = _selected == muscle ? null : muscle);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final state = ref.watch(recoveryProvider);
    return PageScaffold(
      extendBodyBehindAppBar: true,
      appBar: GlassAppBar(title: Text(l10n.recTitle)),
      body: Builder(
        // Below the scaffold: its context knows the room the bars take.
        builder: (context) => ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 32).underBars(context),
          children: [
            _map(l10n, state),
            const SizedBox(height: 12),
            GenerateBanner(onTap: () => context.push(generateRoute)),
            for (final region in recoveryRegions) ...[
              SectionHeader(
                regionLabel(l10n, region),
                detail: l10n.recPercent(
                  (state.freshnessOfRegion(region) * 100).round(),
                ),
              ),
              StatsCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 6,
                ),
                child: Column(
                  children: [
                    for (final muscle in musclesOfRegion(state, region))
                      MuscleRow(
                        muscle: muscle,
                        now: state.at,
                        isSelected: muscle.muscle == _selected,
                        onTap: () => _select(muscle.muscle),
                      ),
                  ],
                ),
              ),
            ],
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 24, 4, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.recHowTitle,
                    style: AppText.secondary.copyWith(
                      fontWeight: FontWeight.w600,
                      color: c.mu,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.recHowBody,
                    style: AppText.secondary.copyWith(color: c.mu),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// The figure front and back, what it says in words and what its
  /// colours mean.
  Widget _map(AppLocalizations l10n, RecoveryState state) {
    final c = context.c;
    return StatsCard(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final side in BodySide.values)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Column(
                      children: [
                        BodyFigure(
                          key: Key('recovery_figure_${side.name}'),
                          side: side,
                          freshnessOf: state.freshnessOf,
                          selected: _selected,
                          onMuscle: _select,
                        ),
                        const SizedBox(height: 8),
                        Text(switch (side) {
                          BodySide.front => l10n.recFront,
                          BodySide.back => l10n.recBack,
                        }, style: AppText.caption.copyWith(color: c.mu)),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          _detail(l10n, state),
          const SizedBox(height: 12),
          const FreshnessLegend(),
        ],
      ),
    );
  }

  /// What the map says in words: the muscle that was tapped, or the
  /// whole picture.
  Widget _detail(AppLocalizations l10n, RecoveryState state) {
    final c = context.c;
    final muscle = _selected == null ? null : state.of(_selected!);
    final String title, body;
    if (muscle != null) {
      title =
          '${muscleLabel(l10n, muscle.muscle)} · '
          '${l10n.recPercent(muscle.percent)}';
      body = readyLabel(l10n, muscle, state.at);
    } else if (state.isAllFresh) {
      title = l10n.recAllFresh;
      body = l10n.recAllFreshBody;
    } else {
      final tired = tiredMuscles(state, limit: 3);
      final ready = readyRegions(state);
      title = tired.isEmpty
          ? l10n.recReady
          : l10n.recCardTired(
              [for (final muscle in tired) muscleLabel(l10n, muscle.muscle)]
                  .join(', '),
            );
      body = ready.isEmpty
          ? l10n.recResting
          : l10n.recCardFresh(
              [for (final region in ready) regionLabel(l10n, region)]
                  .join(', '),
            );
    }
    return Column(
      key: const Key('recovery_detail'),
      children: [
        Text(
          title,
          textAlign: TextAlign.center,
          style: AppText.cardTitleSm.copyWith(color: c.tx),
        ),
        const SizedBox(height: 2),
        Text(
          body,
          textAlign: TextAlign.center,
          style: AppText.caption.copyWith(color: c.mu),
        ),
      ],
    );
  }
}
