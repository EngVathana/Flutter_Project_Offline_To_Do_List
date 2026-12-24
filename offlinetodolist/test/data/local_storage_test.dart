import 'dart:io';

import 'package:drift/native.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions, MigrationStrategy;
import 'package:offlinetodolist/data/todo_database.dart';

import 'package:flutter_test/flutter_test.dart';
import 'package:offlinetodolist/data/local_storage.dart';
import 'package:offlinetodolist/model/completion_outcome.dart';
import 'package:offlinetodolist/model/completion_record.dart';
import 'package:offlinetodolist/model/repeat_frequency.dart';
import 'package:offlinetodolist/model/repeat_rule.dart';
import 'package:offlinetodolist/model/task.dart';
import 'package:offlinetodolist/model/task_list.dart';
import 'package:offlinetodolist/service/list_task_service.dart';
import 'package:offlinetodolist/service/recurring_task_service.dart';
import 'package:offlinetodolist/service/task_status_service.dart';

void main() {
  // These tests intentionally open independent SQLite connections to verify
  // persistence and ordering. They never share a QueryExecutor.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late Directory directory;
  late File mainFile;
  late LocalStorage storage;
  final opened = <LocalStorage>[];
  LocalStorage newStorage({required Directory directory}) {
    final result = LocalStorage(directory: directory);
    opened.add(result);
    return result;
  }

  Future<T> inspectDatabase<T>(Future<T> Function(TodoDatabase) action) async {
    final db = TodoDatabase(
      NativeDatabase(File('${directory.path}/offline_to_do_list.sqlite')),
    );
    try {
      return await action(db);
    } finally {
      await db.close();
    }
  }

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('offline_to_do_storage_');
    mainFile = File(
      '${directory.path}${Platform.pathSeparator}offline_to_do_list.sqlite',
    );
    storage = newStorage(directory: directory);
  });

  tearDown(() async {
    for (final instance in opened) {
      await instance.close();
    }
    opened.clear();
    // This directory is created exclusively for this test above.
    if (await directory.exists()) {
      await directory.delete(recursive: true);
    }
  });

  test(
    'first launch creates SQLite and returns an empty mutable list',
    () async {
      final lists = await storage.loadLists();

      expect(lists, isEmpty);
      expect(await mainFile.exists(), isTrue);
      lists.add(_sampleList());
      expect(lists, hasLength(1));
    },
  );

  test('repeated saves use a real SQLite database', () async {
    final list = _sampleList();
    await storage.saveLists([list]);
    list.rename('Latest');
    await storage.saveLists([list]);
    expect((await storage.loadLists()).single.name, 'Latest');
    expect(await mainFile.exists(), isTrue);
    final databaseFile = File('${directory.path}/offline_to_do_list.sqlite');
    final bytes = await databaseFile.openRead(0, 16).first;
    expect(String.fromCharCodes(bytes), 'SQLite format 3\u0000');
  });

  test(
    'loading with a date refreshes recurring periods and persists them',
    () async {
      final lists = <TaskList>[];
      final forms = ListTaskService();
      final list = forms.createList(
        lists: lists,
        name: 'Daily',
        frequency: RepeatFrequency.daily,
        createdOn: DateTime(2026, 12, 4),
      );
      forms.addTask(
        list: list,
        title: 'Exercise',
        today: DateTime(2026, 12, 4),
      );
      await storage.saveLists(lists);

      final refreshed = (await storage.loadLists(today: DateTime(2026, 12, 6)))
          .single;
      expect(refreshed.tasks.single.occurrenceNumber, 3);
      expect(refreshed.tasks.single.availableOn, DateTime(2026, 12, 6));
      expect(refreshed.history.map((record) => record.outcome), [
        CompletionOutcome.notCompleted,
        CompletionOutcome.notCompleted,
      ]);
      final reloaded = (await newStorage(
        directory: directory,
      ).loadLists(today: DateTime(2026, 12, 6))).single;
      expect(reloaded.tasks.single.id, refreshed.tasks.single.id);
      expect(reloaded.history, hasLength(2));
      expect(
        TaskStatusService().calculateProgress(reloaded, DateTime(2026, 12, 6)),
        0,
      );
    },
  );

  test('mockup checklist actions survive saving and reloading', () async {
    final lists = <TaskList>[];
    final forms = ListTaskService();
    final recurring = RecurringTaskService();
    final status = TaskStatusService();
    final today = DateTime(2026, 12, 4, 10);
    final list = forms.createList(
      lists: lists,
      name: 'Shopping',
      frequency: RepeatFrequency.none,
      createdOn: today,
    );
    final eggs = forms.addTask(list: list, title: 'Buy eggs', today: today);
    final rice = forms.addTask(list: list, title: 'Buy rice', today: today);
    recurring.setTaskCompleted(list, eggs.id, true, today);
    await storage.saveLists(lists);
    final restoredLists = await storage.loadLists();
    final restored = restoredLists.single;
    expect(status.calculateProgress(restored, today), 50);
    expect(
      status
          .filterTasks(restored, today, filter: TaskStatusFilter.completed)
          .single
          .id,
      eggs.id,
    );
    recurring.setTaskCompleted(restored, eggs.id, false, today);
    expect(restored.history, hasLength(1));
    recurring.setTaskCompleted(restored, rice.id, true, today);
    recurring.resetChecklist(restored);
    expect(status.calculateProgress(restored, today), 0);
    expect(restored.history, hasLength(2));
    forms.editTask(
      list: restored,
      taskId: rice.id,
      title: 'Brown rice',
      priority: 'High',
      today: today,
    );
    forms.renameList(
      lists: restoredLists,
      listId: restored.id,
      newName: 'Groceries',
    );
    forms.deleteTask(list: restored, taskId: eggs.id, confirmed: false);
    expect(restored.tasks, hasLength(2));
    forms.deleteTask(list: restored, taskId: eggs.id, confirmed: true);
    expect(restored.history.single.taskId, rice.id);
    await storage.saveLists(restoredLists);
    final latest = (await storage.loadLists()).single;
    expect(latest.name, 'Groceries');
    expect(latest.tasks.single.title, 'Brown rice');
    expect(latest.tasks.single.isCompleted, isFalse);
    expect(latest.history, hasLength(1));
    forms.deleteList(
      lists: restoredLists,
      listId: restored.id,
      confirmed: false,
    );
    expect(restoredLists, hasLength(1));
    forms.deleteList(
      lists: restoredLists,
      listId: restored.id,
      confirmed: true,
    );
    await storage.saveLists(restoredLists);
    expect(await storage.loadLists(), isEmpty);
  });

  test('saving an empty collection restores an empty collection', () async {
    await storage.saveLists([]);

    expect(await newStorage(directory: directory).loadLists(), isEmpty);
    expect(await mainFile.exists(), isTrue);
    await inspectDatabase((db) async {
      expect(await db.select(db.savedLists).get(), isEmpty);
      expect(await db.select(db.savedTasks).get(), isEmpty);
      expect(await db.select(db.savedOutcomes).get(), isEmpty);
    });
  });

  test(
    'a fresh storage instance restores every task and history field',
    () async {
      final source = _sampleList();
      source.addTask(
        Task(
          id: 'optional-fields',
          title: 'No deadline',
          priority: 'Low',
          successorScheduled: true,
        ),
      );
      source.recordOutcome(
        CompletionRecord(
          taskId: 'unset-outcome',
          taskTitle: 'No recorded outcome',
          recordedAt: DateTime(2026, 12, 4, 10),
          frequencyAtRecording: RepeatFrequency.none,
        ),
      );
      for (final outcome in CompletionOutcome.values) {
        source.recordOutcome(
          CompletionRecord(
            taskId: 'outcome-${outcome.name}',
            taskTitle: 'Outcome ${outcome.name}',
            recordedAt: DateTime.utc(2026, 12, 4, 10, 30, 45, 123, 456),
            frequencyAtRecording: RepeatFrequency.weekly,
            occurrenceNumber: 3,
            outcome: outcome,
          ),
        );
      }
      final others = [
        TaskList(
          id: 'daily',
          name: 'Daily',
          repeatRule: const RepeatRule(RepeatFrequency.daily),
          createdOn: DateTime(2026, 12, 4),
        ),
        TaskList(
          id: 'weekly',
          name: 'Weekly',
          repeatRule: const RepeatRule(RepeatFrequency.weekly),
          createdOn: DateTime(2026, 12, 4),
        ),
      ];

      await storage.saveLists([source, ...others]);
      final loaded = await newStorage(directory: directory).loadLists();

      expect(loaded.map((list) => list.id), ['shopping', 'daily', 'weekly']);
      final restored = loaded.first;
      expect(restored, isNot(same(source)));
      expect(restored.name, 'Shopping');
      expect(restored.createdOn, DateTime(2026, 12, 4));
      expect(restored.repeatRule.frequency, RepeatFrequency.none);
      expect(loaded[1].repeatRule.frequency, RepeatFrequency.daily);
      expect(loaded[2].repeatRule.frequency, RepeatFrequency.weekly);
      final task = restored.tasks.first;
      expect(task.id, 'task-1');
      expect(task.title, 'Buy eggs');
      expect(task.description, 'A dozen\n"Large" eggs');
      expect(task.priority, 'High');
      expect(task.dueDate, DateTime(2026, 12, 6));
      expect(task.availableOn, isNull);
      expect(task.occurrenceNumber, isNull);
      expect(task.isCompleted, isTrue);
      expect(task.successorScheduled, isFalse);
      final optional = restored.tasks.last;
      expect(optional.description, isNull);
      expect(optional.dueDate, isNull);
      expect(optional.priority, 'Low');
      expect(optional.isCompleted, isFalse);
      expect(optional.successorScheduled, isTrue);
      expect(restored.history[1].outcome, isNull);
      expect(restored.history[1].occurrenceNumber, isNull);
      expect(
        restored.history.skip(2).map((record) => record.outcome),
        CompletionOutcome.values,
      );
      for (final record in restored.history.skip(2)) {
        expect(
          record.recordedAt,
          DateTime.utc(2026, 12, 4, 10, 30, 45, 123, 456),
        );
        expect(record.recordedAt.isUtc, isTrue);
        expect(record.frequencyAtRecording, RepeatFrequency.weekly);
        expect(record.occurrenceNumber, 3);
      }

      restored.rename('Changed in memory');
      expect((await storage.loadLists()).first.name, 'Shopping');
    },
  );

  test(
    'restored successors retain their dates and do not duplicate on refresh',
    () async {
      final lists = <TaskList>[];
      final forms = ListTaskService();
      final routine = forms.createList(
        lists: lists,
        name: 'Workout',
        frequency: RepeatFrequency.daily,
        createdOn: DateTime(2026, 12, 4),
      );
      final task = forms.addTask(
        list: routine,
        title: 'Exercise',
        today: DateTime(2026, 12, 4),
      );
      final recurring = RecurringTaskService();
      recurring.completeTask(routine, task.id, DateTime(2026, 12, 4, 10));
      await storage.saveLists(lists);

      final restored = (await newStorage(
        directory: directory,
      ).loadLists()).single;
      expect(restored.tasks.single.id, routine.tasks.single.id);
      expect(restored.tasks.single.availableOn, DateTime(2026, 12, 5));
      expect(restored.tasks.single.dueDate, DateTime(2026, 12, 5));
      expect(restored.tasks.single.occurrenceNumber, 2);
      expect(
        TaskStatusService().calculateProgress(restored, DateTime(2026, 12, 4)),
        100,
      );

      recurring.refreshPeriod(restored, DateTime(2026, 12, 5));
      recurring.refreshPeriod(restored, DateTime(2026, 12, 5));
      expect(restored.tasks, hasLength(1));
      expect(restored.history, hasLength(1));
      recurring.completeTask(
        restored,
        restored.tasks.single.id,
        DateTime(2026, 12, 5, 12),
      );
      await storage.saveLists([restored]);
      expect((await storage.loadLists()).single.history, hasLength(2));
    },
  );

  test(
    'overlapping saves capture call-time values and keep the latest request',
    () async {
      final list = _sampleList();
      final first = storage.saveLists([list]);
      list.rename('Second save');
      final second = newStorage(directory: directory).saveLists([list]);
      list.rename('Unsaved change');

      await Future.wait([first, second]);

      expect((await storage.loadLists()).single.name, 'Second save');
    },
  );

  test('a load waits for an already requested save', () async {
    final save = storage.saveLists([_sampleList()]);
    final loaded = await newStorage(directory: directory).loadLists();
    await save;

    expect(loaded.single.name, 'Shopping');
  });

  test('saving creates a missing parent directory', () async {
    final nested = Directory(
      '${directory.path}${Platform.pathSeparator}nested',
    );
    final nestedStorage = newStorage(directory: nested);

    await nestedStorage.saveLists([_sampleList()]);

    expect(await nested.exists(), isTrue);
    expect((await nestedStorage.loadLists()).single.name, 'Shopping');
  });

  test('an unreadable SQLite file is reported and preserved', () async {
    await mainFile.writeAsString('damaged SQLite database');
    await expectLater(storage.loadLists(), throwsA(isA<Exception>()));
    await expectLater(storage.saveLists([]), throwsA(isA<Exception>()));
    expect(await mainFile.readAsString(), 'damaged SQLite database');
  });

  test('future SQLite schemas are preserved and rejected', () async {
    await storage.saveLists([_sampleList()]);
    await storage.close();
    await inspectDatabase(
      (db) => db.customStatement('PRAGMA user_version = 99'),
    );
    final reopened = newStorage(directory: directory);
    final unsupported = throwsA(
      predicate<Object>(
        (error) =>
            error.toString().contains('Unsupported SQLite schema version: 99'),
      ),
    );
    await expectLater(reopened.loadLists(), unsupported);
    await expectLater(reopened.saveLists([]), unsupported);
  });

  test(
    'a SQLite failure rolls back deleted rows and permits a later save',
    () async {
      await storage.saveLists([_sampleList()]);
      await inspectDatabase(
        (db) => db.customStatement(
          "CREATE TRIGGER reject_save BEFORE INSERT ON saved_tasks BEGIN SELECT RAISE(ABORT, 'simulated disk failure'); END",
        ),
      );
      await expectLater(
        storage.saveLists([_sampleList()..rename('Changed')]),
        throwsA(isA<Exception>()),
      );
      final preserved = (await storage.loadLists()).single;
      expect(preserved.name, 'Shopping');
      expect(preserved.tasks.single.title, 'Buy eggs');
      expect(preserved.history, hasLength(1));
      await inspectDatabase(
        (db) => db.customStatement('DROP TRIGGER reject_save'),
      );
      await storage.saveLists([_sampleList()..rename('Changed')]);
      expect((await storage.loadLists()).single.name, 'Changed');
    },
  );

  test('version 1 SQLite data survives removing the import metadata table', () async {
    final old = _VersionOneDatabase(NativeDatabase(mainFile));
    try {
      await old
          .into(old.savedLists)
          .insert(
            SavedListsCompanion.insert(
              id: 'existing',
              name: 'Existing list',
              normalizedName: 'existing list',
              frequency: 'none',
              createdOn: '2026-12-04T00:00:00.000',
              position: 0,
            ),
          );
      await old
          .into(old.savedTasks)
          .insert(
            SavedTasksCompanion.insert(
              listId: 'existing',
              id: 'old-task',
              title: 'Existing task',
              priority: 'High',
              isCompleted: true,
              successorScheduled: false,
              position: 0,
            ),
          );
      await old
          .into(old.savedOutcomes)
          .insert(
            SavedOutcomesCompanion.insert(
              listId: 'existing',
              taskId: 'old-task',
              taskTitle: 'Existing task',
              recordedAt: '2026-12-04T10:00:00.000Z',
              frequencyAtRecording: 'none',
              position: 0,
            ),
          );
    } finally {
      await old.close();
    }
    final restored = (await storage.loadLists()).single;
    expect(restored.name, 'Existing list');
    expect(restored.tasks.single.isCompleted, isTrue);
    expect(restored.history.single.taskId, 'old-task');
    await inspectDatabase((db) async {
      expect(
        (await db.customSelect('PRAGMA user_version').getSingle()).read<int>(
          'user_version',
        ),
        2,
      );
      expect(
        await db
            .customSelect(
              "SELECT name FROM sqlite_master WHERE name = 'storage_metadata'",
            )
            .get(),
        isEmpty,
      );
    });
    await storage.saveLists([restored..rename('Updated list')]);
    expect(
      (await newStorage(directory: directory).loadLists()).single.name,
      'Updated list',
    );
  });

  test(
    'save snapshots deep-copy tasks and collections before awaiting',
    () async {
      final list = _sampleList();
      final pending = storage.saveLists([list]);
      list.tasks.single.updateDetails(title: 'Unsaved task', priority: 'Low');
      list.tasks.single.markPending();
      list.addTask(Task(id: 'unsaved', title: 'Unsaved addition'));
      list.removeHistoryForTask('task-1');
      await pending;
      final saved = (await storage.loadLists()).single;
      expect(saved.tasks, hasLength(1));
      expect(saved.tasks.single.title, 'Buy eggs');
      expect(saved.tasks.single.description, 'A dozen\n"Large" eggs');
      expect(saved.tasks.single.priority, 'High');
      expect(saved.tasks.single.isCompleted, isTrue);
      expect(saved.tasks.single.dueDate, DateTime(2026, 12, 6));
      expect(saved.history, hasLength(1));
    },
  );

  test('loading an unchanged period does not rewrite SQLite rows', () async {
    final lists = <TaskList>[];
    final forms = ListTaskService();
    final routine = forms.createList(
      lists: lists,
      name: 'Routine',
      frequency: RepeatFrequency.daily,
      createdOn: DateTime(2026, 12, 4),
    );
    forms.addTask(
      list: routine,
      title: 'Exercise',
      today: DateTime(2026, 12, 4),
    );
    await storage.saveLists(lists);
    await inspectDatabase(
      (db) => db.customStatement(
        "CREATE TRIGGER reject_rewrite BEFORE DELETE ON saved_lists BEGIN SELECT RAISE(ABORT, 'unchanged period was rewritten'); END",
      ),
    );
    final unchanged = (await storage.loadLists(today: DateTime(2026, 12, 4)))
        .single;
    expect(unchanged.tasks.single.id, routine.tasks.single.id);
    expect(unchanged.history, isEmpty);
    await inspectDatabase(
      (db) => db.customStatement('DROP TRIGGER reject_rewrite'),
    );
    expect(
      (await storage.loadLists(today: DateTime(2026, 12, 5))).single.history,
      hasLength(1),
    );
  });

  test(
    'SQL foreign keys cascade children and preserve archived outcomes',
    () async {
      final list = _sampleList();
      list.recordOutcome(
        CompletionRecord(
          taskId: 'archived',
          taskTitle: 'Previous occurrence',
          recordedAt: DateTime(2026, 12, 3),
          frequencyAtRecording: RepeatFrequency.daily,
          occurrenceNumber: 1,
          outcome: CompletionOutcome.notCompleted,
        ),
      );
      await storage.saveLists([list]);
      await inspectDatabase((db) async {
        expect(await db.select(db.savedOutcomes).get(), hasLength(2));
        await db.delete(db.savedLists).go();
        expect(await db.select(db.savedTasks).get(), isEmpty);
        expect(await db.select(db.savedOutcomes).get(), isEmpty);
      });
      expect(await storage.loadLists(), isEmpty);
    },
  );

  test('different lists can use the same task ID', () async {
    final other = TaskList(
      id: 'other',
      name: 'Other',
      repeatRule: const RepeatRule(RepeatFrequency.none),
      createdOn: DateTime(2026, 12, 4),
      tasks: [Task(id: 'task-1', title: 'Separate task')],
    );
    await storage.saveLists([_sampleList(), other]);
    expect(
      (await storage.loadLists()).last.tasks.single.title,
      'Separate task',
    );
  });

  test(
    'a directory at the save path is an I/O error, not an empty checklist',
    () async {
      await Directory(mainFile.path).create();

      await expectLater(
        storage.loadLists(),
        throwsA(
          predicate<Object>(
            (error) =>
                error.toString().contains('unable to open database file'),
          ),
        ),
      );
      expect(await Directory(mainFile.path).exists(), isTrue);
    },
  );

  test('invalid collections cannot replace an existing save', () async {
    await storage.saveLists([_sampleList()]);
    final first = _sampleList();
    final duplicate = _sampleList();

    await expectLater(
      storage.saveLists([first, duplicate]),
      throwsFormatException,
    );
    expect((await storage.loadLists()).single.name, 'Shopping');
    await storage.saveLists([first..rename('Valid later save')]);
    expect((await storage.loadLists()).single.name, 'Valid later save');
  });

  final corruptions = <String, String>{
    'unknown repeat schedule': "UPDATE saved_lists SET frequency = 'monthly'",
    'unknown completion outcome':
        "UPDATE saved_outcomes SET outcome = 'unknown'",
    'invalid priority': "UPDATE saved_tasks SET priority = 'Urgent'",
    'blank task name': "UPDATE saved_tasks SET title = '  '",
    'blank task ID': "UPDATE saved_tasks SET id = ''",
    'blank list name': "UPDATE saved_lists SET name = '  '",
    'blank history title': "UPDATE saved_outcomes SET task_title = ''",
    'invalid calendar date':
        "UPDATE saved_tasks SET due_date = '2026-02-31T00:00:00.000'",
    'time in a calendar date':
        "UPDATE saved_lists SET created_on = '2026-12-04T18:00:00.000'",
    'invalid recorded date':
        "UPDATE saved_outcomes SET recorded_at = 'invalid'",
    'invalid occurrence number': "UPDATE saved_tasks SET occurrence_number = 0",
    'invalid history period': "UPDATE saved_outcomes SET occurrence_number = 0",
    'duplicate list name': "INSERT INTO saved_lists SELECT 'another-id', ' shopping ', 'different-index-value', frequency, created_on, 1 FROM saved_lists",
  };
  for (final entry in corruptions.entries) {
    test('loading rejects SQLite rows with ${entry.key}', () async {
      await storage.saveLists([_sampleList()]);
      await inspectDatabase((db) => db.customStatement(entry.value));
      await expectLater(storage.loadLists(), throwsFormatException);
    });
  }

  final constraintFailures = <String, String>{
    'missing completion flag': 'UPDATE saved_tasks SET is_completed = NULL',
    'invalid boolean': 'UPDATE saved_tasks SET is_completed = 2',
    'duplicate list ID': 'INSERT INTO saved_lists SELECT * FROM saved_lists',
    'duplicate task ID': 'INSERT INTO saved_tasks SELECT * FROM saved_tasks',
    'duplicate history ID':
        'INSERT INTO saved_outcomes SELECT * FROM saved_outcomes',
  };
  for (final entry in constraintFailures.entries) {
    test('SQLite prevents ${entry.key}', () async {
      await storage.saveLists([_sampleList()]);
      await expectLater(
        inspectDatabase((db) => db.customStatement(entry.value)),
        throwsA(isA<Exception>()),
      );
      final restored = (await storage.loadLists()).single;
      expect(restored.name, 'Shopping');
      expect(restored.tasks.single.isCompleted, isTrue);
      expect(restored.history, hasLength(1));
    });
  }
}

