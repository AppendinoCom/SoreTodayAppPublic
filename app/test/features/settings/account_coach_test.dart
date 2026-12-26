import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/account/account_providers.dart';
import 'package:soretoday/data/account/coach_api.dart';
import 'package:soretoday/data/account/plan_manager_providers.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/providers.dart';
import 'package:soretoday/data/routine_repository.dart';
import 'package:soretoday/data/settings_repository.dart';
import 'package:soretoday/data/sync/account_store.dart';
import 'package:soretoday/data/sync/sync_api.dart';
import 'package:soretoday/domain/coaching/plan_manager.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/sync/erased_part.dart';
import 'package:soretoday/domain/sync/sync_collection.dart';
import 'package:soretoday/domain/sync/sync_rows.dart';
import 'package:soretoday/domain/sync/sync_status.dart';
import 'package:soretoday/features/settings/account/account_controller.dart';

import '../../support/fake_auth.dart';
import '../../support/test_database.dart';

/// A server whose coach manages the plan: every routine pushed comes back
/// refused, with nothing in its place.
class _ManagedApi implements SyncApi {
  @override
  Future<PushAnswer> push(List<SyncRow> rows) async => PushAnswer(
    rejected: [
      for (final row in rows)
        if (row.collection == SyncCollection.routines)
          Rejection(
            collection: row.collection,
            id: row.id,
            reason: RejectReason.managedReadOnly,
            current: SyncRow(
              collection: row.collection,
              id: row.id,
              updatedAt: row.updatedAt,
            ),
          ),
    ],
  );

  @override
  Future<PullPage> pull(int cursor, {int limit = 1000}) async =>
      PullPage(rows: const [], cursor: cursor, hasMore: false);

  @override
  Future<void> erase(Set<ErasedPart> parts) async {}

  @override
  Future<bool> deleteAccount() async => true;
}

class _FakeCoachApi implements CoachApi {
  PlanManager? manager;
  Object? failure;
  int calls = 0;

  @override
  Future<PlanManager?> planManager() async {
    calls++;
    if (failure case final error?) throw error;
    return manager;
  }

  @override
  Future<CoachProfile> profile() async =>
      CoachProfile(coach: await planManager(), clients: 0, coachMode: false);

  @override
  Future<void> endLink(String relationshipId) async {}

  @override
  Future<InvitePreview> previewInvite(String token) async =>
      const InvitePreview(coach: 'Dana', alreadyConnected: false);

  @override
  Future<void> acceptInvite(String token) async {}
}

const _coach = PlanManager(memberId: 'K7M2Q9XA', displayName: 'Dana');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AppDatabase db;
  late _FakeCoachApi coachApi;
  late FakeAuthGateway auth;

  setUp(() async {
    db = testDatabase();
    coachApi = _FakeCoachApi()..manager = _coach;
    auth = FakeAuthGateway(signedIn: FakeAuthGateway().nextUser);
    await AccountStore(db).adopt('lifter', sendAll: false);
  });
  tearDown(() => db.close());

  ProviderContainer container() {
    final container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        authGatewayProvider.overrideWithValue(auth),
        syncApiProvider.overrideWithValue(_ManagedApi()),
        coachApiProvider.overrideWithValue(coachApi),
        syncDebounceProvider.overrideWithValue(const Duration(hours: 1)),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  Future<void> until(bool Function() done) async {
    for (var i = 0; i < 200 && !done(); i++) {
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }
    expect(done(), isTrue);
  }

  test('a sync learns who the coach is and keeps it on the device', () async {
    final app = container();
    app.read(accountControllerProvider);
    await until(() => app.read(planManagerProvider).value == _coach);
    expect(
      (await SettingsRepository(db).all())[planManagerKey],
      _coach.toJson(),
    );
  });

  test('a plan change the coach keeps is counted once per sync', () async {
    final app = container();
    final controller = app.read(accountControllerProvider.notifier);
    await until(() => app.read(planManagerProvider).value == _coach);
    await RoutineRepository(db).save(
      const Routine(id: 'r', name: 'Arms'),
      at: DateTime.utc(2026),
    );
    await controller.syncNow();

    expect(app.read(accountControllerProvider).coachReverts, 1);
    expect(await RoutineRepository(db).find('r'), isNull);
    // Asked again at once, not after the usual wait.
    expect(coachApi.calls, 2);
  });

  test(
    'an unreachable server keeps the coach it knew; sign-out forgets',
    () async {
      final app = container();
      app.read(accountControllerProvider);
      await until(() => app.read(planManagerProvider).value == _coach);
      coachApi.failure = const SyncFailure(SyncProblem.offline);
      await app.read(planManagerProvider.notifier).refresh();
      expect(app.read(planManagerProvider).value, _coach);

      await app.read(accountControllerProvider.notifier).signOut();
      expect(app.read(planManagerProvider).value, isNull);
      expect((await SettingsRepository(db).all())[planManagerKey], isNull);
    },
  );

  test('reads the coach from the server profile', () {
    expect(
      PlanManager.fromProfileWire({
        'coach': {
          'member_id': 'K7M2Q9XA',
          'display_name': ' ',
          'since': '2026-12-18T09:00:00Z',
        },
      }),
      PlanManager(memberId: 'K7M2Q9XA', since: DateTime.utc(2026, 12, 18, 9)),
    );
    expect(PlanManager.fromProfileWire({'coach': null}), isNull);
    expect(_coach.name, 'Dana');
    expect(const PlanManager(memberId: 'K7M2Q9XA').name, 'K7M2Q9XA');
  });
}
