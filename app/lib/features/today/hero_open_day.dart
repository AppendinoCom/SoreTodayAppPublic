import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../data/onboarding_providers.dart';
import '../../data/routine_providers.dart';
import '../../data/routine_repository.dart';
import '../../domain/onboarding/onboarding_profile.dart';
import '../../domain/today/today_hero_state.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../l10n/plan_texts_delegate.dart';
import '../generate/smart_entry.dart';
import '../program/program.dart';
import 'hero_frame.dart';

/// Nothing is planned today: the Smart workout made for today is the one
/// thing offered; the lifter's routines follow under the card.
class NothingPlannedHero extends StatelessWidget {
  const NothingPlannedHero({required this.state, super.key});

  final HeroNothingPlanned state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    return HeroFrame(
      name: state.name,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HeroHeading(
            eyebrow: l10n.thNothingEyebrow,
            eyebrowColor: c.mu,
            title: l10n.thNothingTitle,
          ),
          const SizedBox(height: 14),
          const SmartTodayOffer(),
        ],
      ),
    );
  }
}

/// How many routines follow the nothing-planned card.
const routinesShown = 3;

/// "Or one of your routines": up to [routinesShown], each started with
/// one tap, and the way to all of them.
class TodayRoutines extends ConsumerWidget {
  const TodayRoutines({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final routines = [
      for (final entry
          in ref.watch(routinesProvider).value ?? const <StoredRoutine>[])
        if (!entry.routine.isRest) entry.routine,
    ];
    if (routines.isEmpty) return const SizedBox.shrink();
    return Column(
      key: const ValueKey('today_routines'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 0, 0, 4),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  l10n.thRoutinesTitle,
                  style: AppText.section.copyWith(color: c.tx),
                ),
              ),
              TextButton(
                key: const ValueKey('today_all_routines'),
                onPressed: () => showPlans(context, ref, PlansSegment.routines),
                child: Text(l10n.thAllRoutines(routines.length)),
              ),
            ],
          ),
        ),
        SurfaceCard(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            children: [
              for (final (index, routine)
                  in routines.take(routinesShown).indexed) ...[
                if (index > 0) Divider(height: 1, indent: 64, color: c.divider),
                ListTile(
                  key: ValueKey('today_routine_${routine.id}'),
                  leading: IconTile(
                    Icons.article_outlined,
                    color: c.mu,
                    tint: c.seg,
                  ),
                  title: Text(
                    l10n.routineName(routine.name),
                    style: AppText.cardTitleSm.copyWith(color: c.tx),
                  ),
                  subtitle: Text(
                    describeRoutine(l10n, routine),
                    style: AppText.caption.copyWith(color: c.mu),
                  ),
                  onTap: () => openRoutine(context, ref, routine),
                  trailing: IconButton.filledTonal(
                    key: ValueKey('today_start_routine_${routine.id}'),
                    tooltip: l10n.startWorkout,
                    onPressed: () =>
                        startFreeWorkout(context, ref, routine: routine),
                    style: IconButton.styleFrom(
                      backgroundColor: c.ac.withValues(alpha: 0.14),
                    ),
                    // Its own colour: the tile's would grey it out.
                    icon: Icon(Icons.play_arrow_rounded, color: c.acd),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// Nothing ever trained and no program: the one step that makes Today
/// useful, a program, or an empty workout to start right away.
class FirstRunHero extends ConsumerWidget {
  const FirstRunHero({required this.state, super.key});

  final HeroFirstRun state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final began = ref.watch(onboardingProfileProvider).value?.startChoice;
    // Began with the Smart workout: today's leads, as on later days.
    if (firstRunLeadsWithSmart(began)) {
      return HeroFrame(
        name: state.name,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            HeroHeading(eyebrow: l10n.thWelcome, title: l10n.thFirstTitle),
            const SizedBox(height: 14),
            const SmartTodayOffer(key: ValueKey('today_first_smart')),
            const SizedBox(height: 4),
            QuietLink(
              key: const ValueKey('today_pick_program'),
              label: l10n.thPickProgram,
              onPressed: () => showPlans(context, ref, PlansSegment.templates),
            ),
          ],
        ),
      );
    }
    return HeroFrame(
      name: state.name,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HeroHeading(eyebrow: l10n.thWelcome, title: l10n.thFirstTitle),
          const SizedBox(height: 8),
          Text(l10n.thFirstBody, style: AppText.bodySm.copyWith(color: c.mu)),
          const SizedBox(height: 18),
          HeroPrimaryButton(
            key: const ValueKey('today_pick_program'),
            label: l10n.thPickProgram,
            plays: false,
            onPressed: () => showPlans(context, ref, PlansSegment.templates),
          ),
          const SizedBox(height: 4),
          QuietLink(
            key: const ValueKey('today_start_empty'),
            label: l10n.thStartEmpty,
            onPressed: () => startFreeWorkout(context, ref),
          ),
        ],
      ),
    );
  }
}
