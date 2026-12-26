import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/onboarding/day_greeting.dart';
import 'package:soretoday/domain/onboarding/getting_started.dart';

void main() {
  group('GettingStarted', () {
    test('a new lifter has everything to do, the gym first', () {
      final list = GettingStarted.of(const GettingStartedFacts());
      expect(
        [for (final item in list.items) item.task],
        [
          GettingStartedTask.setUpGym,
          GettingStartedTask.pickPlan,
          GettingStartedTask.importHistory,
          GettingStartedTask.firstWorkout,
        ],
      );
      expect(list.doneCount, 0);
      expect(list.nextTask, GettingStartedTask.setUpGym);
      expect(list.isVisible(isDismissed: false), isTrue);
    });

    test('each fact ticks off its own task', () {
      final list = GettingStarted.of(
        const GettingStartedFacts(hasGym: true, historySettled: true),
      );
      expect(list.doneCount, 2);
      expect(list.nextTask, GettingStartedTask.pickPlan);
      expect(
        [for (final item in list.items) item.isDone],
        [true, false, true, false],
      );
    });

    test('it goes away once all is done or when the lifter hides it', () {
      final done = GettingStarted.of(
        const GettingStartedFacts(
          hasGym: true,
          hasPlan: true,
          historySettled: true,
          hasFinishedWorkout: true,
        ),
      );
      expect(done.isAllDone, isTrue);
      expect(done.nextTask, isNull);
      expect(done.isVisible(isDismissed: false), isFalse);

      final fresh = GettingStarted.of(const GettingStartedFacts());
      expect(fresh.isVisible(isDismissed: true), isFalse);
    });
  });

  group('day greeting', () {
    test('morning, afternoon and evening by the hour', () {
      expect(dayPartOf(DateTime(2026, 12, 8, 7)), DayPart.morning);
      expect(dayPartOf(DateTime(2026, 12, 8, 12)), DayPart.afternoon);
      expect(dayPartOf(DateTime(2026, 12, 8, 17, 59)), DayPart.afternoon);
      expect(dayPartOf(DateTime(2026, 12, 8, 18)), DayPart.evening);
      expect(dayPartOf(DateTime(2026, 12, 8, 2)), DayPart.evening);
    });

    test('a workout finished earlier today counts as today', () {
      final now = DateTime(2026, 12, 8, 19);
      expect(isSameDay(DateTime(2026, 12, 8, 6), now), isTrue);
      expect(isSameDay(DateTime(2026, 12, 7, 23), now), isFalse);
      expect(isSameDay(null, now), isFalse);
    });
  });
}
