import 'today_outlook.dart';

/// Where the program the lifter follows stands, as far as today is
/// concerned.
enum ProgramStanding {
  /// No program is followed.
  none,

  /// A program is followed and has a day up next.
  following,

  /// The program is paused.
  paused,

  /// Every day of the current cycle is done.
  cycleDone,
}

/// What the one card at the top of Today is about. Exactly one applies;
/// [todayHeroState] picks the first that matches, in the order below.
sealed class TodayHeroState {
  const TodayHeroState();

  /// A short name, for keys and logs: `planned`, `done`, …
  String get name;
}

/// A workout of today is open: the way back into it.
final class HeroInProgress extends TodayHeroState {
  const HeroInProgress(this.session);

  final TodaySession session;

  @override
  String get name => 'in_progress';
}

/// Nothing was ever trained and no program is followed: the first steps.
final class HeroFirstRun extends TodayHeroState {
  const HeroFirstRun();

  @override
  String get name => 'first_run';
}

/// Something is planned for today and not done yet: [main] to start, and
/// what else today holds.
final class HeroPlanned extends TodayHeroState {
  const HeroPlanned({
    required this.main,
    this.alsoToday = const [],
    this.doneToday = const [],
    this.missedYesterday = const [],
    this.proposalPending = false,
  });

  /// What Start opens: today's lifting where there is any, else the first
  /// session planned.
  final Upcoming main;

  /// The rest of today's plan, after [main].
  final List<Upcoming> alsoToday;

  /// What today already has: part of the day is done.
  final List<TodaySession> doneToday;

  /// What was planned for yesterday and not done.
  final List<Upcoming> missedYesterday;

  /// A proposal to change today's program day waits for an answer; it
  /// comes before Start.
  final bool proposalPending;

  @override
  String get name => proposalPending ? 'proposal' : 'planned';
}

/// The program is paused and nothing else is planned today: the way to
/// resume it.
final class HeroProgramPaused extends TodayHeroState {
  const HeroProgramPaused();

  @override
  String get name => 'paused';
}

/// The program's cycle is finished and nothing else is planned today: the
/// way to the next cycle.
final class HeroCycleDone extends TodayHeroState {
  const HeroCycleDone();

  @override
  String get name => 'cycle_done';
}

/// Everything planned for today is done, or something was trained on a
/// day with nothing planned.
final class HeroDone extends TodayHeroState {
  const HeroDone({required this.done, this.next});

  /// Today's finished workouts, first to last.
  final List<TodaySession> done;
  final NextUp? next;

  @override
  String get name => 'done';
}

/// The program or the plan says rest today.
final class HeroRest extends TodayHeroState {
  const HeroRest({this.next});

  final NextUp? next;

  @override
  String get name => 'rest';
}

/// No program and no plan has anything for today.
final class HeroNothingPlanned extends TodayHeroState {
  const HeroNothingPlanned({this.next});

  final NextUp? next;

  @override
  String get name => 'nothing_planned';
}

/// The card at the top of Today, from where today stands ([outlook]), the
/// [program] the lifter follows, whether they ever [hasTrained] and
/// whether a proposal about today waits ([proposalPending]).
///
/// The first that matches wins: a workout in progress; the first run (no
/// workout ever, no program, nothing planned today); today's plan, with
/// the proposal as a notice; a paused program or a finished cycle when
/// nothing else is planned and nothing was done; done; rest; nothing
/// planned.
TodayHeroState todayHeroState({
  required TodayOutlook outlook,
  required ProgramStanding program,
  required bool hasTrained,
  bool proposalPending = false,
}) {
  if (outlook.inProgress.firstOrNull case final open?) {
    return HeroInProgress(open);
  }
  final remaining = outlook.remaining;
  if (!hasTrained && program == ProgramStanding.none && remaining.isEmpty) {
    return const HeroFirstRun();
  }
  if (remaining.isNotEmpty) {
    final main = _mainOf(remaining);
    return HeroPlanned(
      main: main,
      alsoToday: [
        for (final u in remaining)
          if (!identical(u, main)) u,
      ],
      doneToday: outlook.done,
      missedYesterday: outlook.missedYesterday,
      proposalPending: proposalPending,
    );
  }
  if (outlook.done.isEmpty) {
    if (program == ProgramStanding.paused &&
        outlook.status != TodayStatus.rest) {
      return const HeroProgramPaused();
    }
    if (program == ProgramStanding.cycleDone) return const HeroCycleDone();
  }
  return switch (outlook.status) {
    TodayStatus.done ||
    TodayStatus.partlyDone => HeroDone(done: outlook.done, next: outlook.next),
    TodayStatus.rest => HeroRest(next: outlook.next),
    _ => HeroNothingPlanned(next: outlook.next),
  };
}

/// Today's lifting first: a planned ride is the second thing of a day
/// that has both.
Upcoming _mainOf(List<Upcoming> remaining) =>
    remaining.where((u) => u.kind == SessionKind.strength).firstOrNull ??
    remaining.first;
