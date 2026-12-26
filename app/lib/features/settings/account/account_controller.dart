import 'dart:async';

import 'package:drift/drift.dart' show TableUpdateQuery;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/account/account_providers.dart';
import '../../../data/account/auth_gateway.dart';
import '../../../data/account/plan_manager_providers.dart';
import '../../../data/db/app_database.dart';
import '../../../data/providers.dart';
import '../../../data/sync/sync_api.dart';
import '../../../data/sync/sync_engine.dart';
import '../../../data/sync/table_specs.dart';
import '../../../domain/sync/account_rules.dart';
import '../../../domain/sync/sync_status.dart';

/// The account as the account section shows it.
class AccountState {
  const AccountState({
    this.hasAccounts = false,
    this.user,
    this.sync = SyncStatus.idle,
    this.mustChoose = false,
    this.coachReverts = 0,
    this.sendsHealth = false,
    this.asksHealth = false,
  });

  /// This build can sign in at all.
  final bool hasAccounts;
  final AccountUser? user;
  final SyncStatus sync;

  /// Another account's data is on the device; the lifter decides before
  /// anything syncs.
  final bool mustChoose;

  /// How many syncs brought plan changes back because the lifter's coach
  /// manages the plan; each one is told once.
  final int coachReverts;

  /// Health data goes to the account too (docs/WELLNESS.md 1.7).
  final bool sendsHealth;

  /// The lifter signed in and has not said yet whether health data may go
  /// to the account. Until then it does not.
  final bool asksHealth;

  AccountState copyWith({
    AccountUser? Function()? user,
    SyncStatus? sync,
    bool? mustChoose,
    int? coachReverts,
    bool? sendsHealth,
    bool? asksHealth,
  }) => AccountState(
    hasAccounts: hasAccounts,
    user: user == null ? this.user : user(),
    sync: sync ?? this.sync,
    mustChoose: mustChoose ?? this.mustChoose,
    coachReverts: coachReverts ?? this.coachReverts,
    sendsHealth: sendsHealth ?? this.sendsHealth,
    asksHealth: asksHealth ?? this.asksHealth,
  );
}

/// How deleting the account went.
enum AccountDeletion {
  done,

  /// Everything in it is gone; the sign-in with its e-mail address is not,
  /// because the server could not delete it.
  signInStays,

  /// The server could not be reached; nothing was deleted.
  failed,
}

/// The log line of a sync that failed unexpectedly: the kind of error
/// only. A database or JSON error can quote the row it failed on, and rows
/// hold health data (workouts, wellness days, the day's Readiness answer),
/// which never go into a log (ENGINEERING_STANDARDS §7).
String syncFailureLine(Object error) => 'Sync failed: ${error.runtimeType}';

/// How long the app waits after the last edit before it syncs.
final syncDebounceProvider = Provider((ref) => const Duration(seconds: 5));

/// How long the app trusts what it last heard about the lifter's coach; a
/// change the server refused because of the coach asks again at once.
const coachCheckInterval = Duration(minutes: 15);

final accountControllerProvider =
    NotifierProvider<AccountController, AccountState>(AccountController.new);

/// Signing in and out and keeping the device in step with the account.
/// Syncs when the app starts and comes back, when a workout is finished,
/// a few seconds after the last edit, and when the lifter asks; never in
/// the way of the lifter and never losing a change made offline.
class AccountController extends Notifier<AccountState> {
  bool _running = false;
  bool _again = false;
  bool _closing = false;
  Future<void>? _loop;
  Future<void>? _settling;
  String? _settledUser;
  Timer? _debounce;
  DateTime? _coachCheckedAt;

  /// The server said this account may not sync: only the lifter asking
  /// tries again, edits and coming back do not.
  bool _notAllowed = false;

  AuthGateway? get _gateway => ref.read(authGatewayProvider);
  DateTime get _now => ref.read(clockProvider)();

