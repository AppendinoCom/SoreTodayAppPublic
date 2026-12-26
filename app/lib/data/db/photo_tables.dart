import 'package:drift/drift.dart';

/// Photos the lifter took of their own exercises (schema 37), at most one
/// each. Device only, like `ProgressPhotos`: never synced, backed up or
/// sent; the files are in the app's documents folder.
@DataClassName('ExercisePhotoRow')
class ExercisePhotos extends Table {
  TextColumn get exerciseId => text()();

  /// The file's name in the photo folder.
  TextColumn get fileName => text()();
  DateTimeColumn get addedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {exerciseId};
}
