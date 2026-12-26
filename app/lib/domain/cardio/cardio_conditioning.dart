import 'dart:math' as math;

import 'package:collection/collection.dart';

import '../generator/conditioning.dart';
import '../library/muscles.dart';
import '../week_planner/strength_load.dart';
import 'after_lifting.dart';
import 'cardio_catalogue.dart';
import 'cardio_equipment.dart';
import 'cardio_finisher.dart';
import 'cardio_modality.dart';
import 'cardio_paces.dart';
import 'cardio_plan.dart';
import 'cardio_prefs.dart';
import 'cardio_segment.dart';
import 'cardio_session.dart';
import 'modality_choice.dart';
import 'cardio_muscles.dart';

/// The id of the slot a conditioning block becomes; the generator's own
/// slots are numbered (`s1`, `s2`…).
const conditioningSlotId = 'conditioning';

/// No cardio block in a session shorter than this.
const minBlockSessionMinutes = 20;

/// A fat-loss session this long or longer ends with a zone 2 block.
const zone2SessionMinutes = 75;

/// The cardio coach as the Smart workout's conditioning planner. With
/// the lifter's settings ([prefs]) it adds, unasked, the block after
/// lifting they set ([afterLiftingMinutes]): its length and activity,
/// easy zone 2 without a warm-up, none when that kind is off or the
/// week's target is met ([minutesLeft]); a block the accepted week plan
/// has on the day ([plannedMinutes]) sets its length. Without settings it picks a
/// block by the goal and the time ([placementFor]). Either way the
/// lifter can choose one by hand:
///
/// * a warm-up: a few easy minutes before the lifting;
/// * a finisher ([cardioFinisher]): HIIT for fat loss or fitness on fresh
///   legs, easy zone 2 otherwise;
/// * a zone 2 block: 15 to 20 easy minutes after the lifting.
///
/// Every block is done on a machine of the gym (outside only when the gym
/// has none) and becomes an ordinary cardio exercise of the workout.
class CardioConditioning implements ConditioningPlanner {
  const CardioConditioning({
    this.efforts = const [],
    this.skipped = const {},
    this.now,
    this.prefs,
    this.minutesLeft,
    this.plannedMinutes,
  });

  /// The lifter's best cardio efforts, for paces.
  final Iterable<CardioEffort> efforts;

  /// Activities the lifter does not do (`CardioPrefs.skipped`): never
  /// the block's.
  final Set<CardioModality> skipped;
  final DateTime? now;

  /// The lifter's cardio settings; `null` falls back to the goal.
  final CardioPrefs? prefs;

  /// Minutes the week's cardio target still needs; `null` when unknown
  /// (the block is then offered as if the target were not met).
  final int? minutesLeft;

  /// Minutes of the block after lifting the accepted week plan has on
  /// the workout's day (`blockMinutesOf`); the block then has that
  /// length, which already takes the rest of the week into account.
  /// `null` without such a block.
  final int? plannedMinutes;

  /// The leg muscles that carry most cardio.
  static const _legs = [
    Muscle.quads,
    Muscle.hamstrings,
    Muscle.glutes,
    Muscle.calves,
  ];

  @override
  ConditioningBlock? plan(ConditioningRequest request) {
    final prefs = this.prefs;
    if (prefs != null && request.choice == CardioBlockChoice.auto) {
      return _afterLifting(request, prefs);
    }
    // Zone 2 (chosen, or asked by a leg day ahead) is what the lifter's
    // own block is: theirs when it is on, else the usual zone 2 block.
    if (prefs != null && request.choice == CardioBlockChoice.zone2) {
      final own = _afterLifting(request, prefs);
      if (own != null) return own;
    }
    final placement = placementFor(request);
    if (placement == null) return null;
    final available = _machinesFirst(
      modalitiesAt(request.gym).difference(skipped),
    );
    final legs = _legFreshness(request);
    final session = switch (placement) {
      CardioBlockPlacement.warmUp => _warmUp(available, request),
      CardioBlockPlacement.finisher => cardioFinisher(
        available: available,
        goal: request.profile.goal,
        legFreshness: legs,
        minutes: _finisherMinutes(request),
        efforts: efforts,
        skipped: skipped,
        now: now,
      ),
      // A lifting-first goal never gets the hard finisher: zone 2 it is.
      CardioBlockPlacement.zone2 => cardioFinisher(
        available: available,
        goal: CardioGoal.buildMuscle,
        legFreshness: legs,
        minutes: request.sessionMinutes >= 60 ? 20 : 15,
        efforts: efforts,
        skipped: skipped,
        now: now,
      ),
    };
    return _block(session, placement, request);
  }

