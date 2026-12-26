import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/coaching/client_calendar.dart';
import '../../domain/coaching/coach_overview.dart';
import '../../domain/week_plan/calendar_day.dart';
import '../account/account_providers.dart';
import '../account/plan_manager_providers.dart';
import '../sync/account_http.dart';
import '../../domain/sync/sync_status.dart';
import 'coach_clients_api.dart';

final coachClientsApiProvider = Provider<CoachClientsApi?>((ref) {
  final http = ref.watch(accountHttpProvider);
  return http == null ? null : HttpCoachClientsApi(http);
});

/// What a coach page shows: the latest answer of the server, or, without a
/// connection, what this run of the app loaded last ([offline] true,
/// [value] `null` when nothing was loaded yet). While a new answer is on its
/// way the page shows the last one ([refreshing] true) instead of a blank
/// wait, which without a reply lasts until the request times out.
class Loaded<T> {
  const Loaded(this.value, {this.offline = false, this.refreshing = false});

  final T? value;
  final bool offline;
  final bool refreshing;

  /// Nothing is offered to change: the server is out of reach, or the shown
  /// answer may be out of date.
  bool get readOnly => offline || refreshing;
}

/// [value] once it is there; until then what [last] holds, as [Loaded] with
/// `refreshing`, or `null` when nothing was loaded yet.
Loaded<T>? shownWhileLoading<T>(AsyncValue<Loaded<T>> value, T? last) =>
    value.value ??
    (value.isLoading && last != null ? Loaded(last, refreshing: true) : null);

/// The last answers, kept while the app runs, for a coach without a
/// connection (the coach's side is online only and is not stored).
class CoachCache {
  CoachOverview? overview;
  final details = <String, ClientDetail>{};
  final _other = <Object, Object?>{};

  /// The last answer kept under [key]; `null` when none was.
  T? get<T>(Object key) {
    final value = _other[key];
    return value is T ? value : null;
  }

  void put(Object key, Object? value) => _other[key] = value;
}

/// Loads [key] with [load] (`null` when signed out), keeping the answer in
/// the cache for a coach without a connection.
Future<Loaded<T>> loadCached<T>(
  CoachCache cache,
  Object key,
  Future<T> Function()? load,
) {
  final last = cache.get<T>(key);
  if (load == null) return Future.value(Loaded(last, offline: true));
  return loadKeeping(load, (value) => cache.put(key, value), last);
}

final coachCacheProvider = Provider<CoachCache>((ref) => CoachCache());

/// Loads with [load] and keeps the answer with [keep]; without a
/// connection gives [last] instead.
Future<Loaded<T>> loadKeeping<T>(
  Future<T> Function() load,
  void Function(T) keep,
  T? last,
) async {
  try {
    final value = await load();
    keep(value);
    return Loaded(value);
  } on SyncFailure catch (failure) {
    if (failure.problem != SyncProblem.offline) rethrow;
    return Loaded(last, offline: true);
  }
}

/// The coach's clients and what happened lately; loaded each time a page
/// asks for it.
final coachOverviewProvider = FutureProvider.autoDispose<Loaded<CoachOverview>>(
  (ref) {
    final api = ref.watch(coachClientsApiProvider);
    final cache = ref.read(coachCacheProvider);
    if (api == null) return Loaded(cache.overview, offline: true);
    return loadKeeping(api.overview, (value) {
      cache.overview = value;
      // The Settings row counts clients; this answer is the newest count.
      ref.read(coachClientsProvider.notifier).keep(value.clients.length);
    }, cache.overview);
  },
);

/// One client's last five weeks (this one last) and the coach's private
/// notes about them.
class ClientDetail {
  const ClientDetail({
    required this.weekStart,
    required this.calendar,
    required this.notes,
  });

  final CalendarDay weekStart;
  final ClientCalendar calendar;
  final List<PrivateNote> notes;
}

typedef ClientQuery = ({String clientId, CalendarDay weekStart});

final clientDetailProvider = FutureProvider.autoDispose
    .family<Loaded<ClientDetail>, ClientQuery>((ref, query) {
      final api = ref.watch(coachClientsApiProvider);
      final cache = ref.read(coachCacheProvider);
      final last = cache.details[query.clientId];
      if (api == null) return Loaded(last, offline: true);
      return loadKeeping(
        () async => ClientDetail(
          weekStart: query.weekStart,
          calendar: await api.calendar(
            query.clientId,
            query.weekStart.addDays(-28),
            query.weekStart.addDays(6),
          ),
          notes: await api.privateNotes(query.clientId),
        ),
        (value) => cache.details[query.clientId] = value,
        last,
      );
    });
