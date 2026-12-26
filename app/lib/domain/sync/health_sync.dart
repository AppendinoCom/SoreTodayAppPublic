import '../settings/app_prefs.dart';
import '../wellness/readiness_answer.dart';
import 'sync_collection.dart';
import 'sync_rows.dart';

/// Which rows are health data, and so go up only when the lifter turned
/// *Sync health data* on (docs/WELLNESS.md 1.7): the wellness days with
/// their scores, the morning check-ins and the day's Readiness answers,
/// which hold the score they answered.
bool isHealthRow(SyncCollection collection, String id) => switch (collection) {
  SyncCollection.wellnessDays || SyncCollection.wellnessCheckIns => true,
  SyncCollection.settings =>
    id.startsWith(ReadinessAnswers.settingsPrefix) ||
        id == WellnessPrefs.legacyKeyLowDayChoices,
  _ => false,
};

/// What of a workout's Readiness mark is health data: the morning's band
/// and score. The rest says how the workout was eased, which it needs.
const _healthInMark = {'band', 'score'};

/// The row as it goes up without health data: a workout keeps its
/// Readiness mark, without the band and score behind it.
Map<String, Object?> withoutHealthData(
  SyncCollection collection,
  Map<String, Object?> data,
) {
  final mark = data['readiness'];
  if (collection != SyncCollection.workouts || mark is! Map) return data;
  if (!_healthInMark.any(mark.containsKey)) return data;
  return {
    ...data,
    'readiness': {
      for (final MapEntry(:key, :value) in mark.entries)
        if (!_healthInMark.contains(key)) key: value,
    },
  };
}

/// The server's [rows] with what this device kept to itself put back from
/// [local], the rows as they are here: the same Readiness mark that came
/// without a band and score keeps the ones here.
List<SyncRow> withKeptHealthData(
  Iterable<SyncRow> rows,
  Map<RowKey, Map<String, Object?>> local,
) => [
  for (final row in rows)
    if (row.data case final data?)
      SyncRow(
        collection: row.collection,
        id: row.id,
        updatedAt: row.updatedAt,
        data: _withKeptMark(row.collection, data, local[row.key]),
        isWhole: row.isWhole,
      )
    else
      row,
];

Map<String, Object?> _withKeptMark(
  SyncCollection collection,
  Map<String, Object?> theirs,
  Map<String, Object?>? mine,
) {
  final here = mine?['readiness'], there = theirs['readiness'];
  if (collection != SyncCollection.workouts || here is! Map || there is! Map) {
    return theirs;
  }
  if (here['level'] != there['level'] || _healthInMark.any(there.containsKey)) {
    return theirs;
  }
  return {
    ...theirs,
    'readiness': {
      ...there,
      for (final key in _healthInMark)
        if (here.containsKey(key)) key: here[key],
    },
  };
}