  /// [session] as the block at [placement]; on a lighter day
  /// ([ConditioningRequest.easyMaxMinutes]) a block after the lifting
  /// becomes easy zone 2 on the same machine, at most that long.
  static ConditioningBlock _block(
    CardioSession session,
    CardioBlockPlacement placement,
    ConditioningRequest request,
  ) {
    final cap = request.easyMaxMinutes;
    if (cap != null && placement != CardioBlockPlacement.warmUp) {
      session = afterLiftingSession(
        session.modality,
        math.min(session.minutes, cap),
      );
      placement = CardioBlockPlacement.zone2;
    }
    final exerciseId = cardioExerciseId(session.modality);
    return ConditioningBlock(
      minutes: session.minutes,
      exerciseId: exerciseId,
      placement: placement,
      slot: cardioSlot(session, id: conditioningSlotId, exerciseId: exerciseId),
    );
  }

  /// The block after lifting of [prefs], or none.
  ConditioningBlock? _afterLifting(
    ConditioningRequest request,
    CardioPrefs prefs,
  ) {
    if (request.sessionMinutes < minBlockSessionMinutes) return null;
    final focus = request.focus;
    final legDay = focus != null && loadOfFocus(focus).legHeavy;
    final planned = plannedMinutes;
    final minutes = planned != null && (minutesLeft ?? 1) > 0
        ? math.min(planned, legDay ? legDayBlockMinutes : planned)
        : afterLiftingMinutes(
            prefs,
            minutesLeft: minutesLeft ?? prefs.weeklyMinutes,
            legDay: legDay,
          );
    if (minutes == null) return null;
    final available = modalitiesAt(request.gym).difference(skipped);
    final session = afterLiftingSession(
      afterLiftingModality(prefs, _machinesFirst(available)),
      minutes,
    );
    return _block(session, CardioBlockPlacement.zone2, request);
  }

  /// The block [request] gets: the one chosen, else by the goal and the
  /// time. Fat loss: a zone 2 block from [zone2SessionMinutes], a finisher
  /// from 30; general fitness: a finisher from 45; building muscle and
  /// getting stronger: none unless chosen, as before. Nothing in a session
  /// under [minBlockSessionMinutes].
  static CardioBlockPlacement? placementFor(ConditioningRequest request) {
    final minutes = request.sessionMinutes;
    if (minutes < minBlockSessionMinutes) return null;
    if (request.choice == CardioBlockChoice.none) return null;
    if (request.choice.placement case final chosen?) return chosen;
    return switch (request.profile.goal) {
      CardioGoal.loseFat when minutes >= zone2SessionMinutes =>
        CardioBlockPlacement.zone2,
      CardioGoal.loseFat when minutes >= 30 => CardioBlockPlacement.finisher,
      CardioGoal.generalFitness when minutes >= 45 =>
        CardioBlockPlacement.finisher,
      _ => null,
    };
  }

  /// The default's minutes, or ten when the lifter asked for a finisher
  /// the default would not give.
  static int _finisherMinutes(ConditioningRequest request) =>
      const DefaultConditioning().plan(request)?.minutes ?? 10;

  /// Five easy minutes, eight in a long session, on the machine that
  /// spares the legs most.
  static CardioSession _warmUp(
    Set<CardioModality> available,
    ConditioningRequest request,
  ) {
    final modality =
        suitedTo(CardioSessionType.easy)
            .where(available.contains)
            .sortedBy<num>((m) => m.legLoad)
            .firstOrNull ??
        available.firstOrNull ??
        CardioModality.walk;
    final minutes = request.sessionMinutes >= 75 ? 8 : 5;
    return CardioSession(
      type: CardioSessionType.easy,
      modality: modality,
      segments: [
        CardioSegment(
          seconds: minutes * 60,
          target: const CardioTarget(kind: SegmentKind.warmup, effort: 3),
        ),
      ],
    );
  }

  static double _legFreshness(ConditioningRequest request) {
    final recovery = request.recovery;
    if (recovery == null) return 1;
    return _legs.map(recovery.freshnessOf).reduce(math.min);
  }

  /// [available] without running and walking outside when there is a
  /// machine: a block in the session is done where the lifting is.
  static Set<CardioModality> _machinesFirst(Set<CardioModality> available) {
    final machines = available.where((m) => !m.isOutdoors).toSet();
    return machines.isEmpty ? available : machines;
  }
}
