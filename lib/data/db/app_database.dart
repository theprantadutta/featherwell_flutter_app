import 'package:drift/drift.dart';

part 'app_database.g.dart';

/// Key/value settings with a timestamp for last-write-wins sync later.
class SettingsEntries extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {key};
}

/// Single-row facts (current level, cached feather total).
class Meta extends Table {
  TextColumn get key => text()();
  IntColumn get value => integer()();

  @override
  Set<Column> get primaryKey => {key};
}

class LevelProgress extends Table {
  IntColumn get levelId => integer()();
  IntColumn get stars => integer()();
  IntColumn get bestMoves => integer()();
  IntColumn get levelSetVersion => integer()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {levelId};
}

class FeatherLedger extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get delta => integer()();
  TextColumn get reason => text()();
  TextColumn get ref => text().nullable()();
  DateTimeColumn get at => dateTime()();
}

class Birdbook extends Table {
  IntColumn get species => integer()();
  DateTimeColumn get discoveredAt => dateTime()();

  @override
  Set<Column> get primaryKey => {species};
}

class CosmeticsOwned extends Table {
  TextColumn get itemId => text()();

  @override
  Set<Column> get primaryKey => {itemId};
}

class PacksOwned extends Table {
  TextColumn get pack => text()();

  @override
  Set<Column> get primaryKey => {pack};
}

class CosmeticsEquipped extends Table {
  IntColumn get species => integer()();
  TextColumn get slot => text()();
  TextColumn get itemId => text()();

  @override
  Set<Column> get primaryKey => {species, slot};
}

class DailyResults extends Table {
  TextColumn get puzzleId => text()();
  IntColumn get moves => integer()();
  IntColumn get durationMs => integer()();

  /// JSON `[[speciesIndex, bar], ...]` in completion order.
  TextColumn get arrangement => text()();
  DateTimeColumn get completedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {puzzleId};
}

class HintAllowance extends Table {
  TextColumn get date => text()();
  IntColumn get used => integer()();

  @override
  Set<Column> get primaryKey => {date};
}

class Gifts extends Table {
  TextColumn get key => text()();

  @override
  Set<Column> get primaryKey => {key};
}

/// Store purchases delivered on this device (product IDs; restorable from the store).
class Entitlements extends Table {
  TextColumn get productId => text()();
  DateTimeColumn get grantedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {productId};
}

/// Changes waiting for the optional backend (cloud save, leaderboards).
class SyncOutbox extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get kind => text()();
  TextColumn get payload => text()();
  DateTimeColumn get createdAt => dateTime()();
}

@DriftDatabase(tables: [
  SettingsEntries,
  Meta,
  LevelProgress,
  FeatherLedger,
  Birdbook,
  CosmeticsOwned,
  PacksOwned,
  CosmeticsEquipped,
  DailyResults,
  HintAllowance,
  Gifts,
  SyncOutbox,
  Entitlements,
])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) => m.createAll(),
        onUpgrade: (m, from, to) async {
          if (from < 2) await m.createTable(entitlements);
          // Pre-release outbox rows used an older payload shape the API never accepted.
          if (from < 3) await delete(syncOutbox).go();
        },
      );
}
