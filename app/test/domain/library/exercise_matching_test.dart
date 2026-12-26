import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/library/exercise_library.dart';
import 'package:soretoday/domain/library/exercise_matching.dart';

LibraryMatcher _matcher(List<String> names) => LibraryMatcher(
  ExerciseLibrary(
    version: 't',
    entries: [
      for (final (index, name) in names.indexed)
        LibraryEntry(id: '$index', name: name),
    ],
  ),
);

final _library = _matcher([
  'Barbell Bench Press',
  'Dumbbell Bench Press',
  'Smith Machine Bench Press',
  'Dumbbell Incline Curl',
  'Dumbbell Hammer Curl',
  'Cable Hammer Curl (With Rope)',
  'Dumbbell Fly',
  'Barbell Romanian Deadlift',
  'Dumbbell Romanian Deadlift',
  'Machine Leg Extension',
  'Machine Standing Calf Raise',
  'Barbell Standing Calf Raise',
  'Barbell Hack Squat',
  'Sled Hack Squat',
  'Smith Machine Leg Press',
  'Sled 45° Leg Press',
  'Pull-Up',
  'Wide Grip Pull-Up',
  'Cable Pushdown',
  'EZ Barbell Curl',
  'Dumbbell Biceps Curl',
  'Dumbbell Lateral Raise (v2)',
  'Dumbbell Lateral Raise',
  'Sissy Squat',
  'Cable One Arm Pulldown',
  'Dumbbell Squat',
  'Band Bicycle Crunch',
]);

String? _match(String name) => _library.match(name)?.name;

void main() {
  test('the same words in another order are the same exercise', () {
    expect(_match('Incline Dumbbell Curl'), 'Dumbbell Incline Curl');
    expect(matchKey('Seated Cable Row'), matchKey('cable seated row'));
  });

  test('DB, BB and their kin are spelled out', () {
    expect(_match('Incline DB Curl'), 'Dumbbell Incline Curl');
    expect(_match('DB Flye'), 'Dumbbell Fly');
    expect(_match('DB Bicep Curl'), 'Dumbbell Biceps Curl');
    expect(_match('BB Bench Press'), 'Barbell Bench Press');
    expect(_match('DB RDL'), 'Dumbbell Romanian Deadlift');
    expect(_match('EZ-Bar Curl'), 'EZ Barbell Curl');
    expect(_match('EZ Bar Curls'), 'EZ Barbell Curl');
    expect(_match('1-Arm Cable Pulldown'), 'Cable One Arm Pulldown');
    expect(matchKey('Lever Leg Extension'), matchKey('Machine Leg Extension'));
  });

  test('hyphens, plurals, case and accents do not matter', () {
    expect(_match('pullup'), 'Pull-Up');
    expect(_match('Pull Ups'), 'Pull-Up');
    expect(_match('PULL-UP'), 'Pull-Up');
    expect(_match('Sissy Squats'), 'Sissy Squat');
    expect(_match('Triceps Pressdown'), isNull);
    expect(_match('Cable Pressdown'), 'Cable Pushdown');
    expect(matchKey('Smith Machine Squat'), matchKey('smith squat'));
    expect(matchKey('Crunches'), matchKey('crunch'));
    expect(matchKey('Bench Press'), isNot(matchKey('Bench Pres')));
  });

  test('a remark on how to train it that day is not part of the name', () {
    expect(_match('Bench Press (Heavy)'), 'Barbell Bench Press');
    expect(_match('Bench Press (Back off)'), 'Barbell Bench Press');
    expect(_match('A2: Sissy Squat'), 'Sissy Squat');
    expect(_match('Pull-Up (Wide Grip)'), 'Wide Grip Pull-Up');
    // Of two entries that differ in a remark, the plain one is meant.
    expect(_match('DB Lateral Raise'), 'Dumbbell Lateral Raise');
  });

  test('equipment a name leaves unsaid is filled in when one entry fits', () {
    expect(_match('Leg Extension'), 'Machine Leg Extension');
    expect(_match('Hammer Curl'), 'Dumbbell Hammer Curl');
  });

  test('when several entries fit, none is taken', () {
    expect(_match('Standing Calf Raise'), isNull);
    expect(_match('Hack Squat'), isNull);
  });

  test('a Smith machine or a band is never assumed', () {
    expect(_match('Leg Press'), isNull);
    expect(_match('Bicycle Crunch'), isNull);
  });

  test('the classic lifts mean the barbell', () {
    expect(_match('Bench Press'), 'Barbell Bench Press');
    expect(_match('Romanian Deadlift'), 'Barbell Romanian Deadlift');
    expect(_match('RDL'), 'Barbell Romanian Deadlift');
  });

  test('a name the library does not have matches nothing', () {
    expect(_match('Squat (Your Choice)'), isNull);
    expect(_match('Bayesian Cable Curl'), isNull);
    expect(_match(''), isNull);
    expect(_match('()'), isNull);
  });
}
