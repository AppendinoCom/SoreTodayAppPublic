import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/import/csv_table.dart';
import 'package:soretoday/domain/import/foreign_history.dart';
import 'package:soretoday/domain/import/foreign_values.dart';
import 'package:soretoday/domain/import/stable_id.dart';

void main() {
  group('CSV', () {
    test('quotes, commas, line breaks and doubled quotes inside a cell', () {
      final table = CsvTable.parse(
        '﻿Name,Note\r\n"Press, Close Grip","He said ""up""\nthen down"\r\n\r\n',
      );
      expect(table.header, ['Name', 'Note']);
      expect(table.rows, [
        ['Press, Close Grip', 'He said "up"\nthen down'],
      ]);
    });

    test('semicolons when the first line uses them', () {
      final table = CsvTable.parse('"A";"B, C"\n"1,5";"2"');
      expect(table.header, ['A', 'B, C']);
      expect(table.cell(table.rows.single, 'a'), '1,5');
    });

    test('columns are found however they are written', () {
      final table = CsvTable.parse('Exercise Name,weight_kg\nX,1');
      expect(table.has('exercise_name'), isTrue);
      expect(table.has('Weight (kg)'), isTrue);
      expect(table.cell(table.rows.single, 'missing'), '');
    });
  });

  test('numbers with a comma or a point', () {
    expect(numberOf('82,5'), 82.5);
    expect(numberOf(' 100 '), 100);
    expect(numberOf('heavy'), isNull);
    expect(countOf('0'), isNull);
    expect(countOf('7.6'), 8);
  });

  test('pounds to kilograms to the gram', () {
    expect(kilogramsOf('225', ForeignWeightUnit.lb), 102.058);
    expect(kilogramsOf('0', ForeignWeightUnit.kg), isNull);
    expect(weightUnitOf('Weight (lbs)'), ForeignWeightUnit.lb);
    expect(weightUnitOf('kgs'), ForeignWeightUnit.kg);
    expect(weightUnitOf('Weight'), isNull);
  });

  test('distances in meters', () {
    expect(metersOf('3', 'km'), 3000);
    expect(metersOf('1', 'mi'), 1609.3);
    expect(metersOf('1', 'parsec'), isNull);
  });

  test('spans of time', () {
    expect(secondsOf('90'), 90);
    expect(secondsOf('1:30'), 90);
    expect(secondsOf('0:01:30'), 90);
    expect(secondsOf('1h 5m'), 3900);
    expect(secondsOf('45m'), 2700);
    expect(secondsOf('30s'), 30);
    expect(secondsOf(''), isNull);
    expect(secondsOf('0'), isNull);
  });

  test('effort off the scale or an RPE of zero is no rating', () {
    expect(effortOf('8.5', zeroIsRating: false), 8.5);
    expect(effortOf('0', zeroIsRating: false), isNull);
    expect(effortOf('0', zeroIsRating: true), 0);
    expect(effortOf('11', zeroIsRating: false), isNull);
  });

  test('moments in the shapes the apps write', () {
    expect(momentOf('2024-03-07 18:20:05'), DateTime(2024, 3, 7, 18, 20, 5));
    expect(momentOf('2024-03-07'), DateTime(2024, 3, 7, 12));
    expect(momentOf('7 Mar 2024, 18:20'), DateTime(2024, 3, 7, 18, 20));
    expect(momentOf('Mar 7, 2024, 18:20'), DateTime(2024, 3, 7, 18, 20));
    expect(
      momentOf('2024-03-07T18:20:05Z'),
      DateTime.utc(2024, 3, 7, 18, 20, 5).toLocal(),
    );
    // Fitbod: a zone behind a space.
    expect(
      momentOf('2024-03-07 18:20:05 +0000'),
      DateTime.utc(2024, 3, 7, 18, 20, 5).toLocal(),
    );
    expect(
      momentOf('2024-03-07 18:20:05 +0130'),
      DateTime.utc(2024, 3, 7, 16, 50, 5).toLocal(),
    );
    expect(momentOf('yesterday'), isNull);
    expect(momentOf('2024-13-01'), isNull);
  });

  test('stable ids are the same for the same text only', () {
    expect(stableIdOf('hevy|a'), stableIdOf('hevy|a'));
    expect(stableIdOf('hevy|a'), isNot(stableIdOf('hevy|b')));
    expect(stableIdOf('x'), hasLength(16));
  });
}
