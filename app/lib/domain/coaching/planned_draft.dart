import '../week_plan/calendar_day.dart';
import 'client_calendar.dart';

enum PlannedKind { strength, cardio, rest }

/// The cardio types a planned cardio session can name (the API's
/// `PlannedCardioDocument.type`).
const plannedCardioTypes = [
  'easy',
  'long',
  'tempo',
  'intervals',
  'hills',
  'hiit',
  'recoveryWalk',
  'runWalk',
];

/// A coach's planned session for a client as the form holds it.
class PlannedDraft {
  const PlannedDraft({
    required this.day,
    this.kind = PlannedKind.strength,
    this.title = '',
    this.minutes,
    this.routineId,
    this.cardioType,
  });

  /// The form for [item], as stored.
  factory PlannedDraft.of(PlannedItem item) {
    final strength = _map(item.document['strength']);
    final cardio = _map(item.document['cardio']);
    return PlannedDraft(
      day: item.day,
      kind: PlannedKind.values.firstWhere(
        (kind) => kind.name == item.kind,
        orElse: () => PlannedKind.strength,
      ),
      title: item.document['title'] as String? ?? '',
      minutes: (item.document['minutes'] as num?)?.toInt(),
      routineId: strength['routineId'] as String?,
      cardioType: cardio['type'] as String?,
    );
  }

  final CalendarDay day;
  final PlannedKind kind;
  final String title;
  final int? minutes;
  final String? routineId;
  final String? cardioType;

  PlannedDraft copyWith({
    PlannedKind? kind,
    String? title,
    int? Function()? minutes,
    String? Function()? routineId,
    String? Function()? cardioType,
  }) => PlannedDraft(
    day: day,
    kind: kind ?? this.kind,
    title: title ?? this.title,
    minutes: minutes == null ? this.minutes : minutes(),
    routineId: routineId == null ? this.routineId : routineId(),
    cardioType: cardioType == null ? this.cardioType : cardioType(),
  );

  /// Something to save: a title, a routine or a cardio type, or a rest day.
  bool get complete =>
      kind == PlannedKind.rest ||
      title.trim().isNotEmpty ||
      (kind == PlannedKind.strength && routineId != null) ||
      (kind == PlannedKind.cardio && cardioType != null);
}

/// The stored session document of [draft]. Fields the form does not edit
/// stay as [existing] had them, unless the kind changed.
Map<String, Object?> plannedDocument(
  PlannedDraft draft, {
  PlannedItem? existing,
  String? routineName,
}) {
  final keep = existing != null && existing.kind == draft.kind.name;
  final document = <String, Object?>{if (keep) ...existing.document};
  final title = draft.title.trim().isNotEmpty
      ? draft.title.trim()
      : (routineName ?? '');
  if (title.isEmpty) {
    document.remove('title');
  } else {
    document['title'] = title;
  }
  if (draft.minutes case final minutes? when minutes > 0) {
    document['minutes'] = minutes;
  } else {
    document.remove('minutes');
  }
  switch (draft.kind) {
    case PlannedKind.strength:
      document.remove('cardio');
      final strength = <String, Object?>{..._map(document['strength'])};
      if (draft.routineId case final routineId?) {
        strength
          ..['source'] = 'routine'
          ..['routineId'] = routineId;
      } else if (strength['source'] == 'routine') {
        strength
          ..remove('source')
          ..remove('routineId');
      }
      _putOrRemove(document, 'strength', strength);
    case PlannedKind.cardio:
      document.remove('strength');
      final cardio = <String, Object?>{..._map(document['cardio'])};
      // Blocks are of one kind and length: another drops them.
      if (keep &&
          (cardio['type'] != draft.cardioType ||
              existing.document['minutes'] != draft.minutes)) {
        cardio.remove('segments');
      }
      if (draft.cardioType case final type?) {
        cardio['type'] = type;
      } else {
        cardio.remove('type');
      }
      _putOrRemove(document, 'cardio', cardio);
    case PlannedKind.rest:
      document
        ..remove('strength')
        ..remove('cardio');
  }
  return document;
}

void _putOrRemove(
  Map<String, Object?> document,
  String key,
  Map<String, Object?> value,
) {
  if (value.isEmpty) {
    document.remove(key);
  } else {
    document[key] = value;
  }
}

Map<String, Object?> _map(Object? value) =>
    value is Map ? value.cast<String, Object?>() : const {};
