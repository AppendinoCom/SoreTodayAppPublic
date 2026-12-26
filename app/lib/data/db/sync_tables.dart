import 'package:drift/drift.dart';

/// Rows changed on this device since they last went up to the account, one
/// per row however often it changed. Written by the triggers of
/// `sync_triggers.dart`, not by the app's code: every write of a synced
/// table lands here, whichever feature made it. A row that is gone from
/// its table is a deletion still to be sent.
@DataClassName('SyncOutboxRow')
class SyncOutbox extends Table {
  /// The server's name of the row's collection (`logged_sets`).
  TextColumn get collection => text()();
  TextColumn get rowId => text()();

  /// Where the row hung when it was last written, so a deletion still
  /// knows its parent.
  TextColumn get parentId => text().nullable()();

  /// When it last changed, UTC with six fraction digits, as the server
  /// writes moments.
  TextColumn get changedAt => text()();

  @override
  Set<Column<Object>> get primaryKey => {collection, rowId};
}

/// The account the data on this device belongs to: at most one row. It
/// stays after signing out, so the same account picks up where it left
/// off and another account is not merged into it unasked.
@DataClassName('SyncAccountRow')
class SyncAccounts extends Table {
  TextColumn get userId => text()();

  /// The server's change counter as of the last page pulled.
  IntColumn get cursor => integer().withDefault(const Constant(0))();
  DateTimeColumn get lastSyncedAt => dateTime().nullable()();

  /// Whether the lifter's health data goes up too; `null` until the lifter
  /// has said, which counts as no.
  BoolColumn get sendsHealth => boolean().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {userId};
}

/// Rows from the server whose parent has not come down yet (pages follow
/// the server's change order, not the family tree). They are written when
/// the parent arrives.
@DataClassName('SyncParkedRow')
class SyncParked extends Table {
  TextColumn get collection => text()();
  TextColumn get rowId => text()();
  TextColumn get updatedAt => text()();

  /// The row's data as JSON.
  TextColumn get data => text()();

  @override
  Set<Column<Object>> get primaryKey => {collection, rowId};
}

/// While it has a row, the triggers do not log changes: the server's rows
/// being written are not the lifter's changes. Set and cleared inside one
/// transaction.
@DataClassName('SyncPauseRow')
class SyncPauses extends Table {
  IntColumn get id => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
