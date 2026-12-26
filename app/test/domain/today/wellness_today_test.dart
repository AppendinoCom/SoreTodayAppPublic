import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/today/wellness_today.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';
import 'package:soretoday/domain/wellness/readiness.dart';

final _today = CalendarDay(2026, 12, 16);

/// Today in Wellness focus (docs/APP_FOCUS.md 3.2, 3.4).
DayInputs _in({
  bool connected = true,
  bool checkIn = true,
  bool scores = true,
  bool score = true,
  bool before = true,
  bool energy = true,
  bool tonight = true,
  bool activity = true,
  bool activityToday = false,
  bool snoozed = false,
  bool open = false,
}) => DayInputs(
  connected: connected,
  checkInOn: checkIn,
  scoresShown: scores,
  hasScore: score,
  hadScoreBefore: before,
  hasEnergy: energy,
  tonightShown: tonight,
  activityShown: activity,
  activityToday: activityToday,
  connectSnoozed: snoozed,
  workoutOpen: open,
);

void main() {
  group('the five states', () {
    test('T1/T2: watch data and a score: every card', () {
      final inputs = _in();
      expect(dayHeroOf(inputs), DayHero.score);
      expect(dayCardsOf(inputs), [
        DayCard.hero,
        DayCard.energy,
        DayCard.tonight,
        DayCard.activity,
        DayCard.body,
        DayCard.week,
      ]);
    });

    test('T3: first day, nothing yet: hero, Body; Activity once it came', () {
      final inputs = _in(score: false, before: false, energy: false);
      expect(dayHeroOf(inputs), DayHero.firstMorning);
      expect(dayCardsOf(inputs), [DayCard.hero, DayCard.body]);
      expect(
        dayCardsOf(_in(score: false, before: false, activityToday: true)),
        [DayCard.hero, DayCard.activity, DayCard.body],
      );
    });

    test(
      'T4: no health source, check-in on: the connect card, no Activity',
      () {
        final inputs = _in(connected: false);
        expect(dayHeroOf(inputs), DayHero.score);
        expect(dayCardsOf(inputs), [
          DayCard.hero,
          DayCard.connect,
          DayCard.energy,
          DayCard.tonight,
          DayCard.body,
          DayCard.week,
        ]);
      },
    );

    test('T4 after Not now: the connect card is gone', () {
      expect(
        dayCardsOf(_in(connected: false, snoozed: true)),
        isNot(contains(DayCard.connect)),
      );
    });

    test('T4 with an activity logged by hand: Activity shows', () {
      expect(
        dayCardsOf(_in(connected: false, activityToday: true)),
        contains(DayCard.activity),
      );
    });

    test('T5: neither source nor check-in: the setup and Body only', () {
      final inputs = _in(
        connected: false,
        checkIn: false,
        score: false,
        activityToday: true,
      );
      expect(dayHeroOf(inputs), DayHero.setup);
      expect(dayCardsOf(inputs), [DayCard.hero, DayCard.body]);
    });
  });

  group('the other cases', () {
    test('a night not in yet after earlier days: the daily cards stay', () {
      final inputs = _in(score: false, energy: false);
      expect(dayHeroOf(inputs), DayHero.noNight);
      expect(dayCardsOf(inputs), [
        DayCard.hero,
        DayCard.tonight,
        DayCard.activity,
        DayCard.body,
        DayCard.week,
      ]);
    });

    test('scores off: no hero, the cards under it stay', () {
      final inputs = _in(scores: false);
      expect(dayHeroOf(inputs), DayHero.hidden);
      expect(dayCardsOf(inputs).first, DayCard.energy);
    });

    test('the Tonight and Activity switches hide their cards', () {
      final cards = dayCardsOf(_in(tonight: false, activity: false));
      expect(cards, isNot(contains(DayCard.tonight)));
      expect(cards, isNot(contains(DayCard.activity)));
    });

    test('Energy only when it can be worked out and is switched on', () {
      expect(dayCardsOf(_in(energy: false)), isNot(contains(DayCard.energy)));
      expect(
        dayCardsOf(
          const DayInputs(
            connected: true,
            checkInOn: true,
            scoresShown: true,
            hasScore: true,
            hadScoreBefore: true,
            hasEnergy: true,
            energyShown: false,
          ),
        ),
        isNot(contains(DayCard.energy)),
      );
    });

    test('a workout left open leads, in every state', () {
      expect(dayCardsOf(_in(open: true)).first, DayCard.openWorkout);
      expect(
        dayCardsOf(_in(connected: false, checkIn: false, open: true)).first,
        DayCard.openWorkout,
      );
    });
  });

  test('Not now holds for 30 days', () {
    expect(connectSnoozedOn(null, _today), isFalse);
    expect(connectSnoozedOn(_today, _today), isTrue);
    expect(connectSnoozedOn(_today.addDays(-29), _today), isTrue);
    expect(connectSnoozedOn(_today.addDays(-30), _today), isFalse);
  });

  test('recovering muscles only with a session in the last seven days', () {
    expect(recoveringShown(const [], _today), isFalse);
    expect(recoveringShown([_today.addDays(-6)], _today), isTrue);
    expect(recoveringShown([_today.addDays(-7)], _today), isFalse);
    expect(recoveringShown([_today.addDays(1)], _today), isFalse);
  });

  test('This week: seven days ending today, oldest first', () {
    final week = wellnessWeekOf(
      _today,
      bandOf: (day) => day == _today ? ReadinessBand.high : null,
      asleepOf: (day) => day == _today.addDays(-6) ? 420 : null,
    );
    expect(week, hasLength(7));
    expect(week.first.day, _today.addDays(-6));
    expect(week.first.asleepMinutes, 420);
    expect(week.last.band, ReadinessBand.high);
    expect(hadNightBefore(week, _today), isTrue);
    final onlyToday = wellnessWeekOf(
      _today,
      bandOf: (day) => day == _today ? ReadinessBand.low : null,
      asleepOf: (_) => null,
    );
    expect(hadNightBefore(onlyToday, _today), isFalse);
  });
}
