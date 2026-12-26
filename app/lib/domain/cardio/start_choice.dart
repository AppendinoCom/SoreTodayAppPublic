import 'cardio_block.dart';
import 'cardio_modality.dart';
import 'cardio_segment.dart';
import 'cardio_template.dart';
import 'guided_intent.dart';
import 'session_goal.dart';

/// The three ways to start an activity.
enum StartWay {
  /// No goal: start at once; the app only measures.
  justGo,

  /// A time or a distance to reach.
  goal,

  /// A session built from blocks (warm-up, steady, interval sets,
  /// cool-down), filled in from a template. Stored as `guided`, its name
  /// from when a guided session was an intent and a duration.
  guided;

  static StartWay? ofName(String? name) {
    for (final way in values) {
      if (way.name == name) return way;
    }
    return null;
  }
}

/// How the lifter last started one activity: the way, and the goal and
/// the built session they last set (each kept even when the other way
/// was used, so switching back finds them). A choice stored before
/// sessions were built has a guided intent and minutes instead.
class StartChoice {
  const StartChoice({
    this.way = StartWay.justGo,
    this.goal,
    this.intent,
    this.minutes,
    this.template,
    this.blocks,
  });

  /// Reads a stored choice; `null` for anything that is not one.
  static StartChoice? fromJson(Object? json) {
    if (json is! Map) return null;
    final way = StartWay.ofName(json['way'] as String?);
    if (way == null) return null;
    final minutes = json['minutes'];
    final segments = json['segments'];
    return StartChoice(
      way: way,
      goal: SessionGoal.fromJson(json['goal']),
      intent: GuidedIntent.ofName(json['intent'] as String?),
      minutes: minutes is num && minutes > 0 ? minutes.round() : null,
      template: CardioTemplate.ofName(json['template'] as String?),
      blocks: segments is List && segments.isNotEmpty
          ? blocksOfSegments([
              for (final s in segments.whereType<Map<Object?, Object?>>())
                CardioSegment.fromJson(s.cast<String, Object?>()),
            ])
          : null,
    );
  }

  final StartWay way;
  final SessionGoal? goal;
  final GuidedIntent? intent;
  final int? minutes;

  /// The template the last built session started from.
  final CardioTemplate? template;

  /// The last built session's blocks; stored as their flat segments.
  final List<CardioBlock>? blocks;

  /// The template to open the builder on: the last one, else the one of
  /// the guided intent stored before there were blocks.
  CardioTemplate? get lastTemplate =>
      template ?? (intent == null ? null : CardioTemplate.ofIntent(intent!));

  Map<String, Object?> toJson() => {
    'way': way.name,
    'goal': ?goal?.toJson(),
    'intent': ?intent?.name,
    'minutes': ?minutes,
    'template': ?template?.name,
    if (blocks case final blocks?)
      'segments': [for (final s in segmentsOfBlocks(blocks)) s.toJson()],
  };

  @override
  bool operator ==(Object other) =>
      other is StartChoice &&
      other.way == way &&
      other.goal == goal &&
      other.intent == intent &&
      other.minutes == minutes &&
      other.template == template &&
      _sameBlocks(other.blocks, blocks);

  @override
  int get hashCode =>
      Object.hash(way, goal, intent, minutes, template, blocks?.length);
}

bool _sameBlocks(List<CardioBlock>? a, List<CardioBlock>? b) {
  if (a == null || b == null) return a == b;
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

/// How each activity was last started, stored as one JSON object
/// (`{"run": {"way": "guided", "intent": "fatBurn", "minutes": 15}}`)
/// under [key].
class LastStartChoices {
  const LastStartChoices([this.choices = const {}]);

  factory LastStartChoices.fromJson(Object? json) {
    if (json is! Map) return const LastStartChoices();
    return LastStartChoices({
      for (final MapEntry(:key, :value) in json.entries)
        ?CardioModality.ofId(key as String?): ?StartChoice.fromJson(value),
    });
  }

  /// The settings key.
  static const key = 'cardioStarts';

  final Map<CardioModality, StartChoice> choices;

  /// The choice to open [modality]'s sheet on: the last one; else, from
  /// before there were ways, the last goal ([earlierGoal]) as a goal or
  /// Just go; else Just go.
  StartChoice of(CardioModality modality, {SessionGoal? earlierGoal}) {
    final last = choices[modality];
    if (last != null) return last;
    if (earlierGoal == null || earlierGoal.isOpen) return const StartChoice();
    return StartChoice(way: StartWay.goal, goal: earlierGoal);
  }

  LastStartChoices withChoice(CardioModality modality, StartChoice choice) =>
      LastStartChoices({...choices, modality: choice});

  Map<String, Object?> toJson() => {
    for (final MapEntry(:key, :value) in choices.entries)
      key.id: value.toJson(),
  };
}
