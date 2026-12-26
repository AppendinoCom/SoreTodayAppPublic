import '../../domain/calendar/lifter_calendar.dart';
import '../../domain/coaching/client_plan.dart';
import '../../domain/coaching/client_workout_detail.dart';
import '../../domain/week_plan/calendar_day.dart';
import '../sync/account_http.dart';

/// What a coach gives: one program, some routines or a folder of the
/// coach's own library.
sealed class GivenPlan {
  const GivenPlan();

  Map<String, Object?> toWire();
}

class GivenProgram extends GivenPlan {
  const GivenProgram(this.id);
  final String id;

  @override
  Map<String, Object?> toWire() => {'program': id};
}

class GivenRoutines extends GivenPlan {
  const GivenRoutines(this.ids);
  final List<String> ids;

  @override
  Map<String, Object?> toWire() => {'routines': ids};
}

class GivenFolder extends GivenPlan {
  const GivenFolder(this.id);
  final String id;

  @override
  Map<String, Object?> toWire() => {'folder': id};
}

/// What one client got from a gift: how many programs, routines and
/// folders landed (new or updated).
typedef GivenResult = ({
  String clientId,
  int programs,
  int routines,
  int folders,
});

/// A client's plan as their coach manages it, in the client's account
/// (`X-SoreToday-Client`): programs and their runs, routines, folders and
/// the weekly plan; their workouts read only; and giving the coach's own
/// plan to clients. Online only; throws [SyncFailure] like [AccountHttp].
abstract interface class ClientPlanApi {
  Future<ClientPlan> plan(String clientId);

  Future<ClientProgram> program(String clientId, String programId);

  Future<void> deleteProgram(String clientId, String programId);

  Future<void> deleteRoutine(String clientId, String routineId);

  Future<void> deleteFolder(String clientId, String folderId);

  /// Starts [programId] on [startDay]; from its first week with [restart].
  Future<void> startRun(
    String clientId,
    String programId, {
    required CalendarDay startDay,
    bool restart = false,
  });

  Future<void> pauseRun(
    String clientId,
    String programId, {
    required bool paused,
  });

  Future<void> stopRun(String clientId, String programId);

  /// Writes the planned session [id], new or changed.
  Future<void> putPlanned(
    String clientId, {
    required String id,
    required CalendarDay day,
    required String kind,
    required Map<String, Object?> document,
    int? sortOrder,
  });

  Future<void> deletePlanned(String clientId, String id);

  Future<ClientWorkoutDetail> workout(String clientId, String workoutId);

  Future<List<GivenResult>> give(GivenPlan plan, List<String> clientIds);
}

class HttpClientPlanApi implements ClientPlanApi {
  HttpClientPlanApi(this._http);

  final AccountHttp _http;

  Future<Map<String, Object?>> _as(
    String clientId,
    String method,
    String path, {
    Object? body,
  }) => _http.call(
    method,
    path,
    body: body,
    headers: {'X-SoreToday-Client': clientId},
  );

  static List<Map<String, Object?>> _list(
    Map<String, Object?> json,
    String key,
  ) => [
    for (final item in json[key] as List? ?? const []) (item as Map).cast(),
  ];

  @override
  Future<ClientPlan> plan(String clientId) async {
    final answers = await Future.wait([
      _as(clientId, 'GET', 'v1/programs'),
      _as(clientId, 'GET', 'v1/program-runs'),
      _as(clientId, 'GET', 'v1/routines'),
      _as(clientId, 'GET', 'v1/routine-folders'),
      _as(clientId, 'GET', 'v1/settings'),
    ]);
    final runs = {
      for (final run in _list(answers[1], 'runs'))
        run['program_id']! as String: ProgramRunState.fromWire(run),
    };
    return ClientPlan(
      programs: [
        for (final program in _list(answers[0], 'programs'))
          ClientProgram(
            id: program['id']! as String,
            name: program['name'] as String? ?? '',
            days: const [],
            weeks: 0,
            run: runs[program['id']],
          ),
      ],
      routines: [
        for (final routine in _list(answers[2], 'routines'))
          ClientRoutine.fromWire(routine),
      ],
      folders: [
        for (final folder in _list(answers[3], 'folders'))
          ClientFolder.fromWire(folder),
      ],
      firstWeekday: _firstWeekdayOf(_list(answers[4], 'settings')),
    );
  }

