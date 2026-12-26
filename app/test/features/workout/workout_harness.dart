import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:soretoday/app/routes.dart';
import 'package:soretoday/app/theme.dart';
import 'package:soretoday/data/exercise_repository.dart';
import 'package:soretoday/data/notification_permission.dart';
import 'package:soretoday/data/program_repository.dart';
import 'package:soretoday/data/providers.dart';
import 'package:soretoday/data/settings_repository.dart';
import 'package:soretoday/data/workout_repository.dart';
import 'package:soretoday/domain/free_workout/free_plan.dart';
import 'package:soretoday/domain/model/program.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/rest/beep_audio.dart';
import 'package:soretoday/domain/rest/rest_timer.dart';
import 'package:soretoday/features/common/exercise_video.dart';
import 'package:soretoday/features/settings/plates_page.dart';
import 'package:soretoday/features/workout/exercise_card.dart';
import 'package:soretoday/features/workout/rest/rest_signals.dart';
import 'package:soretoday/features/workout/set_row.dart';
import 'package:soretoday/features/workout/workout_screen.dart';
import 'package:soretoday/l10n/app_localizations_delegates.dart';
import 'package:soretoday/l10n/generated/app_localizations.dart';

import '../../support/fake_notification_permission.dart';
import '../../support/test_database.dart';
import '../../support/under_bars.dart';

const _plain = <String, Object?>{};

/// A day with one of everything the workout screen handles: warm-ups and
/// working sets, set extensions under a named technique, a superset and an
/// exercise logged by time.
final testProgram = Program.fromJson({
  'id': 'p',
  'name': 'Test program',
  'techniques': [
    {'id': 'drop', 'name': 'Drop set', 'description': 'Strip the weight.'},
  ],
  'exercises': [
    {
      'id': 'press',
      'name': 'Bench press',
      'muscles': ['Chest'],
      'video': 'https://youtu.be/dQw4w9WgXcQ',
      'note': 'Elbows tucked.',
      'subs': ['dip', 'fly'],
    },
    {'id': 'dip', 'name': 'Dip', 'note': 'Lean forward.'},
    {'id': 'fly', 'name': 'Cable fly'},
    {'id': 'curl', 'name': 'Curl'},
    {'id': 'pushdown', 'name': 'Pushdown'},
    {'id': 'plank', 'name': 'Plank'},
  ],
  'days': [
    {
      'id': 'd1',
      'name': 'Upper',
      'slots': [
        {
          'id': 's.press',
          'exercise': 'press',
          'restNote': '2-3 min',
          'warmups': [
            {'rest': 30},
          ],
          'sets': [
            {'reps': '6-8', 'rir': 1, 'rest': 150},
            {'reps': '8-10', 'rir': 0, 'rest': 120},
          ],
        },
        {
          'id': 's.fly',
          'exercise': 'fly',
          'technique': 'drop',
          'sets': [
            {'reps': '10-12', 'rest': 90},
          ],
          'extensions': [
            {'type': 'drop', 'weightChange': '-25%'},
            {'type': 'myoRep', 'rest': 5, 'allowExtraSets': true},
            {'type': 'hold', 'holdSeconds': 30, 'holdPosition': 'stretched'},
          ],
        },
        {
          'id': 's.curl',
          'exercise': 'curl',
          'superset': 'A',
          'sets': [_plain, _plain],
        },
        {
          'id': 's.pushdown',
          'exercise': 'pushdown',
          'superset': 'A',
          'supersetRest': 60,
          'sets': [_plain, _plain],
        },
        {
          'id': 's.plank',
          'exercise': 'plank',
          'input': 'time',
          'sets': [_plain],
        },
      ],
    },
  ],
  'weeks': [_plain, _plain],
});

/// Records what the rest timer would have the phone do.
class FakeRestSignals implements RestSignals {
  final beeps = <RestBeep>[];

  /// How each beep in [beeps] asked to share the speaker.
  final beepAudio = <BeepAudio>[];
  int vibrations = 0;
  int cancels = 0;
  DateTime? doneAt;
  String? doneBody;

