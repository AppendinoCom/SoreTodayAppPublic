import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/sync/account_rules.dart';
import 'package:soretoday/domain/sync/pull_plan.dart';
import 'package:soretoday/domain/sync/sync_collection.dart';
import 'package:soretoday/domain/sync/sync_rows.dart';

const early = '2026-12-06T09:00:00.000000Z';
const late = '2026-12-06T11:00:00.000000Z';

SyncRow row(
  SyncCollection c,
  String id, {
  String at = late,
  Map<String, Object?>? data = const {'name': 'Server'},
}) => SyncRow(collection: c, id: id, updatedAt: at, data: data);

RowKey key(SyncCollection c, String id) => (collection: c, id: id);

void main() {
  group('a pull page', () {
    test('writes rows the device lacks or has otherwise', () {
      final plan = planApply(
        [row(SyncCollection.gyms, 'new'), row(SyncCollection.gyms, 'other')],
        pending: {},
        local: {
          key(SyncCollection.gyms, 'other'): {'name': 'Mine'},
        },
      );
      expect([for (final r in plan.writes) r.id], ['new', 'other']);
    });

    test('leaves rows the device already has so', () {
      final plan = planApply(
        [
          row(SyncCollection.gyms, 'g', data: {'name': 'Same', 'extra': 1}),
          row(SyncCollection.gyms, 'gone', data: null),
        ],
        pending: {},
        local: {
          key(SyncCollection.gyms, 'g'): {'name': 'Same'},
        },
      );
      expect(plan.changesData, isFalse);
    });

    test('keeps a change made here later; a newer server row settles an '
        'older one', () {
      final plan = planApply(
        [row(SyncCollection.gyms, 'mine'), row(SyncCollection.gyms, 'theirs')],
        pending: {
          key(SyncCollection.gyms, 'mine'): late,
          key(SyncCollection.gyms, 'theirs'): early,
        },
        local: {},
      );
      expect([for (final r in plan.writes) r.id], ['theirs']);
      expect(plan.settled, {key(SyncCollection.gyms, 'theirs')});
    });

    test('takes a library exercise over the one the app has just brought '
        'in, not over a change of the lifter', () {
      const plain = {'source': 'library', 'video_url': null, 'note': null};
      final bench = key(SyncCollection.exercises, 'lib.bench');
      ApplyPlan apply(
        Map<String, Object?> mine, {
        Set<String> libraryChanges = const {},
      }) => planApply(
        [
          row(
            SyncCollection.exercises,
            'lib.bench',
            at: early,
            data: {...plain, 'note': 'Server'},
          ),
        ],
        pending: {bench: late},
        local: {bench: mine},
        libraryChanges: libraryChanges,
      );

      final brought = apply(plain);
      expect([for (final r in brought.writes) r.id], ['lib.bench']);
      expect(brought.settled, {bench});
      expect(apply({...plain, 'note': 'Mine'}).writes, isEmpty);
      // The lifter took the account's note off here: that goes up.
      expect(apply(plain, libraryChanges: {'lib.bench'}).writes, isEmpty);
    });

    test('deletes children first and writes parents first', () {
      final plan = planApply(
        [
          row(SyncCollection.loggedSets, 's', data: null),
          row(SyncCollection.workouts, 'w', data: null),
          row(SyncCollection.loggedSets, 's2'),
          row(SyncCollection.workouts, 'w2'),
        ],
        pending: {},
        local: {
          key(SyncCollection.loggedSets, 's'): {},
          key(SyncCollection.workouts, 'w'): {},
        },
      );
      expect([for (final r in plan.deletes) r.id], ['s', 'w']);
      expect([for (final r in plan.writes) r.id], ['w2', 's2']);
    });

    test('never takes the device’s own settings', () {
      final plan = planApply(
        [
          row(SyncCollection.settings, 'themeMode', data: {'value': 'dark'}),
        ],
        pending: {},
        local: {},
      );
      expect(plan.changesData, isFalse);
    });
  });

  group('rejected rows', () {
    final sentSet = row(
      SyncCollection.loggedSets,
      's',
      at: early,
      data: {'workout_exercise_id': 'we'},
    );

    test('take the server’s row unless changed here since', () {
      final current = row(SyncCollection.gyms, 'g');
      final plan = planRejections(
        [
          Rejection(
            collection: SyncCollection.gyms,
            id: 'g',
            reason: RejectReason.stale,
            current: current,
          ),
          Rejection(
            collection: SyncCollection.gyms,
            id: 'edited',
            reason: RejectReason.stale,
            current: row(SyncCollection.gyms, 'edited'),
          ),
        ],
        sent: {
          key(SyncCollection.gyms, 'g'): row(
            SyncCollection.gyms,
            'g',
            at: early,
          ),
          key(SyncCollection.gyms, 'edited'): row(
            SyncCollection.gyms,
            'edited',
            at: early,
          ),
        },
        pendingNow: {key(SyncCollection.gyms, 'edited'): late},
      );
      expect(plan.take, [current]);
    });

    test('without a parent on the server stay and send the parent', () {
      final plan = planRejections(
        [
          const Rejection(
            collection: SyncCollection.loggedSets,
            id: 's',
            reason: RejectReason.missingParent,
          ),
        ],
        sent: {sentSet.key: sentSet},
        pendingNow: {},
      );
      expect(plan.keep, {sentSet.key});
      expect(plan.parentsToSend, {key(SyncCollection.workoutExercises, 'we')});
    });

    test('refused because the coach manages the plan always come back', () {
      final current = row(SyncCollection.routines, 'r');
      const gone = SyncRow(
        collection: SyncCollection.routines,
        id: 'new',
        updatedAt: '2026-12-06T10:00:00.000000Z',
      );
      final plan = planRejections(
        [
          Rejection(
            collection: SyncCollection.routines,
            id: 'r',
            reason: RejectReason.ofWire('managed_read_only'),
            current: current,
          ),
          const Rejection(
            collection: SyncCollection.routines,
            id: 'new',
            reason: RejectReason.managedReadOnly,
            current: gone,
          ),
        ],
        sent: {
          key(SyncCollection.routines, 'r'): row(
            SyncCollection.routines,
            'r',
            at: early,
          ),
        },
        // Changed again while the push was on its way: still not kept.
        pendingNow: {key(SyncCollection.routines, 'r'): late},
      );
      expect(plan.take, unorderedEquals([current, gone]));
      expect(plan.keep, isEmpty);
      expect(plan.parentsToSend, isEmpty);
      expect(plan.revertedByCoach, {
        key(SyncCollection.routines, 'r'),
        key(SyncCollection.routines, 'new'),
      });
    });
  });

  group('signing in', () {
    test('the same account resumes', () {
      expect(
        signInStep(owner: 'a', account: 'a', hasData: true),
        SignInStep.resume,
      );
    });

    test('data nobody owned becomes the account’s', () {
      expect(
        signInStep(owner: null, account: 'a', hasData: true),
        SignInStep.adopt,
      );
    });

    test('another account asks first when there is data', () {
      expect(
        signInStep(owner: 'a', account: 'b', hasData: true),
        SignInStep.ask,
      );
      expect(
        signInStep(owner: 'a', account: 'b', hasData: false),
        SignInStep.replaceEmpty,
      );
    });
  });
}
