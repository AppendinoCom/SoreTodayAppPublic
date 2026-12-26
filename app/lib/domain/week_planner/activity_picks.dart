import '../cardio/cardio_equipment.dart';
import '../cardio/cardio_modality.dart';
import 'activity_plan.dart';
import 'load_forecast.dart' show activityTypeOfModality;

/// One thing the lifter can plan: a way of doing cardio (a run outside, a
/// rower, a spin bike), lifting, a sport of their own, a hard day of
/// anything or a rest day.
class ActivityPick {
  const ActivityPick.cardio(CardioModality this.modality)
    : type = null,
      assert(modality != CardioModality.other);

  const ActivityPick.of(ActivityType this.type) : modality = null;

  /// The pick an activity already planned stands for: its modality where
  /// it has one (a run with none is a run outside), else its type.
  factory ActivityPick.ofPlan(ActivityPlan plan) {
    final modality = plan.cardioModality;
    if (modality == null || modality == CardioModality.other) {
      return ActivityPick.of(plan.type);
    }
    return ActivityPick.cardio(modality);
  }

  /// The cardio of a cardio pick; `null` for the others.
  final CardioModality? modality;

  /// The type of a pick that is not cardio; `null` for cardio.
  final ActivityType? type;

  /// The type it is planned as: a rower or a ski erg is a sport, a
  /// treadmill a run, a spin bike a ride.
  ActivityType get plannedType =>
      type ??
      activityTypeOfModality(modality ?? CardioModality.other) ??
      ActivityType.sport;

  /// The modality stored with the plan: only where the type alone would
  /// not say it (`ActivityPlan.modality`).
  CardioModality? get plannedModality =>
      modality == plannedType.cardioModality ? null : modality;

  /// Stable within the list: the modality's id or the type's name.
  String get key => modality?.id ?? plannedType.name;

  /// Covers a distance worth planning.
  bool get hasDistance => modality?.hasDistance ?? false;

  @override
  bool operator ==(Object other) =>
      other is ActivityPick && other.modality == modality && other.type == type;

  @override
  int get hashCode => Object.hash(modality, type);

  @override
  String toString() => 'ActivityPick($key)';
}

/// What the activity sheet offers: [top] the lifter actually does, most
/// likely first, always shown; [more] everything else the app knows,
/// behind one "More activities" row.
class ActivityChoices {
  const ActivityChoices({required this.top, required this.more});

  final List<ActivityPick> top;
  final List<ActivityPick> more;
}

/// Everything the app lets the lifter plan, in the catalogue's order.
final allActivityPicks = <ActivityPick>[
  const ActivityPick.of(ActivityType.strength),
  for (final m in CardioModality.values)
    if (m != CardioModality.other) ActivityPick.cardio(m),
  const ActivityPick.of(ActivityType.sport),
  const ActivityPick.of(ActivityType.hardDay),
  const ActivityPick.of(ActivityType.rest),
];

/// What tells how likely the lifter is to plan each pick.
class PickSignals {
  const PickSignals({
    required this.now,
    this.loggedCardio = const [],
    this.liftedAt = const [],
    this.planned = const [],
    this.favourite,
    this.afterLifting,
    this.skipped = const {},
    this.gymItems,
  });

  final DateTime now;

  /// Cardio sessions of the log: when and on what.
  final List<(DateTime, CardioModality)> loggedCardio;

  /// When the lifter lifted.
  final List<DateTime> liftedAt;

  /// Activities the lifter planned themselves, lately or still to come.
  final List<ActivityPlan> planned;

  /// The cardio settings' activity for sessions of their own.
  final CardioModality? favourite;

  /// The cardio settings' activity for the block after lifting, when on.
  final CardioModality? afterLifting;

  /// Unticked under "Activities I do" in the cardio settings.
  final Set<CardioModality> skipped;

  /// The equipment of every gym the lifter has, as catalogue items;
  /// `null` without a gym, so no machine is known to be there.
  final Set<String>? gymItems;
}

