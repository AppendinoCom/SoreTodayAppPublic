import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/settings_repository.dart';
import 'package:soretoday/data/wellness/readiness_answer_move.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';
import 'package:soretoday/domain/wellness/readiness.dart';
import 'package:soretoday/domain/wellness/readiness_answer.dart';
import 'package:soretoday/domain/wellness/readiness_confidence.dart';
import 'package:soretoday/domain/wellness/readiness_plan.dart';

import '../../support/test_database.dart';

/// The day's answer, one settings row a day (READINESS_PLAN.md §11.8).
void main() {
  final day = CalendarDay(2026, 12, 15);
  final answer = ReadinessAnswer(
    level: ReadinessLevel.lighter,
    choice: ReadinessChoice.lighter,
    band: ReadinessBand.low,
    score: 28,
    confidence: ReadinessConfidence.full,
    at: DateTime.utc(2026, 12, 15, 7, 42),
  );

  group('a row per day', () {
    test('stored under readinessPlan.<day> with the fields of §11.8', () {
      expect(ReadinessAnswers.settingsKeyOf(day), 'readinessPlan.2026-12-15');
      expect(answer.toJson(), {
        'level': 'lighter',
        'choice': 'lighter',
        'band': 'low',
        'score': 28,
        'confidence': 'full',
        'auto': false,
        'at': '2026-12-15T07:42:00.000Z',
      });
    });

    test('read back by day; other settings and bad rows are ignored', () {
      final answers = ReadinessAnswers.fromSettings({
        'readinessPlan.2026-12-15': answer.toJson(),
        'readinessPlan.2026-12-16': {'level': 'nonsense', 'choice': 'rest'},
        'readinessPlan.yesterday': answer.toJson(),
        'exercisePreference.squat': 'never',
      });
      final read = answers.on(day)!;
      expect(read.choice, ReadinessChoice.lighter);
      expect(read.band, ReadinessBand.low);
      expect(read.score, 28);
      expect(read.confidence, ReadinessConfidence.full);
      expect(read.at, DateTime.utc(2026, 12, 15, 7, 42));
      expect(answers.on(day.addDays(1)), isNull);
      expect(answers.settingsKeys, ['readinessPlan.2026-12-15']);
    });

    test('two days are two rows: answering one leaves the other', () {
      final prefs = AppPrefs.fromMap({
        'readinessPlan.2026-12-14': const ReadinessAnswer(
          level: ReadinessLevel.hold,
          choice: ReadinessChoice.hold,
        ).toJson(),
      });
      final next = prefs.withChanges({
        ReadinessAnswers.settingsKeyOf(day): answer.toJson(),
      });
      final answers = next.wellness.planAnswers;
      expect(answers.on(day.addDays(-1))!.choice, ReadinessChoice.hold);
      expect(answers.on(day)!.choice, ReadinessChoice.lighter);
      // A null value forgets one day only.
      final forgotten = next.withChanges({
        ReadinessAnswers.settingsKeyOf(day): null,
      });
      expect(forgotten.wellness.planAnswers.on(day), isNull);
      expect(forgotten.wellness.planAnswers.on(day.addDays(-1)), isNotNull);
    });

    test('marked applied once Go lighter reached the workout', () {
      final applied = ReadinessAnswer.fromJson(
        answer.markedApplied('w1').toJson(),
      );
      expect(applied!.applied, isTrue);
      expect(applied.choice, ReadinessChoice.lighter);
      expect(ReadinessAnswer.fromJson(answer.toJson())!.applied, isFalse);
    });
  });

  test('rows older than 31 days are the ones to delete', () {
    final answers = ReadinessAnswers.fromSettings({
      for (var back = 0; back < 40; back++)
        ReadinessAnswers.settingsKeyOf(day.addDays(-back)): answer.toJson(),
    });
    final stale = answers.staleKeys(day).toSet();
    expect(stale, hasLength(40 - ReadinessAnswers.daysKept));
    expect(stale, contains('readinessPlan.2026-11-14'));
    expect(stale, isNot(contains('readinessPlan.2026-11-15')));
    expect(stale, isNot(contains('readinessPlan.2026-12-15')));
  });

  group('the one-time move of readinessChoices', () {
    test('picks become rows at level lighter; applied is kept', () {
      final moved = answersFromLowDayChoices([
        '2026-12-14:rest',
        '2026-12-15:lighter',
        '2026-12-15:applied',
        'nonsense',
        '2026-12-16:unknown',
      ]);
      expect(moved.keys, [day.addDays(-1), day]);
      expect(moved[day]!.choice, ReadinessChoice.lighter);
      expect(moved[day]!.applied, isTrue);
      expect(moved[day]!.level, ReadinessLevel.lighter);
      expect(moved[day]!.band, isNull);
      expect(moved[day.addDays(-1)]!.choice, ReadinessChoice.rest);
      expect(moved[day.addDays(-1)]!.applied, isFalse);
    });

    test('read from the old list until the move has written the rows', () {
      final prefs = AppPrefs.fromMap({
        'readinessChoices': ['2026-12-15:asPlanned'],
      });
      expect(
        prefs.wellness.planAnswers.on(day)!.choice,
        ReadinessChoice.asPlanned,
      );
      // The old key is not written back.
      expect(prefs.toMap().containsKey('readinessChoices'), isFalse);
      expect(prefs.toMap()['readinessPlan.2026-12-15'], isNotNull);
    });

    test('writes a row a day once and deletes the list', () async {
      final db = testDatabase();
      addTearDown(db.close);
      final settings = SettingsRepository(db);
      await settings.put('readinessChoices', [
        '2026-12-14:move',
        '2026-12-15:lighter',
      ]);
      // A day answered on the new version already keeps its row.
      await settings.put(
        'readinessPlan.2026-12-15',
        const ReadinessAnswer(
          level: ReadinessLevel.lighter,
          choice: ReadinessChoice.asPlanned,
        ).toJson(),
      );
      expect(
        await moveReadinessChoices(settings, await settings.all()),
        isTrue,
      );
      final stored = await settings.all();
      expect(stored.containsKey('readinessChoices'), isFalse);
      final answers = AppPrefs.fromMap(stored).wellness.planAnswers;
      expect(answers.on(day.addDays(-1))!.choice, ReadinessChoice.move);
      expect(answers.on(day)!.choice, ReadinessChoice.asPlanned);
      // Nothing left to move.
      expect(await moveReadinessChoices(settings, stored), isFalse);
    });

    test('the rows sync like other settings: written and deleted', () async {
      final db = testDatabase();
      addTearDown(db.close);
      final settings = SettingsRepository(db);
      final key = ReadinessAnswers.settingsKeyOf(day);
      await settings.put(key, answer.toJson());
      Future<List<String>> logged() async => [
        for (final row
            in await db
                .customSelect(
                  "SELECT row_id FROM sync_outbox WHERE collection = 'settings'",
                )
                .get())
          row.read<String>('row_id'),
      ];
      expect(await logged(), contains(key));
      await db.customStatement('DELETE FROM sync_outbox');
      await settings.put(key, null);
      expect(await logged(), [key]);
    });
  });
}
