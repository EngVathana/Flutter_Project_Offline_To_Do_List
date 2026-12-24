import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter/foundation.dart' show kIsWeb, listEquals;
import 'package:path_provider/path_provider.dart';

import '../model/completion_outcome.dart';
import '../model/completion_record.dart';
import '../model/repeat_frequency.dart';
import '../model/repeat_rule.dart';
import '../model/task.dart';
import '../model/task_list.dart';
import '../service/recurring_task_service.dart';
import 'todo_database.dart';

/// One storage API backed by the same relational SQLite schema on native and web.
class LocalStorage {
  LocalStorage({this.directory, this.databaseName = 'offline_to_do_list'});

  final Object? directory;
  final String databaseName;
  TodoDatabase? _database;
  bool _closed = false;
  static final Map<String, Future<void>> _pending = {};

  TodoDatabase get _db => _database ??= TodoDatabase(_connectDatabase());

  static Future<LocalStorage> open() async {
    final storage = LocalStorage(
      directory: kIsWeb ? null : await getApplicationSupportDirectory(),
    );
    try {
      await storage._withLock(() async {
        await storage._db.customSelect('SELECT 1').get();
      });
      return storage;
    } catch (_) {
      await storage.close();
      rethrow;
    }
  }

  Future<List<TaskList>> loadLists({DateTime? today}) => _withLock(() async {
    // Read, roll over and save as one transaction, including across browser tabs.
    return _db.transaction(() async {
      final lists = await _readLists();
      if (today != null) {
        final recurring = RecurringTaskService();
        var changed = false;
        for (final list in lists) {
          // Rollover replaces expired task models and appends history models.
          final previousTasks = list.tasks;
          final previousHistory = list.history;
          recurring.refreshPeriod(list, today);
          changed =
              changed ||
              !listEquals(previousTasks, list.tasks) ||
              !listEquals(previousHistory, list.history);
        }
        if (changed) await _writeLists(lists);
      }
      return lists;
    });
  });

  Future<void> saveLists(List<TaskList> lists) async {
    // Validate and snapshot before yielding to retain call-time values.
    final snapshot = _snapshot(lists);
    await _withLock(() async {
      await _db.transaction(() => _writeLists(snapshot));
    });
  }

  Future<List<TaskList>> _readLists() async {
    final lists = await (_db.select(
      _db.savedLists,
    )..orderBy([(row) => OrderingTerm.asc(row.position)])).get();
    final tasks = await (_db.select(
      _db.savedTasks,
    )..orderBy([(row) => OrderingTerm.asc(row.position)])).get();
    final outcomes = await (_db.select(
      _db.savedOutcomes,
    )..orderBy([(row) => OrderingTerm.asc(row.position)])).get();
    try {
      final result = lists
          .map(
            (row) => TaskList(
              id: row.id,
              name: row.name,
              createdOn: _parseDate(row.createdOn, dateOnly: true),
              repeatRule: RepeatRule(
                RepeatFrequency.values.byName(row.frequency),
              ),
              tasks: tasks
                  .where((task) => task.listId == row.id)
                  .map(
                    (task) => Task(
                      id: task.id,
                      title: task.title,
                      description: task.description,
                      priority: task.priority,
                      dueDate: _date(task.dueDate),
                      availableOn: _date(task.availableOn),
                      occurrenceNumber: task.occurrenceNumber,
                      isCompleted: task.isCompleted,
                      successorScheduled: task.successorScheduled,
                    ),
                  )
                  .toList(),
              history: outcomes
                  .where((record) => record.listId == row.id)
                  .map(
                    (record) => CompletionRecord(
                      taskId: record.taskId,
                      taskTitle: record.taskTitle,
                      recordedAt: _parseDate(record.recordedAt),
                      frequencyAtRecording: RepeatFrequency.values.byName(
                        record.frequencyAtRecording,
                      ),
                      occurrenceNumber: record.occurrenceNumber,
                      outcome: record.outcome == null
                          ? null
                          : CompletionOutcome.values.byName(record.outcome!),
                    ),
                  )
                  .toList(),
            ),
          )
          .toList();
      return _snapshot(result);
    } on ArgumentError catch (error) {
      throw FormatException('Invalid saved data: ${error.message}');
    }
  }

  static DateTime? _date(String? value) =>
      value == null ? null : _parseDate(value, dateOnly: true);

  static DateTime _parseDate(String value, {bool dateOnly = false}) {
    final date = DateTime.tryParse(value);
    if (date == null ||
        date.toIso8601String() != value ||
        (dateOnly &&
            (date.isUtc ||
                date != DateTime(date.year, date.month, date.day)))) {
      throw FormatException('Invalid saved date: $value.');
    }
    return date;
  }