  @override
  AccountState build() {
    final gateway = ref.watch(authGatewayProvider);
    if (gateway == null) return const AccountState();
    final users = gateway.changes.listen(_onUser);
    ref.onDispose(users.cancel);
    final appleCodes = gateway.appleCodes.listen(_handOverAppleCode);
    ref.onDispose(appleCodes.cancel);
    _watchEdits();
    final lifecycle = AppLifecycleListener(onResume: syncNow);
    ref.onDispose(lifecycle.dispose);
    ref.onDispose(() => _debounce?.cancel());
    Future.microtask(() async {
      final at = await ref.read(accountStoreProvider).lastSyncedAt();
      if (at != null) state = state.copyWith(sync: state.sync.succeeded(at));
      await _onUser(gateway.current);
    });
    return AccountState(hasAccounts: true, user: gateway.current);
  }

  Future<void> _onUser(AccountUser? user) async {
    state = state.copyWith(user: () => user);
    if (user == null) {
      _settledUser = null;
      _coachCheckedAt = null;
      state = state.copyWith(
        mustChoose: false,
        sendsHealth: false,
        asksHealth: false,
      );
      await ref.read(planManagerProvider.notifier).forget();
      return;
    }
    if (_settledUser == user.id) return;
    _settledUser = user.id;
    _notAllowed = false;
    _coachCheckedAt = null;
    final settling = _settle(user);
    _settling = settling;
    if (await settling) await syncNow();
  }

  /// The lifter is signed in already, so a server that cannot take the code
  /// changes nothing for them: deleting the account then leaves the app in
  /// the list of their Apple Account.
  Future<void> _handOverAppleCode(String code) async {
    try {
      await ref.read(appleSignInApiProvider)?.handOver(code);
    } on Object catch (error) {
      debugPrint('Apple code not handed over: ${error.runtimeType}');
    }
  }

  /// Makes the data here [user]'s; `false` when the lifter has to say
  /// first what happens to another account's.
  Future<bool> _settle(AccountUser user) async {
    final account = ref.read(accountStoreProvider);
    final hasData = await account.hasData();
    switch (signInStep(
      owner: await account.owner(),
      account: user.id,
      hasData: hasData,
    )) {
      case SignInStep.resume:
        break;
      case SignInStep.adopt:
        await account.adopt(user.id, sendAll: hasData);
      case SignInStep.replaceEmpty:
        await account.replaceWith(user.id);
        ref.read(dataEpochProvider.notifier).bump();
      case SignInStep.ask:
        state = state.copyWith(mustChoose: true);
        return false;
    }
    await _readHealthAnswer();
    return true;
  }

  Future<void> _readHealthAnswer() async {
    final answer = await ref.read(accountStoreProvider).sendsHealth();
    state = state.copyWith(
      sendsHealth: answer ?? false,
      asksHealth: answer == null,
    );
  }

  /// Whether to ask now if health data may go to the account; `true` once
  /// after signing in, to whoever comes first.
  Future<bool> takeHealthQuestion() async {
    await _settling;
    if (state.user == null || !state.asksHealth) return false;
    state = state.copyWith(asksHealth: false);
    return true;
  }

  /// The lifter's word on whether health data goes to the account. What
  /// waited here goes up at once; what is there already stays there.
  Future<void> setSendsHealth({required bool sends}) async {
    await ref.read(accountStoreProvider).setSendsHealth(sends: sends);
    state = state.copyWith(sendsHealth: sends, asksHealth: false);
    if (sends) await syncNow();
  }

  /// The lifter chose what happens to another account's data here:
  /// [replace] deletes it from the device for the signed-in account's,
  /// otherwise the new account signs out and everything stays.
  Future<void> choose({required bool replace}) async {
    final user = state.user;
    state = state.copyWith(mustChoose: false);
    if (!replace || user == null) {
      _settledUser = null;
      await _gateway?.signOut();
      return;
    }
    await ref.read(accountStoreProvider).replaceWith(user.id);
    ref.read(dataEpochProvider.notifier).bump();
    await _readHealthAnswer();
    await syncNow();
  }

  /// Syncs now; a call while a sync runs makes it run once more after.
  /// [asked]: the lifter tapped *Sync now*, which tries again even where
  /// the server said the account may not sync.
  Future<void> syncNow({bool asked = false}) async {
    final engine = ref.read(syncEngineProvider);
    if (engine == null || state.user == null || state.mustChoose) return;
    if (_notAllowed && !asked) return;
    if (_closing) return;
    if (_running) {
      _again = true;
      return _loop;
    }
    _running = true;
    final loop = _runLoop(engine);
    _loop = loop;
    await loop;
  }