TaskList _sampleList() {
  return TaskList(
    id: 'shopping',
    name: 'Shopping',
    repeatRule: const RepeatRule(RepeatFrequency.none),
    createdOn: DateTime(2026, 12, 4),
    tasks: [
      Task(
        id: 'task-1',
        title: 'Buy eggs',
        description: 'A dozen\n"Large" eggs',
        priority: 'High',
        dueDate: DateTime(2026, 12, 6),
        isCompleted: true,
      ),
    ],
    history: [
      CompletionRecord(
        taskId: 'task-1',
        taskTitle: 'Buy eggs',
        recordedAt: DateTime(2026, 12, 4, 10, 30),
        frequencyAtRecording: RepeatFrequency.none,
        outcome: CompletionOutcome.onTime,
      ),
    ],
  );
}

// Recreates the previous SQLite schema to test the real on-disk upgrade.
class _VersionOneDatabase extends TodoDatabase {
  _VersionOneDatabase(super.e);
  @override
  int get schemaVersion => 1;
  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await customStatement(
        'CREATE TABLE storage_metadata (key TEXT PRIMARY KEY, value TEXT NOT NULL)',
      );
      await customStatement(
        "INSERT INTO storage_metadata VALUES ('legacy_import_complete', 'done')",
      );
    },
    beforeOpen: super.migration.beforeOpen,
  );
}
