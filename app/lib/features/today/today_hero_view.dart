import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import 'hero_done.dart';
import 'hero_in_progress.dart';
import 'hero_open_day.dart';
import 'hero_planned.dart';
import 'hero_program.dart';
import 'hero_rest.dart';
import 'today_hero_provider.dart';

/// The card at the top of Today for [state]; a quiet placeholder of about
/// its height while what it is made from loads.
class TodayHeroView extends StatelessWidget {
  const TodayHeroView({required this.state, super.key});

  final TodayHeroState? state;

  @override
  Widget build(BuildContext context) => switch (state) {
    null => _Loading(),
    final HeroInProgress s => InProgressHero(state: s),
    final HeroFirstRun s => FirstRunHero(state: s),
    final HeroPlanned s => PlannedHero(state: s),
    HeroProgramPaused() => const ProgramStandingHero(isPaused: true),
    HeroCycleDone() => const ProgramStandingHero(isPaused: false),
    final HeroDone s => DoneHero(state: s),
    final HeroRest s => RestHero(state: s),
    final HeroNothingPlanned s => NothingPlannedHero(state: s),
  };
}

class _Loading extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Container(
    key: const ValueKey('today_hero_loading'),
    height: 180,
    decoration: BoxDecoration(
      color: context.c.card,
      borderRadius: BorderRadius.circular(AppRadii.card),
      border: Border.all(color: context.c.bd),
    ),
  );
}
