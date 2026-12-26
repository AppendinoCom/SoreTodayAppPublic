import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/export/csv_format.dart';
import 'package:soretoday/domain/import/csv_table.dart';

void main() {
  group('csvField', () {
    test('plain text is written as it is', () {
      expect(csvField('Bench Press'), 'Bench Press');
      expect(csvField(''), '');
    });

    test('commas, quotes and line breaks are quoted', () {
      expect(csvField('Squat, high bar'), '"Squat, high bar"');
      expect(csvField('The "good" one'), '"The ""good"" one"');
      expect(csvField('line one\nline two'), '"line one\nline two"');
      expect(csvField('a\r\nb'), '"a\r\nb"');
    });

    test('spaces at either end are quoted', () {
      expect(csvField(' padded'), '" padded"');
      expect(csvField('padded '), '"padded "');
    });
  });

  test('a record ends with CRLF and reads back cell for cell', () {
    final out = StringBuffer(csvByteOrderMark);
    final cells = ['a,b', 'say "hi"', 'two\nlines', '', 'x'];
    writeCsvRecord(out, ['h1', 'h2', 'h3', 'h4', 'h5']);
    writeCsvRecord(out, cells);
    expect(out.toString(), endsWith('x\r\n'));
    final table = CsvTable.parse(out.toString());
    expect(table.header, ['h1', 'h2', 'h3', 'h4', 'h5']);
    expect(table.rows.single, cells);
  });

  group('csvNumber', () {
    test('drops trailing zeros and keeps a dot', () {
      expect(csvNumber(82.5), '82.5');
      expect(csvNumber(100.0), '100');
      expect(csvNumber(100), '100');
      expect(csvNumber(0.125), '0.125');
      expect(csvNumber(1 / 3), '0.333');
      expect(csvNumber(1 / 3, decimals: 5), '0.33333');
      expect(csvNumber(-0.0001), '0');
    });

    test('nothing is an empty cell', () {
      expect(csvNumber(null), '');
      expect(csvNumber(double.nan), '');
    });
  });

  test('moments are ISO dates and times on the phone\'s clock', () {
    final moment = DateTime(2026, 3, 7, 8, 5, 9);
    expect(csvMoment(moment), '2026-03-07 08:05:09');
    expect(csvMoment(moment.toUtc()), '2026-03-07 08:05:09');
    expect(csvMoment(null), '');
    expect(csvDay(DateTime(987, 1, 2)), '0987-01-02');
  });
}