  static int? _firstWeekdayOf(List<Map<String, Object?>> settings) {
    for (final row in settings) {
      final value = row['value'];
      if (row['key'] == firstWeekdaySetting &&
          value is int &&
          value >= 1 &&
          value <= 7) {
        return value;
      }
    }
    return null;
  }

  @override
  Future<ClientProgram> program(String clientId, String programId) async =>
      ClientProgram.fromWire(
        await _as(
          clientId,
          'GET',
          'v1/programs/${Uri.encodeComponent(programId)}',
        ),
      );

  @override
  Future<void> deleteProgram(String clientId, String programId) =>
      _as(clientId, 'DELETE', 'v1/programs/${Uri.encodeComponent(programId)}');

  @override
  Future<void> deleteRoutine(String clientId, String routineId) =>
      _as(clientId, 'DELETE', 'v1/routines/${Uri.encodeComponent(routineId)}');

  @override
  Future<void> deleteFolder(String clientId, String folderId) => _as(
    clientId,
    'DELETE',
    'v1/routine-folders/${Uri.encodeComponent(folderId)}',
  );

  @override
  Future<void> startRun(
    String clientId,
    String programId, {
    required CalendarDay startDay,
    bool restart = false,
  }) => _as(
    clientId,
    'POST',
    'v1/program-runs',
    body: {
      'program_id': programId,
      'start_day': startDay.toIso(),
      'restart': restart,
    },
  );

  @override
  Future<void> pauseRun(
    String clientId,
    String programId, {
    required bool paused,
  }) => _as(
    clientId,
    'PATCH',
    'v1/program-runs/${Uri.encodeComponent(programId)}',
    body: {'paused': paused},
  );

  @override
  Future<void> stopRun(String clientId, String programId) => _as(
    clientId,
    'DELETE',
    'v1/program-runs/${Uri.encodeComponent(programId)}',
  );

  @override
  Future<void> putPlanned(
    String clientId, {
    required String id,
    required CalendarDay day,
    required String kind,
    required Map<String, Object?> document,
    int? sortOrder,
  }) => _as(
    clientId,
    'PUT',
    'v1/planned-sessions/${Uri.encodeComponent(id)}',
    body: {
      'day': day.toIso(),
      'kind': kind,
      'document': document,
      'sort_order': ?sortOrder,
    },
  );

  @override
  Future<void> deletePlanned(String clientId, String id) =>
      _as(clientId, 'DELETE', 'v1/planned-sessions/${Uri.encodeComponent(id)}');

  @override
  Future<ClientWorkoutDetail> workout(String clientId, String workoutId) async {
    final answers = await Future.wait([
      _as(clientId, 'GET', 'v1/workouts/${Uri.encodeComponent(workoutId)}'),
      _as(clientId, 'GET', 'v1/stats/records'),
    ]);
    return ClientWorkoutDetail.fromWire(answers[0], records: answers[1]);
  }

  @override
  Future<List<GivenResult>> give(GivenPlan plan, List<String> clientIds) async {
    final json = await _http.call(
      'POST',
      'v1/coach/assign',
      body: {...plan.toWire(), 'client_ids': clientIds},
    );
    return [
      for (final result in _list(json, 'results'))
        (
          clientId: result['client_user_id']! as String,
          programs: (result['programs'] as num?)?.toInt() ?? 0,
          routines: (result['routines'] as num?)?.toInt() ?? 0,
          folders: (result['folders'] as num?)?.toInt() ?? 0,
        ),
    ];
  }
}