  // Explicit model copies retain all values before an asynchronous write starts.
  // Constructors validate individual models; collection rules are checked here.
  List<TaskList> _snapshot(List<TaskList> lists) {
    final ids = <String>{};
    final names = <String>{};
    try {
      return lists.map((list) {
        if (!ids.add(list.id) || !names.add(list.name.trim().toLowerCase())) {
          throw const FormatException(
            'Saved lists have duplicate IDs or names.',
          );
        }
        final historyIds = <String>{};
        return TaskList(
          id: list.id,
          name: list.name,
          createdOn: list.createdOn,
          repeatRule: RepeatRule(list.repeatRule.frequency),
          tasks: list.tasks
              .map(
                (task) => Task(
                  id: task.id,
                  title: task.title,
                  description: task.description,
                  priority: task.priority,
                  dueDate: task.dueDate,
                  availableOn: task.availableOn,
                  occurrenceNumber: task.occurrenceNumber,
                  isCompleted: task.isCompleted,
                  successorScheduled: task.successorScheduled,
                ),
              )
              .toList(),
          history: list.history.map((record) {
            if (!historyIds.add(record.taskId)) {
              throw const FormatException(
                'Saved history has duplicate task IDs.',
              );
            }
            return CompletionRecord(
              taskId: record.taskId,
              taskTitle: record.taskTitle,
              recordedAt: record.recordedAt,
              frequencyAtRecording: record.frequencyAtRecording,
              occurrenceNumber: record.occurrenceNumber,
              outcome: record.outcome,
            );
          }).toList(),
        );
      }).toList();
    } on ArgumentError catch (error) {
      throw FormatException('Invalid saved data: ${error.message}');
    }
  }

  Future<void> _writeLists(List<TaskList> lists) async {
    // Cascade removes children; the surrounding transaction keeps replacement atomic.
    await _db.delete(_db.savedLists).go();
    await _db.batch((batch) {
      for (var i = 0; i < lists.length; i++) {
        final list = lists[i];
        batch.insert(
          _db.savedLists,
          SavedListsCompanion.insert(
            id: list.id,
            name: list.name,
            normalizedName: list.name.trim().toLowerCase(),
            frequency: list.repeatRule.frequency.name,
            createdOn: list.createdOn.toIso8601String(),
            position: i,
          ),
        );
        for (var j = 0; j < list.tasks.length; j++) {
          final task = list.tasks[j];
          batch.insert(
            _db.savedTasks,
            SavedTasksCompanion.insert(
              listId: list.id,
              id: task.id,
              title: task.title,
              description: Value(task.description),
              priority: task.priority,
              dueDate: Value(task.dueDate?.toIso8601String()),
              availableOn: Value(task.availableOn?.toIso8601String()),
              occurrenceNumber: Value(task.occurrenceNumber),
              isCompleted: task.isCompleted,
              successorScheduled: task.successorScheduled,
              position: j,
            ),
          );
        }
        for (var j = 0; j < list.history.length; j++) {
          final record = list.history[j];
          batch.insert(
            _db.savedOutcomes,
            SavedOutcomesCompanion.insert(
              listId: list.id,
              taskId: record.taskId,
              taskTitle: record.taskTitle,
              recordedAt: record.recordedAt.toIso8601String(),
              frequencyAtRecording: record.frequencyAtRecording.name,
              occurrenceNumber: Value(record.occurrenceNumber),
              outcome: Value(record.outcome?.name),
              position: j,
            ),
          );
        }
      }
    });
  }

  // Drift selects the native SQLite or browser WebAssembly implementation.
  // Native file APIs are only called by the native connection.
  QueryExecutor _connectDatabase() => driftDatabase(
    name: databaseName,
    native: DriftNativeOptions(
      tempDirectoryPath: () async => Directory.systemTemp.path,
      databaseDirectory: () async {
        final folder = _nativeDirectory;
        await folder.create(recursive: true);
        return folder;
      },
    ),
    web: DriftWebOptions(
      sqlite3Wasm: Uri.parse('sqlite3.wasm'),
      driftWorker: Uri.parse('drift_worker.dart.js'),
      onResult: (result) {
        if (result.chosenImplementation == WasmStorageImplementation.inMemory) {
          unawaited(result.resolvedExecutor.close());
          throw StateError('Persistent browser storage is unavailable.');
        }
      },
    ),
  );

  Directory get _nativeDirectory {
    final folder = directory;
    if (folder is! Directory) {
      throw ArgumentError('A native database requires a Directory.');
    }
    return folder;
  }

  String get _storageIdentity {
    if (kIsWeb) return databaseName;
    final path = _nativeDirectory.absolute.path;
    return '${Platform.isWindows ? path.toLowerCase() : path}/$databaseName';
  }

  Future<T> _withLock<T>(Future<T> Function() operation) async {
    if (_closed) throw StateError('Local storage is closed.');
    final key = _storageIdentity;
    final previous = _pending[key] ?? Future<void>.value();
    final released = Completer<void>();
    _pending[key] = released.future;
    try {
      await previous;
      return await operation();
    } finally {
      released.complete();
      if (identical(_pending[key], released.future)) _pending.remove(key);
    }
  }

  /// Call when an injected storage instance is no longer used (e.g. in tests).
  Future<void> close() async {
    if (_closed) return;
    await _withLock(() async {
      _closed = true;
      await _database?.close();
    });
  }
}