  /// Whether the notice scheduled last plays the end tone.
  bool? doneSound;

  /// iOS: the notice sounds the end while the app is not in front.
  @override
  bool systemSoundsEnd = true;

  /// iOS: the notice keeps quiet while the app is in front.
  @override
  bool silentInFront = true;

  /// Whether the end notice is showing (Android: it came first).
  bool shown = false;

  @override
  Future<bool> doneShown() async => shown;

  @override
  Future<void> beep(RestBeep beep, BeepAudio audio) async {
    beeps.add(beep);
    beepAudio.add(audio);
  }

  @override
  Future<void> vibrate() async => vibrations++;

  @override
  Future<void> scheduleDone({
    required DateTime at,
    required String title,
    required String body,
    required bool withSound,
  }) async {
    doneAt = at;
    doneBody = body;
    doneSound = withSound;
  }

  @override
  Future<void> cancelDone() async {
    cancels++;
    doneAt = null;
  }

  /// Off unless a test turns it on: the rests then keep the app awake.
  @override
  bool canKeepAwake = false;

  /// Whether a hold succeeds.
  bool holdsAwake = true;

  /// The end of the hold asked for last, `null` once let go.
  DateTime? awakeUntil;
  String? awakeBody;
  int sleeps = 0;

  @override
  Future<bool> keepAwake({
    required DateTime until,
    required String title,
    required String body,
  }) async {
    if (!holdsAwake) return false;
    awakeUntil = until;
    awakeBody = body;
    return true;
  }

  @override
  Future<void> letSleep() async {
    sleeps++;
    awakeUntil = null;
  }
}

/// The workout screen on the first day of [testProgram], behind a page
/// with a button, as it sits behind the Today tab in the app.
class WorkoutHarness {
  WorkoutHarness(this.tester, {Program? program})
    : program = program ?? testProgram;

  static final start = DateTime.utc(2026, 12, 5, 9);

  final WidgetTester tester;

  /// The program whose first day is trained.
  final Program program;
  final db = testDatabase();
  final signals = FakeRestSignals();
  final permission = FakeNotificationPermission();
  final openedLinks = <Uri>[];
  DateTime now = start;
  late final String workoutId;

  WorkoutRepository get workouts => WorkoutRepository(db);

  /// Seeds the program and an empty workout, and opens the screen. A
  /// [free] workout has no program day but its own plan: those exercises,
  /// each with the plain working sets of one added during a workout.
  Future<void> open({
    Map<String, Object?> prefs = const {},
    Brightness brightness = Brightness.light,
    Future<void> Function(String workoutId)? seed,
    List<String>? free,
    Size size = const Size(402, 874),
    double textScale = 1,
    List<Override> overrides = const [],
  }) async {
    addTearDown(db.close);
    tester.view.physicalSize = size * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await ExerciseRepository(db).saveAll(program.exercises);
    final programs = ProgramRepository(db);
    await programs.save(program);
    await programs.activate(program.id, cycle: 1, at: start);
    for (final pref in prefs.entries) {
      await SettingsRepository(db).put(pref.key, pref.value);
    }
    final workout = free != null
        ? await workouts.start(
            plan: Routine(
              id: 'free',
              name: '',
              slots: [
                for (final id in free)
                  addedSlot(id: 'free.$id', exerciseId: id),
              ],
            ),
            at: start,
          )
        : await workouts.start(
            position: ProgramPosition(
              programId: program.id,
              cycle: 1,
              weekNumber: 1,
              dayId: program.days.first.id,
            ),
            at: start,
          );
    workoutId = workout.id;
    await seed?.call(workoutId);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...overrides,
          databaseProvider.overrideWithValue(db),
          clockProvider.overrideWithValue(() => now),
          restSignalsProvider.overrideWithValue(signals),
          notificationPermissionProvider.overrideWithValue(permission),
          openLinkProvider.overrideWithValue((link) async {
            openedLinks.add(link);
            return true;
          }),
        ],
        child: _App(
          workoutId: workoutId,
          brightness: brightness,
          prefs: prefs,
          textScale: textScale,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tap(find.text('open'));
  }

