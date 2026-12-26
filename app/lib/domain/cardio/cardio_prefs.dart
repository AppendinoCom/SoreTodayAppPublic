import '../profile/training_profile.dart';
import 'cardio_modality.dart';
import 'cardio_shape.dart';
import 'session_builder.dart';

export '../profile/training_profile.dart' show TrainingGoal;
export 'cardio_shape.dart';

/// What the lifter trains for: the goal of the training profile, the one
/// place it is kept. Cardio reads it from there.
typedef CardioGoal = TrainingGoal;

/// What the goal means for cardio.
extension CardioGoalRules on TrainingGoal {
  /// Cardio is there to support lifting: little of it, nothing hard.
  bool get isLiftingFirst =>
      this == TrainingGoal.buildMuscle || this == TrainingGoal.getStronger;
}

/// The lifter's cardio settings, stored as one JSON object under
/// [cardioPrefsKey]; the [goal] is the training profile's and is not
/// stored here.
///
/// The week has a target in minutes ([weeklyMinutes]) made of two kinds
/// of cardio: short blocks [afterLifting] and sessions of their own on
/// days without lifting ([standalone]). Settings stored before the
/// target (days a week × minutes a session) are read as that product.
class CardioPrefs {
  const CardioPrefs({
    this.goal = CardioGoal.generalFitness,
    this.focus = RunFocus.keepFit,
    this.weeklyMinutes = 90,
    this.afterLifting = const CardioShape(minutes: 15),
    this.standalone = const CardioShape(on: true, minutes: 30),
    this.skipped = const {},
  });

  /// What a [goal] gets when the lifter never set anything: fat loss the
  /// most, getting stronger the least; lifting-first goals no block
  /// after lifting (their Smart workout never had one by default).
  factory CardioPrefs.defaultFor(CardioGoal goal) => switch (goal) {
    TrainingGoal.loseFat => CardioPrefs(
      goal: goal,
      afterLifting: const CardioShape(on: true, minutes: 15),
    ),
    TrainingGoal.generalFitness => CardioPrefs(
      goal: goal,
      weeklyMinutes: 60,
      afterLifting: const CardioShape(on: true, minutes: 10),
    ),
    TrainingGoal.buildMuscle => CardioPrefs(
      goal: goal,
      weeklyMinutes: 40,
      afterLifting: const CardioShape(minutes: 10),
      standalone: const CardioShape(on: true, minutes: 20),
    ),
    TrainingGoal.getStronger => CardioPrefs(
      goal: goal,
      weeklyMinutes: 20,
      afterLifting: const CardioShape(minutes: 10),
      standalone: const CardioShape(on: true, minutes: 20),
    ),
  };

  /// Reads stored settings, with [goal] from the training profile;
  /// nothing stored is [CardioPrefs.defaultFor] the goal.
  factory CardioPrefs.fromJson(
    Object? json, {
    CardioGoal goal = CardioGoal.generalFitness,
  }) {
    final base = CardioPrefs.defaultFor(goal);
    if (json is! Map<String, Object?>) return base;
    final skipped = {
      for (final id in (json['skip'] as List<Object?>? ?? const []))
        if (id is String) ?CardioModality.ofId(id),
    };
    final focus = RunFocus.ofName(json['focus'] as String?);
    if (json['weeklyMinutes'] is! num) {
      return _migrated(json, base, focus: focus, skipped: skipped);
    }
    return CardioPrefs(
      goal: goal,
      focus: focus,
      weeklyMinutes: (json['weeklyMinutes'] as num).round().clamp(
        weeklyRange.min,
        weeklyRange.max,
      ),
      afterLifting: CardioShape.fromJson(
        json['afterLifting'],
        fallback: base.afterLifting,
        range: afterLiftingRange,
      ),
      standalone: CardioShape.fromJson(
        json['standalone'],
        fallback: base.standalone,
        range: standaloneRange,
      ),
      skipped: skipped,
    );
  }

