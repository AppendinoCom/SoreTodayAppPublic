import 'readiness.dart';
import 'readiness_answer.dart';
import 'readiness_confidence.dart';
import 'readiness_plan.dart';

/// Offers built but kept off until the slice that makes them true
/// (docs/wellness/READINESS_PLAN.md §11.13): an offer may not promise
/// what the app does not yet do.
class ReadinessPlanSwitches {
  const ReadinessPlanSwitches({
    this.holdOffer = false,
    this.cardioOffer = false,
  });

  /// What the app ships with: [holdOffer] since the tips hold weights
  /// (slice 3), [cardioOffer] since *Make it easier* eases the planned
  /// cardio (slice 4).
  static const shipped = ReadinessPlanSwitches(
    holdOffer: true,
    cardioOffer: true,
  );

  /// *Keep your weights today?* on a hold-zone day.
  final bool holdOffer;

  /// *Easier cardio today?* on a Low day with only cardio planned.
  final bool cardioOffer;
}

/// Which of the day's offers it is (§11.3, *The choices and texts*).
enum ReadinessOfferKind {
  /// *Keep your weights today?*
  hold,

  /// *Lighter today?*
  lighter,

  /// *Easier today?*, *Rest today* first.
  restFirst,

  /// *Easier cardio today?*, only cardio planned.
  cardio,
}

/// The day's offer: its kind, its buttons (the first is the main one) and
/// how sure the score is (the body adds a sentence when not full, §11.7).
class ReadinessOffer {
  const ReadinessOffer({required this.kind, required this.confidence});

  final ReadinessOfferKind kind;
  final ReadinessConfidence confidence;

  List<ReadinessChoice> get choices => switch (kind) {
    ReadinessOfferKind.hold => const [
      ReadinessChoice.hold,
      ReadinessChoice.asPlanned,
    ],
    ReadinessOfferKind.lighter || ReadinessOfferKind.cardio => const [
      ReadinessChoice.lighter,
      ReadinessChoice.move,
      ReadinessChoice.asPlanned,
    ],
    ReadinessOfferKind.restFirst => const [
      ReadinessChoice.rest,
      ReadinessChoice.lighter,
      ReadinessChoice.move,
      ReadinessChoice.asPlanned,
    ],
  };
}

/// The offer of a day whose [plan] is offered, with lifting or only
/// cardio still planned; `null` when nothing is offered or the offer is
/// still switched off ([switches]).
ReadinessOffer? readinessOfferOf(
  ReadinessPlan plan, {
  required bool liftingPlanned,
  required bool cardioPlanned,
  ReadinessPlanSwitches switches = ReadinessPlanSwitches.shipped,
}) {
  if (!plan.offered) return null;
  final ReadinessOfferKind kind;
  switch (plan.level) {
    case ReadinessLevel.asPlanned:
      return null;
    case ReadinessLevel.hold:
      // Only cardio planned: there are no weights to keep.
      if (!switches.holdOffer || !liftingPlanned) return null;
      kind = ReadinessOfferKind.hold;
    case ReadinessLevel.lighter:
      if (liftingPlanned) {
        kind = plan.restFirst
            ? ReadinessOfferKind.restFirst
            : ReadinessOfferKind.lighter;
      } else if (cardioPlanned && switches.cardioOffer) {
        kind = ReadinessOfferKind.cardio;
      } else {
        return null;
      }
  }
  return ReadinessOffer(kind: kind, confidence: plan.confidence);
}

/// How strong an offer is: as planned, hold, lighter, lighter with rest
/// first.
int _strength(ReadinessLevel level, bool restFirst) =>
    level.index * 2 + (restFirst ? 1 : 0);

/// Whether [answer] still stands against today's [level] (§11.3): a
/// milder score never takes an answer back; only a stronger level (hold
/// → lighter, or rest first, as with body signals off) asks again.
bool answerStands(
  ReadinessAnswer answer, {
  required ReadinessLevel level,
  required bool restFirst,
}) => _strength(level, restFirst) <= _strength(answer.level, answer.restFirst);

/// Today's level, whether it asks and what the answer given is still
/// worth ([todaysOffer]).
typedef TodaysOffer = ({
  ReadinessPlan plan,
  ReadinessOffer? offer,

  /// The answer still counts; a stronger level since asks again.
  bool stands,

  /// Taken back, the answer would be asked for again.
  bool canChange,
});

/// What today asks (§11.3): answered, the offer is gone unless the level
/// got stronger; a [started] workout locks the day.
TodaysOffer todaysOffer({
  required Readiness? readiness,
  required ReadinessBand? yesterday,
  required bool liftingPlanned,
  required bool cardioPlanned,
  required ReadinessPlanSettings settings,
  required bool started,
  required ReadinessAnswer? answer,
  ReadinessPlanSwitches switches = ReadinessPlanSwitches.shipped,
}) {
  ReadinessPlan planWith({required bool answered}) => readinessPlanOf(
    readiness: readiness,
    yesterday: yesterday,
    liftingPlanned: liftingPlanned,
    cardioPlanned: cardioPlanned,
    settings: settings,
    answered: answered,
    started: started,
  );
  ReadinessOffer? offerOf(ReadinessPlan plan) => readinessOfferOf(
    plan,
    liftingPlanned: liftingPlanned,
    cardioPlanned: cardioPlanned,
    switches: switches,
  );
  final unanswered = planWith(answered: false);
  final stands =
      answer != null &&
      (started ||
          answerStands(
            answer,
            level: unanswered.level,
            restFirst: unanswered.restFirst,
          ));
  final plan = stands ? planWith(answered: true) : unanswered;
  return (
    plan: plan,
    offer: offerOf(plan),
    stands: stands,
    canChange: stands && offerOf(unanswered) != null,
  );
}

/// What is applied on its own when the day's first workout starts
/// (§11.3, *Applying on its own*): the answer the day's offer would get
/// from *Keep weights* or *Go lighter*, when the lifter chose *On its own*
/// and the score is sure ([ReadinessConfidence.full]). `null` when the day
/// asks, or has nothing to apply. [lifting] says whether the workout has
/// a lift, [cardio] whether it has cardio: a cardio-only workout gets
/// *Make it easier* on a Low day under the same conditions. *Move it* and
/// *Rest today* are never applied on their own.
ReadinessChoice? choiceOnItsOwn({
  required Readiness? readiness,
  required ReadinessBand? yesterday,
  required ReadinessPlanSettings settings,
  required bool lifting,
  bool cardio = false,
  ReadinessPlanSwitches switches = ReadinessPlanSwitches.shipped,
}) {
  final plan = readinessPlanOf(
    readiness: readiness,
    yesterday: yesterday,
    liftingPlanned: lifting,
    cardioPlanned: cardio,
    settings: settings,
  );
  if (!plan.appliesOnItsOwn) return null;
  final offer = readinessOfferOf(
    plan,
    liftingPlanned: lifting,
    cardioPlanned: cardio,
    switches: switches,
  );
  return switch (offer?.kind) {
    ReadinessOfferKind.hold => ReadinessChoice.hold,
    ReadinessOfferKind.lighter ||
    ReadinessOfferKind.restFirst ||
    ReadinessOfferKind.cardio => ReadinessChoice.lighter,
    null => null,
  };
}