/// How far back the log and the plans count.
const pickLookBack = Duration(days: 56);

/// How many picks are shown before "More activities".
const topPickCount = 5;

/// Ranks every pick by how likely the lifter is to plan it and splits
/// the list ([ActivityChoices]):
///
/// * each session logged in the last 8 weeks: 3 (the last 2 weeks: 5);
/// * each activity they planned of it, lately or still to come: 2;
/// * the cardio settings' activity of their own sessions: 8; of the block
///   after lifting: 5;
/// * ticked under "Activities I do" when they unticked any: 4 (all are
///   ticked until then, so it says nothing);
/// * equipment for it at one of their gyms: 4;
/// * lifting: 6, this being a lifting app.
///
/// What scores nothing, or is unticked under "Activities I do", goes to
/// [ActivityChoices.more]. At most [topPickCount] lead; with fewer than
/// three, lifting, a run and a walk outside fill in. [current] (the pick
/// of an activity being changed) is always among the top.
ActivityChoices activityChoices(PickSignals signals, {ActivityPick? current}) {
  final scores = pickScores(signals);
  final ranked = [...allActivityPicks]
    ..sort((a, b) {
      final byScore = (scores[b] ?? 0).compareTo(scores[a] ?? 0);
      return byScore != 0
          ? byScore
          : allActivityPicks.indexOf(a).compareTo(allActivityPicks.indexOf(b));
    });
  bool offered(ActivityPick p) =>
      p.modality == null || !signals.skipped.contains(p.modality);
  final top = [
    for (final p in ranked)
      if ((scores[p] ?? 0) > 0 && offered(p)) p,
  ].take(topPickCount).toList();
  for (final fallback in _fallbacks) {
    if (top.length >= 3) break;
    if (!top.contains(fallback) && offered(fallback)) top.add(fallback);
  }
  if (current != null && !top.contains(current)) {
    if (top.length >= topPickCount) top.removeLast();
    top.add(current);
  }
  return ActivityChoices(
    top: top,
    more: [
      for (final p in allActivityPicks)
        if (!top.contains(p)) p,
    ],
  );
}

const _fallbacks = [
  ActivityPick.of(ActivityType.strength),
  ActivityPick.cardio(CardioModality.outdoorRun),
  ActivityPick.cardio(CardioModality.walk),
];

/// The score of each pick ([activityChoices] says how it is made).
Map<ActivityPick, double> pickScores(PickSignals s) {
  final scores = {for (final p in allActivityPicks) p: 0.0};
  void add(ActivityPick pick, double points) =>
      scores.update(pick, (v) => v + points, ifAbsent: () => points);
  double logged(DateTime at) {
    final age = s.now.difference(at);
    if (age.isNegative || age > pickLookBack) return 0;
    return age.inDays < 14 ? 5 : 3;
  }

  for (final (at, modality) in s.loggedCardio) {
    if (modality == CardioModality.other) {
      add(const ActivityPick.of(ActivityType.sport), logged(at));
    } else {
      add(ActivityPick.cardio(modality), logged(at));
    }
  }
  const lifting = ActivityPick.of(ActivityType.strength);
  add(lifting, 6);
  for (final at in s.liftedAt) {
    add(lifting, logged(at));
  }
  for (final plan in s.planned) {
    add(ActivityPick.ofPlan(plan), 2);
  }
  if (s.favourite case final m? when m != CardioModality.other) {
    add(ActivityPick.cardio(m), 8);
  }
  if (s.afterLifting case final m? when m != CardioModality.other) {
    add(ActivityPick.cardio(m), 5);
  }
  for (final m in CardioModality.values) {
    if (m == CardioModality.other) continue;
    final pick = ActivityPick.cardio(m);
    if (s.skipped.isNotEmpty && !s.skipped.contains(m)) add(pick, 4);
    final keys = cardioEquipmentKeys[m] ?? const [];
    if (s.gymItems case final items? when keys.any(items.contains)) {
      add(pick, 4);
    }
  }
  return scores;
}
