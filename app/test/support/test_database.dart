import 'package:drift/native.dart';
import 'package:soretoday/data/db/app_database.dart';

/// A fresh database in memory.
AppDatabase testDatabase() => AppDatabase(NativeDatabase.memory());

/// Ids `id-1`, `id-2`... instead of random ones.
String Function() countingIds() {
  var next = 0;
  return () => 'id-${++next}';
}
