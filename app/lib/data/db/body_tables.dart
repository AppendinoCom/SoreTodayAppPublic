import 'package:drift/drift.dart';

/// Measurements of the lifter's body (schema 17): at most one of each kind
/// a day. Lengths in centimetres, body fat in percent. Synced.
@DataClassName('BodyMeasurementRow')
class BodyMeasurements extends Table {
  TextColumn get id => text()();

  /// `2026-12-05`.
  TextColumn get day => text()();

  /// `waist`, `body_fat`, … (`MeasurementKind.wire`).
  TextColumn get kind => text()();
  RealColumn get value => real()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {day, kind},
  ];
}

/// Progress photos (schema 17). Device only: never synced, backed up or
/// sent; the files are in the app's documents folder.
@DataClassName('ProgressPhotoRow')
class ProgressPhotos extends Table {
  TextColumn get id => text()();

  /// `2026-12-05`.
  TextColumn get day => text()();

  /// The file's name in the photo folder.
  TextColumn get fileName => text()();

  /// `front`, `side`, `back`, or `null`.
  TextColumn get pose => text().nullable()();
  DateTimeColumn get addedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// What this device has written to or read from the phone's health store
/// (schema 17), so nothing goes twice, and whether the integration is on.
/// Device only: health access is per phone.
@DataClassName('HealthRecordRow')
class HealthRecords extends Table {
  /// `HealthRecordKind.name`.
  TextColumn get kind => text()();

  /// The app's id of what was written, or the store's id of what was read.
  TextColumn get ref => text()();
  DateTimeColumn get at => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {kind, ref};
}

/// Body samples read from the phone's health store (schema 26): weight,
/// body fat and lean mass, each with the store's own id so it is kept
/// once. Device only, like [HealthRecords]: never synced, backed up or
/// sent (`HealthBodyStorage`).
@DataClassName('HealthBodySampleRow')
class HealthBodySamples extends Table {
  /// The store's id of the sample.
  TextColumn get sampleId => text()();

  /// `HealthBodyMetric.name`.
  TextColumn get metric => text()();
  DateTimeColumn get at => dateTime()();

  /// Kilograms, or percent for body fat.
  RealColumn get value => real()();

  /// The app or device that recorded it.
  TextColumn get source => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {sampleId};
}