  /// Settings stored before the weekly target: the target is days ×
  /// minutes, sessions of their own keep the old length, the block after
  /// lifting is on as the goal's default has it, and the old favourite
  /// is the preferred activity of both.
  static CardioPrefs _migrated(
    Map<String, Object?> json,
    CardioPrefs base, {
    required RunFocus focus,
    required Set<CardioModality> skipped,
  }) {
    final days = ((json['days'] as num?)?.round() ?? 3).clamp(1, 7);
    final minutes = ((json['minutes'] as num?)?.round() ?? 30).clamp(10, 180);
    final favourite = CardioModality.ofId(json['favourite'] as String?);
    return CardioPrefs(
      goal: base.goal,
      focus: focus,
      weeklyMinutes: (days * minutes).clamp(weeklyRange.min, weeklyRange.max),
      afterLifting: base.afterLifting.copyWith(activity: () => favourite),
      standalone: CardioShape(
        on: true,
        minutes: minutes.clamp(standaloneRange.min, standaloneRange.max),
        activity: favourite,
      ),
      skipped: skipped,
    );
  }

  final CardioGoal goal;
  final RunFocus focus;

  /// Minutes of cardio a week; 0 is no cardio planned.
  final int weeklyMinutes;

  /// The short block after lifting.
  final CardioShape afterLifting;

  /// A session of its own on a day without lifting.
  final CardioShape standalone;

  /// Activities the lifter does not do ("Activities I do" left unticked):
  /// never suggested or planned for them. What they plan or log
  /// themselves is theirs, and they can still start one by hand.
  final Set<CardioModality> skipped;

  /// Whether the app plans cardio for the lifter at all: a target above
  /// 0 and at least one kind on. Both kinds off is no cardio planned,
  /// whatever the target says.
  bool get plansCardio =>
      weeklyMinutes > 0 && (afterLifting.on || standalone.on);

  /// The length of a usual session: one of its own when those are on,
  /// else a block after lifting.
  int get minutes => standalone.on || !afterLifting.on
      ? standalone.minutes
      : afterLifting.minutes;

  /// The activity picked first for a session of its own when it is
  /// there; a block after lifting has its own ([afterLifting]).
  CardioModality? get favourite => standalone.activity ?? afterLifting.activity;

  /// Whether the lifter does [modality], so it may be offered.
  bool does(CardioModality modality) => !skipped.contains(modality);

  /// [available] without what the lifter does not do.
  Set<CardioModality> doneOf(Iterable<CardioModality> available) => {
    for (final m in available)
      if (does(m)) m,
  };

  /// The preferred activity of [shape] if the lifter can do it among
  /// [available], else `null` (any).
  CardioModality? preferredAmong(
    CardioShape shape,
    Iterable<CardioModality> available,
  ) {
    final wanted = shape.activity;
    if (wanted == null || !does(wanted)) return null;
    return available.contains(wanted) ? wanted : null;
  }

  CardioPrefs copyWith({
    CardioGoal? goal,
    RunFocus? focus,
    int? weeklyMinutes,
    CardioShape? afterLifting,
    CardioShape? standalone,
    Set<CardioModality>? skipped,
  }) => CardioPrefs(
    goal: goal ?? this.goal,
    focus: focus ?? this.focus,
    weeklyMinutes: weeklyMinutes ?? this.weeklyMinutes,
    afterLifting: afterLifting ?? this.afterLifting,
    standalone: standalone ?? this.standalone,
    skipped: skipped ?? this.skipped,
  );

  /// The stored shape. `days`, `minutes` and `favourite` are what
  /// clients from before the weekly target read: about the same week.
  Map<String, Object?> toJson() => {
    'focus': focus.name,
    'weeklyMinutes': weeklyMinutes,
    'afterLifting': afterLifting.toJson(),
    'standalone': standalone.toJson(),
    'days': legacyDays,
    'minutes': minutes,
    'favourite': ?favourite?.id,
    if (skipped.isNotEmpty)
      'skip': [
        for (final m in CardioModality.values)
          if (skipped.contains(m)) m.id,
      ],
  };

  /// The target as days a week of [minutes], for older clients.
  int get legacyDays => (weeklyMinutes / minutes).ceil().clamp(1, 7);

  @override
  bool operator ==(Object other) =>
      other is CardioPrefs &&
      other.goal == goal &&
      other.focus == focus &&
      other.weeklyMinutes == weeklyMinutes &&
      other.afterLifting == afterLifting &&
      other.standalone == standalone &&
      other.skipped.length == skipped.length &&
      other.skipped.containsAll(skipped);

  @override
  int get hashCode => Object.hash(
    goal,
    focus,
    weeklyMinutes,
    afterLifting,
    standalone,
    Object.hashAllUnordered(skipped),
  );
}

/// The settings key of [CardioPrefs].
const cardioPrefsKey = 'cardio';