  Future<void> _runLoop(SyncEngine engine) async {
    try {
      do {
        _again = false;
        state = state.copyWith(sync: state.sync.started());
        try {
          final run = await engine.run();
          if (run.changed) ref.read(dataEpochProvider.notifier).bump();
          // First the coach, so the notice of a change not kept can name them.
          await _checkCoach(force: run.revertedByCoach > 0);
          _notAllowed = false;
          state = state.copyWith(
            sync: state.sync.succeeded(_now),
            coachReverts: run.revertedByCoach > 0
                ? state.coachReverts + 1
                : null,
          );
        } on SyncFailure catch (failure) {
          _notAllowed = failure.problem == SyncProblem.notAllowed;
          state = state.copyWith(sync: state.sync.failed(failure.problem));
        } on Object catch (error) {
          debugPrint(syncFailureLine(error));
          state = state.copyWith(sync: state.sync.failed(SyncProblem.server));
        }
      } while (_again && !_closing);
    } finally {
      _running = false;
    }
  }

  /// Asks the server whether a coach manages the lifter's plan, at most
  /// every [coachCheckInterval] unless [force].
  Future<void> _checkCoach({required bool force}) async {
    final last = _coachCheckedAt;
    if (!force && last != null && _now.difference(last) < coachCheckInterval) {
      return;
    }
    _coachCheckedAt = _now;
    try {
      await ref.read(planManagerProvider.notifier).refresh();
    } on Object catch (error) {
      // The coach is asked again next time; the sync itself went through.
      debugPrint('Coach check failed: ${error.runtimeType}');
    }
  }

  /// Signs out; the data stays on the device and stays the account's.
  Future<void> signOut() async {
    _settledUser = null;
    _coachCheckedAt = null;
    await _gateway?.signOut();
    state = state.copyWith(
      user: () => null,
      sync: SyncStatus.idle,
      sendsHealth: false,
      asksHealth: false,
    );
    await ref.read(planManagerProvider.notifier).forget();
  }

  /// Deletes the account on the server, then signs out. The data on the
  /// device stays and belongs to no account any more.
  Future<AccountDeletion> deleteAccount() async {
    final api = ref.read(syncApiProvider);
    if (api == null) return AccountDeletion.failed;
    // Nothing may go up once the server has deleted the account: a push
    // after it would bring the data back.
    _closing = true;
    try {
      await _loop;
      final all = await api.deleteAccount();
      await ref.read(accountStoreProvider).forget();
      await signOut();
      return all ? AccountDeletion.done : AccountDeletion.signInStays;
    } on SyncFailure {
      return AccountDeletion.failed;
    } finally {
      _closing = false;
    }
  }

  /// Syncs a little after the last edit, and at once when a workout is
  /// finished.
  void _watchEdits() {
    final db = ref.read(databaseProvider);
    final tables = {
      for (final spec in syncTableSpecs)
        db.allTables.firstWhere((t) => t.actualTableName == spec.table),
    };
    final edits = db
        .tableUpdates(TableUpdateQuery.onAllTables(tables))
        .listen((_) => _scheduleSync());
    ref.onDispose(edits.cancel);
    int? finished;
    final done = _finishedWorkouts(db).listen((count) {
      final before = finished;
      finished = count;
      if (before != null && count > before) syncNow();
    });
    ref.onDispose(done.cancel);
  }

  void _scheduleSync() {
    if (state.user == null) return;
    _debounce?.cancel();
    _debounce = Timer(ref.read(syncDebounceProvider), () async {
      final waits = await ref
          .read(syncStoreProvider)
          .hasChanges(health: state.sendsHealth);
      if (waits) await syncNow();
    });
  }
}

Stream<int> _finishedWorkouts(AppDatabase db) => db
    .customSelect(
      'SELECT COUNT(*) AS n FROM workouts WHERE completed_at IS NOT NULL',
      readsFrom: {db.workouts},
    )
    .watchSingle()
    .map((row) => row.read<int>('n'));
