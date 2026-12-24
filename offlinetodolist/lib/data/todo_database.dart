import 'package:drift/drift.dart';

part 'todo_database.g.dart';

class SavedLists extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get normalizedName => text().unique()();
  TextColumn get frequency => text()();
  // ISO text preserves local calendar days and timestamp precision on all platforms.
  TextColumn get createdOn => text()();
  IntColumn get position => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

class SavedTasks extends Table {
  TextColumn get listId =>
      text().references(SavedLists, #id, onDelete: KeyAction.cascade)();
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get description => text().nullable()();
  TextColumn get priority => text()();
  TextColumn get dueDate => text().nullable()();
  TextColumn get availableOn => text().nullable()();
  IntColumn get occurrenceNumber => integer().nullable()();
  BoolColumn get isCompleted => boolean()();
  BoolColumn get successorScheduled => boolean()();
  IntColumn get position => integer()();

  @override
  Set<Column> get primaryKey => {listId, id};
}

class SavedOutcomes extends Table {
  TextColumn get listId =>
      text().references(SavedLists, #id, onDelete: KeyAction.cascade)();
  // An archived occurrence can outlive its active task, so this is not a task FK.
  TextColumn get taskId => text()();
  TextColumn get taskTitle => text()();
  TextColumn get recordedAt => text()();
  TextColumn get frequencyAtRecording => text()();
  IntColumn get occurrenceNumber => integer().nullable()();
  TextColumn get outcome => text().nullable()();
  IntColumn get position => integer()();

  @override
  Set<Column> get primaryKey => {listId, taskId};
}

@DriftDatabase(tables: [SavedLists, SavedTasks, SavedOutcomes])
class TodoDatabase extends _$TodoDatabase {
  TodoDatabase(super.e);

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, from, to) async {
      if (from == 1 && to == 2) {
        // Version 1 kept a legacy-import marker; application data stays in place.
        await customStatement('DROP TABLE IF EXISTS storage_metadata');
      } else {
        throw StateError('Unsupported SQLite schema version: $from.');
      }
    },
    beforeOpen: (_) async {
      await customStatement('PRAGMA foreign_keys = ON');
      await customStatement('PRAGMA busy_timeout = 5000');
    },
  );
}
