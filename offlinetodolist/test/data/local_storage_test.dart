import 'dart:convert';
import 'dart:io';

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
  late Directory directory;
  late File mainFile;
  late LocalStorage storage;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('offline_to_do_storage_');
    mainFile = File(
      '${directory.path}${Platform.pathSeparator}offline_to_do_list.json',
    );
    storage = LocalStorage(directory: directory);
  });

  tearDown(() async {
    // This directory is created exclusively for this test above.
    if (await directory.exists()) {
      await directory.delete(recursive: true);
    }
  });

  test(
    'first launch returns an empty mutable list without creating a save',
    () async {
      final lists = await storage.loadLists();

      expect(lists, isEmpty);
      expect(await mainFile.exists(), isFalse);
      lists.add(_sampleList());
      expect(lists, hasLength(1));
    },
  );

  test('repeated saves keep only one JSON data file', () async {
    final list = _sampleList();
    await storage.saveLists([list]);
    list.rename('Latest');
    await storage.saveLists([list]);
    expect((await storage.loadLists()).single.name, 'Latest');
    expect((await directory.list().toList()).map((entry) => entry.path), [
      mainFile.path,
    ]);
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
      final reloaded = (await LocalStorage(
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

    expect(await LocalStorage(directory: directory).loadLists(), isEmpty);
    final document = jsonDecode(await mainFile.readAsString());
    expect(document['version'], 1);
    expect(document['lists'], isEmpty);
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
      final loaded = await LocalStorage(directory: directory).loadLists();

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

      final restored = (await LocalStorage(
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
      final second = LocalStorage(directory: directory).saveLists([list]);
      list.rename('Unsaved change');

      await Future.wait([first, second]);

      expect((await storage.loadLists()).single.name, 'Second save');
    },
  );

  test('a load waits for an already requested save', () async {
    final save = storage.saveLists([_sampleList()]);
    final loaded = await LocalStorage(directory: directory).loadLists();
    await save;

    expect(loaded.single.name, 'Shopping');
  });

  test('saving creates a missing parent directory', () async {
    final nested = Directory(
      '${directory.path}${Platform.pathSeparator}nested',
    );
    final nestedStorage = LocalStorage(directory: nested);

    await nestedStorage.saveLists([_sampleList()]);

    expect(await nested.exists(), isTrue);
    expect((await nestedStorage.loadLists()).single.name, 'Shopping');
  });

  test(
    'unrecoverable data is reported and preserved instead of reset',
    () async {
      await mainFile.writeAsString('{broken json');

      await expectLater(storage.loadLists(), throwsFormatException);
      await expectLater(storage.saveLists([]), throwsFormatException);

      expect(await mainFile.readAsString(), '{broken json');
    },
  );

  test('a newer data version cannot be overwritten', () async {
    await storage.saveLists([_sampleList()]);
    await storage.saveLists([_sampleList()]);
    final document = jsonDecode(await mainFile.readAsString());
    document['version'] = 2;
    final newerData = jsonEncode(document);
    await mainFile.writeAsString(newerData);

    await expectLater(
      storage.loadLists(),
      throwsA(isA<StorageVersionException>()),
    );
    await expectLater(
      storage.saveLists([]),
      throwsA(isA<StorageVersionException>()),
    );
    expect(await mainFile.readAsString(), newerData);
  });

  test(
    'a failed write preserves the last save and does not block later saves',
    () async {
      await storage.saveLists([_sampleList()]);
      final blocker = Directory('${mainFile.path}.tmp');
      await blocker.create();
      final changed = _sampleList()..rename('Changed');

      await expectLater(
        storage.saveLists([changed]),
        throwsA(isA<FileSystemException>()),
      );
      expect((await storage.loadLists()).single.name, 'Shopping');

      await blocker.delete();
      await storage.saveLists([changed]);
      expect((await storage.loadLists()).single.name, 'Changed');
    },
  );

  test(
    'an unfinished temporary write does not replace the saved data',
    () async {
      await storage.saveLists([_sampleList()]);
      await File('${mainFile.path}.tmp').writeAsString('partial write');

      expect((await storage.loadLists()).single.name, 'Shopping');
      await storage.saveLists([_sampleList()..rename('Next save')]);
      expect((await storage.loadLists()).single.name, 'Next save');
    },
  );

  test(
    'a directory at the save path is an I/O error, not an empty checklist',
    () async {
      await Directory(mainFile.path).create();

      await expectLater(
        storage.loadLists(),
        throwsA(isA<FileSystemException>()),
      );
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

  final corruptions = <String, void Function(Map<String, dynamic>)>{
    'unknown repeat schedule': (json) =>
        json['lists'][0]['frequency'] = 'monthly',
    'unknown completion outcome': (json) =>
        json['lists'][0]['history'][0]['outcome'] = 'unknown',
    'missing completion flag': (json) =>
        json['lists'][0]['tasks'][0].remove('isCompleted'),
    'wrong boolean type': (json) =>
        json['lists'][0]['tasks'][0]['isCompleted'] = 'true',
    'invalid priority': (json) =>
        json['lists'][0]['tasks'][0]['priority'] = 'Urgent',
    'blank task name': (json) => json['lists'][0]['tasks'][0]['title'] = '  ',
    'invalid calendar date': (json) =>
        json['lists'][0]['tasks'][0]['dueDate'] = '2026-02-31T00:00:00.000',
    'time in a calendar date': (json) =>
        json['lists'][0]['createdOn'] = '2026-12-04T18:00:00.000',
    'invalid occurrence number': (json) =>
        json['lists'][0]['tasks'][0]['occurrenceNumber'] = 0,
    'duplicate task ID': (json) =>
        json['lists'][0]['tasks'].add(json['lists'][0]['tasks'][0]),
    'duplicate history ID': (json) =>
        json['lists'][0]['history'].add(json['lists'][0]['history'][0]),
    'duplicate list ID': (json) => json['lists'].add(json['lists'][0]),
    'duplicate list name': (json) {
      final duplicate = Map<String, dynamic>.from(json['lists'][0]);
      duplicate['id'] = 'another-id';
      duplicate['name'] = ' shopping ';
      json['lists'].add(duplicate);
    },
  };
  for (final entry in corruptions.entries) {
    test('loading rejects ${entry.key}', () async {
      await storage.saveLists([_sampleList()]);
      final document =
          jsonDecode(await mainFile.readAsString()) as Map<String, dynamic>;
      entry.value(document);
      final corrupted = jsonEncode(document);
      await mainFile.writeAsString(corrupted);

      await expectLater(storage.loadLists(), throwsFormatException);
      expect(await mainFile.readAsString(), corrupted);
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
