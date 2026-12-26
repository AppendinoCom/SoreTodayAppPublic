import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/coaching/client_calendar.dart';
import '../../domain/coaching/client_plan.dart';
import '../../domain/coaching/client_workout_detail.dart';
import '../../domain/coaching/coach_people.dart';
import '../../domain/week_plan/calendar_day.dart';
import '../account/account_providers.dart';
import 'client_plan_api.dart';
import 'coach_clients_providers.dart';
import 'coach_people_api.dart';

final coachPeopleApiProvider = Provider<CoachPeopleApi?>((ref) {
  final http = ref.watch(accountHttpProvider);
  return http == null ? null : HttpCoachPeopleApi(http);
});

final clientPlanApiProvider = Provider<ClientPlanApi?>((ref) {
  final http = ref.watch(accountHttpProvider);
  return http == null ? null : HttpClientPlanApi(http);
});

/// The coach's notifications with the requests waiting on either side.
class CoachInbox {
  const CoachInbox({
    required this.notifications,
    required this.incoming,
    required this.sent,
  });

  final CoachNotifications notifications;

  /// Requests a coach sent to this lifter, to accept or decline.
  final List<CoachRelationship> incoming;

  /// Requests this coach sent that wait on the lifter.
  final List<CoachRelationship> sent;
}

final coachInboxProvider = FutureProvider.autoDispose<Loaded<CoachInbox>>((
  ref,
) {
  final api = ref.watch(coachPeopleApiProvider);
  return loadCached(
    ref.read(coachCacheProvider),
    'inbox',
    api == null
        ? null
        : () async {
            final answers = await Future.wait([
              api.userId(),
              api.notifications(),
              api.relationships(),
            ]);
            final pending = pendingRequests(
              answers[2] as List<CoachRelationship>,
              answers[0] as String,
            );
            return CoachInbox(
              notifications: answers[1] as CoachNotifications,
              incoming: pending.incoming,
              sent: pending.sent,
            );
          },
  );
});

/// How many notifications wait unread, for the Clients row; `null` when
/// the server cannot say.
final coachUnreadProvider = FutureProvider.autoDispose<int?>((ref) async {
  final inbox = await ref.watch(coachInboxProvider.future);
  return inbox.offline ? null : inbox.value?.notifications.unread;
});

final coachInvitesProvider =
    FutureProvider.autoDispose<Loaded<List<CoachInvite>>>((ref) {
      final api = ref.watch(coachPeopleApiProvider);
      return loadCached(ref.read(coachCacheProvider), 'invites', api?.invites);
    });

final clientPlanProvider = FutureProvider.autoDispose
    .family<Loaded<ClientPlan>, String>((ref, clientId) {
      final api = ref.watch(clientPlanApiProvider);
      return loadCached(ref.read(coachCacheProvider), (
        'plan',
        clientId,
      ), api == null ? null : () => api.plan(clientId));
    });

typedef ClientItem = ({String clientId, String id});

final clientProgramProvider = FutureProvider.autoDispose
    .family<Loaded<ClientProgram>, ClientItem>((ref, item) {
      final api = ref.watch(clientPlanApiProvider);
      return loadCached(ref.read(coachCacheProvider), (
        'program',
        item,
      ), api == null ? null : () => api.program(item.clientId, item.id));
    });

final clientWorkoutProvider = FutureProvider.autoDispose
    .family<Loaded<ClientWorkoutDetail>, ClientItem>((ref, item) {
      final api = ref.watch(clientPlanApiProvider);
      return loadCached(ref.read(coachCacheProvider), (
        'workout',
        item,
      ), api == null ? null : () => api.workout(item.clientId, item.id));
    });

typedef ClientMonth = ({String clientId, CalendarDay month});

/// The weeks that show one month of a client's calendar.
final clientMonthProvider = FutureProvider.autoDispose
    .family<Loaded<ClientCalendar>, ClientMonth>((ref, query) {
      final api = ref.watch(coachClientsApiProvider);
      final weeks = monthWeeks(query.month);
      return loadCached(
        ref.read(coachCacheProvider),
        ('month', query),
        api == null
            ? null
            : () => api.calendar(
                query.clientId,
                weeks.first.first,
                weeks.last.last,
              ),
      );
    });

/// Loads again whatever shows a client after the coach changed it.
void refreshClient(WidgetRef ref, String clientId) {
  ref
    ..invalidate(coachOverviewProvider)
    ..invalidate(clientDetailProvider)
    ..invalidate(clientMonthProvider)
    ..invalidate(clientPlanProvider(clientId))
    ..invalidate(clientProgramProvider);
}