  /// Lets [seconds] pass, as the clock and the timers see it.
  Future<void> wait(int seconds) async {
    now = now.add(Duration(seconds: seconds));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
  }

  /// Taps [finder], scrolled into view first, and lets the screen settle.
  Future<void> tap(Finder finder) async {
    await revealClear(tester, finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Finder card(String name) => find.widgetWithText(ExerciseCard, name);

  /// A set's row of the open card, by kind and position: `working-0`.
  Finder row(String id) => find.byKey(ValueKey(id));

  Finder fieldOf(String rowId, int index) => find
      .descendant(of: row(rowId), matching: find.byType(TextField))
      .at(index);

  Finder tickOf(String rowId) => find.descendant(
    of: row(rowId),
    matching: find.byIcon(Icons.check_rounded),
  );

  /// The folded line of a logged set.
  Finder loggedLineOf(String rowId) => find.descendant(
    of: row(rowId),
    matching: find.byKey(const ValueKey('logged_set_line')),
  );

  /// A full sideways swipe across a set's row, from its label: a drag
  /// that starts on a text field moves its cursor instead.
  Future<void> swipeRow(String rowId, {bool left = true}) async {
    await revealClear(tester, row(rowId));
    await tester.pumpAndSettle();
    await swipeRowInPlace(rowId, left: left);
  }

  /// [swipeRow] without scrolling the row into view first.
  Future<void> swipeRowInPlace(String rowId, {bool left = true}) async {
    final gesture = await tester.startGesture(
      tester.getTopLeft(row(rowId)) + const Offset(20, 20),
    );
    for (var step = 0; step < 15; step++) {
      await gesture.moveBy(Offset(left ? -40 : 40, 0));
      await tester.pump(const Duration(milliseconds: 16));
    }
    await gesture.up();
    await tester.pumpAndSettle();
  }

  /// Opens a logged set's folded line back into its fields.
  Future<void> expand(String rowId) => tap(loggedLineOf(rowId));

  List<String> get rowLabels => [
    for (final row in tester.widgetList<SetRow>(find.byType(SetRow))) row.label,
  ];

  /// Types what is given into a set's fields and ticks it.
  Future<void> logSet(String rowId, {String? load, String? count}) async {
    await revealClear(tester, row(rowId));
    await tester.pumpAndSettle();
    if (load != null) await tester.enterText(fieldOf(rowId, 0), load);
    if (count != null) await tester.enterText(fieldOf(rowId, 1), count);
    await tap(tickOf(rowId));
  }

  Future<void> openMenuOf(String name, String action) async {
    await tap(
      find.descendant(
        of: card(name),
        matching: find.byTooltip('Exercise actions'),
      ),
    );
    await tap(find.text(action).last);
  }

  Future<Workout> workout() async => (await workouts.find(workoutId))!;

  Future<WorkoutExercise> done(String exerciseId) async => (await workout())
      .exercises
      .firstWhere((exercise) => exercise.exerciseId == exerciseId);
}

class _App extends StatefulWidget {
  const _App({
    required this.workoutId,
    required this.brightness,
    required this.prefs,
    this.textScale = 1,
  });

  final String workoutId;
  final Brightness brightness;
  final Map<String, Object?> prefs;
  final double textScale;

  @override
  State<_App> createState() => _AppState();
}

class _AppState extends State<_App> {
  late final _router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => Scaffold(
          body: Center(
            child: TextButton(
              onPressed: () => context.push(workoutRoute(widget.workoutId)),
              child: const Text('open'),
            ),
          ),
        ),
      ),
      GoRoute(
        path: '/workout/:id',
        builder: (context, state) =>
            WorkoutScreen(workoutId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/exercise/:id',
        builder: (context, state) =>
            Scaffold(body: Text('exercise page ${state.pathParameters['id']}')),
      ),
      GoRoute(
        path: platesSettingsRoute,
        builder: (context, state) => const PlatesPage(),
      ),
    ],
  );

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      theme: appTheme(widget.brightness),
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: _router,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(widget.textScale)),
        child: child!,
      ),
    );
  }
}
