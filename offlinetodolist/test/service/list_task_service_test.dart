import 'package:flutter_test/flutter_test.dart';
import 'package:offlinetodolist/model/completion_outcome.dart';
import 'package:offlinetodolist/model/completion_record.dart';
import 'package:offlinetodolist/model/repeat_frequency.dart';
import 'package:offlinetodolist/model/task.dart';
import 'package:offlinetodolist/model/task_list.dart';
import 'package:offlinetodolist/service/list_task_service.dart';
import 'package:offlinetodolist/service/recurring_task_service.dart';
import 'package:offlinetodolist/service/task_status_service.dart';

void main() {
  late ListTaskService service;
  late List<TaskList> lists;

  setUp(() {
    service = ListTaskService();
    lists = [];
  });

  TaskList formList(RepeatFrequency frequency) {
    return service.createList(
      lists: lists,
      name: 'Tasks ${lists.length + 1}',
      frequency: frequency,
      createdOn: DateTime(2026, 12, 4),
    );
  }

  test('creates an empty list and trims its name', () {
    final list = service.createList(
      lists: lists,
      name: '  Workout  ',
      frequency: RepeatFrequency.daily,
    );

    expect(lists, contains(list));
    expect(list.name, 'Workout');
    expect(list.repeatRule.frequency, RepeatFrequency.daily);
    expect(list.tasks, isEmpty);
    expect(list.history, isEmpty);
  });

  test('keeps the schedule start date when a list is renamed', () {
    final list = service.createList(
      lists: lists,
      name: 'Workout',
      frequency: RepeatFrequency.weekly,
      createdOn: DateTime(2026, 12, 4, 18, 30),
    );

    expect(list.createdOn, DateTime(2026, 12, 4));

    service.renameList(lists: lists, listId: list.id, newName: 'Training');

    expect(list.createdOn, DateTime(2026, 12, 4));
    expect(list.repeatRule.frequency, RepeatFrequency.weekly);
  });

  test('rejects a blank list name', () {
    expect(
      () => service.createList(
        lists: lists,
        name: '   ',
        frequency: RepeatFrequency.none,
      ),
      throwsArgumentError,
    );

    expect(lists, isEmpty);
  });

  test('rejects duplicate names ignoring capitalization', () {
    service.createList(
      lists: lists,
      name: 'Workout',
      frequency: RepeatFrequency.daily,
    );

    expect(
      () => service.createList(
        lists: lists,
        name: ' workout ',
        frequency: RepeatFrequency.weekly,
      ),
      throwsArgumentError,
    );

    expect(lists, hasLength(1));
  });

  test('renames a list while preserving its ID and schedule', () {
    final list = service.createList(
      lists: lists,
      name: 'Workout',
      frequency: RepeatFrequency.daily,
    );

    final originalId = list.id;

    service.renameList(
      lists: lists,
      listId: list.id,
      newName: '  Morning Workout  ',
    );

    expect(list.name, 'Morning Workout');
    expect(list.id, originalId);
    expect(list.repeatRule.frequency, RepeatFrequency.daily);
  });

  test('rejects renaming to another list name', () {
    final workout = service.createList(
      lists: lists,
      name: 'Workout',
      frequency: RepeatFrequency.daily,
    );

    service.createList(
      lists: lists,
      name: 'Study',
      frequency: RepeatFrequency.weekly,
    );

    expect(
      () => service.renameList(
        lists: lists,
        listId: workout.id,
        newName: ' study ',
      ),
      throwsArgumentError,
    );

    expect(workout.name, 'Workout');
  });

  test('allows keeping the same name with different capitalization', () {
    final list = service.createList(
      lists: lists,
      name: 'Workout',
      frequency: RepeatFrequency.daily,
    );

    service.renameList(lists: lists, listId: list.id, newName: 'WORKOUT');

    expect(list.name, 'WORKOUT');
  });

  test('keeps a list when deletion is canceled', () {
    final list = service.createList(
      lists: lists,
      name: 'Workout',
      frequency: RepeatFrequency.daily,
    );

    service.deleteList(lists: lists, listId: list.id, confirmed: false);

    expect(lists, contains(list));
  });

  test('removes only the selected list after confirmation', () {
    final workout = service.createList(
      lists: lists,
      name: 'Workout',
      frequency: RepeatFrequency.daily,
    );

    final shopping = service.createList(
      lists: lists,
      name: 'Shopping',
      frequency: RepeatFrequency.none,
    );

    service.deleteList(lists: lists, listId: workout.id, confirmed: true);

    expect(lists, hasLength(1));
    expect(lists.single, shopping);
  });

  test('rejects confirmed deletion of a nonexistent list', () {
    expect(
      () => service.deleteList(
        lists: lists,
        listId: 'missing-list',
        confirmed: true,
      ),
      throwsArgumentError,
    );

    expect(lists, isEmpty);
  });

  group('List repeat filters', () {
    test('All and each schedule return matching lists in insertion order', () {
      final none = formList(RepeatFrequency.none);
      final daily = formList(RepeatFrequency.daily);
      final weekly = formList(RepeatFrequency.weekly);
      expect(service.filterLists(lists), [none, daily, weekly]);
      expect(service.filterLists(lists, frequency: RepeatFrequency.none), [
        none,
      ]);
      expect(service.filterLists(lists, frequency: RepeatFrequency.daily), [
        daily,
      ]);
      expect(service.filterLists(lists, frequency: RepeatFrequency.weekly), [
        weekly,
      ]);
      expect(() => service.filterLists(lists).clear(), throwsUnsupportedError);
      expect(lists, [none, daily, weekly]);
    });

    test('unmatched schedules return an empty result', () {
      formList(RepeatFrequency.none);
      expect(
        service.filterLists(lists, frequency: RepeatFrequency.daily),
        isEmpty,
      );
      expect(service.filterLists([]), isEmpty);
    });
  });

  group('Task creation', () {
    test('None tasks trim details and default to pending Medium priority', () {
      final list = formList(RepeatFrequency.none);
      final task = service.addTask(
        list: list,
        title: '  Buy eggs  ',
        description: '  A dozen  ',
        today: DateTime(2026, 12, 4, 10),
      );

      expect(list.tasks, [task]);
      expect(task.title, 'Buy eggs');
      expect(task.description, 'A dozen');
      expect(task.priority, 'Medium');
      expect(task.dueDate, isNull);
      expect(task.availableOn, isNull);
      expect(task.occurrenceNumber, isNull);
      expect(task.isCompleted, isFalse);
      expect(task.successorScheduled, isFalse);
      expect(list.history, isEmpty);
    });

    test(
      'duplicate task names have distinct IDs and retain insertion order',
      () {
        final list = formList(RepeatFrequency.none);
        final first = service.addTask(
          list: list,
          title: 'Buy eggs',
          priority: 'Low',
          today: DateTime(2026, 12, 4),
        );
        final second = service.addTask(
          list: list,
          title: 'Buy eggs',
          priority: 'High',
          today: DateTime(2026, 12, 4),
        );

        expect(first.id, isNot(second.id));
        expect(list.tasks, [first, second]);
      },
    );

    test('blank names are rejected without changing the list', () {
      final list = formList(RepeatFrequency.none);

      expect(
        () => service.addTask(
          list: list,
          title: ' \n\t ',
          today: DateTime(2026, 12, 4),
        ),
        throwsArgumentError,
      );
      expect(list.tasks, isEmpty);
      expect(list.history, isEmpty);
    });

    test('unsupported priorities are rejected without adding a task', () {
      final list = formList(RepeatFrequency.none);

      expect(
        () => service.addTask(
          list: list,
          title: 'Buy eggs',
          priority: 'Urgent',
          today: DateTime(2026, 12, 4),
        ),
        throwsArgumentError,
      );
      expect(list.tasks, isEmpty);
    });

    test(
      'Daily tasks receive today as their deadline and current day number',
      () {
        final list = formList(RepeatFrequency.daily);
        final task = service.addTask(
          list: list,
          title: 'Exercise',
          today: DateTime(2026, 12, 8, 23, 59),
        );

        expect(task.availableOn, DateTime(2026, 12, 8));
        expect(task.dueDate, DateTime(2026, 12, 8));
        expect(task.occurrenceNumber, 5);
        expect(TaskStatusService().currentTasks(list, DateTime(2026, 12, 8)), [
          task,
        ]);
      },
    );

    test('Daily deadlines cannot be changed to another day', () {
      final list = formList(RepeatFrequency.daily);

      expect(
        () => service.addTask(
          list: list,
          title: 'Exercise',
          today: DateTime(2026, 12, 4),
          dueDate: DateTime(2026, 12, 5),
        ),
        throwsArgumentError,
      );
      expect(list.tasks, isEmpty);
    });

    test('Weekly tasks require a deadline', () {
      final list = formList(RepeatFrequency.weekly);

      expect(
        () => service.addTask(
          list: list,
          title: 'Clean kitchen',
          today: DateTime(2026, 12, 4),
        ),
        throwsArgumentError,
      );
      expect(list.tasks, isEmpty);
    });

    test(
      'Weekly deadlines include both ends of the current seven-day period',
      () {
        final list = formList(RepeatFrequency.weekly);
        for (final dueDate in [
          DateTime(2026, 12, 4),
          DateTime(2026, 12, 10, 23, 59),
        ]) {
          final task = service.addTask(
            list: list,
            title: 'Clean kitchen',
            today: DateTime(2026, 12, 7),
            dueDate: dueDate,
          );

          expect(task.availableOn, DateTime(2026, 12, 4));
          expect(task.occurrenceNumber, 1);
          expect(task.dueDate, DateTime(2026, 12, dueDate.day));
        }
        expect(list.tasks, hasLength(2));
      },
    );

    test(
      'later Weekly tasks use the list start date to determine their week',
      () {
        final list = formList(RepeatFrequency.weekly);
        final task = service.addTask(
          list: list,
          title: 'Clean kitchen',
          today: DateTime(2026, 12, 14),
          dueDate: DateTime(2026, 12, 17),
        );

        expect(task.availableOn, DateTime(2026, 12, 11));
        expect(task.occurrenceNumber, 2);
        expect(task.dueDate, DateTime(2026, 12, 17));
        expect(TaskStatusService().currentTasks(list, DateTime(2026, 12, 14)), [
          task,
        ]);
      },
    );

    for (final dueDate in [DateTime(2026, 12, 3), DateTime(2026, 12, 11)]) {
      test('Weekly rejects a deadline outside its period: ${dueDate.day}', () {
        final list = formList(RepeatFrequency.weekly);

        expect(
          () => service.addTask(
            list: list,
            title: 'Clean kitchen',
            today: DateTime(2026, 12, 4),
            dueDate: dueDate,
          ),
          throwsArgumentError,
        );
        expect(list.tasks, isEmpty);
        expect(list.history, isEmpty);
      });
    }

    test('None deadlines can be past or future calendar dates', () {
      final list = formList(RepeatFrequency.none);
      for (final dueDate in [
        DateTime(2026, 11, 1, 18),
        DateTime(2027, 1, 1, 12),
      ]) {
        final task = service.addTask(
          list: list,
          title: 'Optional deadline',
          today: DateTime(2026, 12, 4),
          dueDate: dueDate,
        );

        expect(
          task.dueDate,
          DateTime(dueDate.year, dueDate.month, dueDate.day),
        );
      }
    });

    test('tasks cannot be created before the list start date', () {
      final list = formList(RepeatFrequency.daily);

      expect(
        () => service.addTask(
          list: list,
          title: 'Exercise',
          today: DateTime(2026, 12, 3),
        ),
        throwsArgumentError,
      );
      expect(list.tasks, isEmpty);
    });

    test('invalid input does not roll over or alter existing occurrences', () {
      final list = formList(RepeatFrequency.daily);
      final original = service.addTask(
        list: list,
        title: 'Exercise',
        today: DateTime(2026, 12, 4),
      );

      expect(
        () => service.addTask(
          list: list,
          title: '',
          today: DateTime(2026, 12, 6),
        ),
        throwsArgumentError,
      );
      expect(list.tasks, [original]);
      expect(original.occurrenceNumber, 1);
      expect(original.successorScheduled, isFalse);
      expect(list.history, isEmpty);
    });
  });

  group('Task editing', () {
    test('None edits preserve identity, checkmarks and recorded history', () {
      final list = formList(RepeatFrequency.none);
      final task = service.addTask(
        list: list,
        title: 'Buy eggs',
        today: DateTime(2026, 12, 4),
      );
      RecurringTaskService().completeTask(
        list,
        task.id,
        DateTime(2026, 12, 4, 10),
      );
      final record = list.history.single;
      final originalId = task.id;

      final edited = service.editTask(
        list: list,
        taskId: task.id,
        title: '  Buy rice  ',
        description: '  Two bags  ',
        priority: 'High',
        today: DateTime(2026, 12, 4, 12),
        dueDate: DateTime(2026, 12, 6, 18),
      );

      expect(edited, same(task));
      expect(task.id, originalId);
      expect(task.title, 'Buy rice');
      expect(task.description, 'Two bags');
      expect(task.priority, 'High');
      expect(task.dueDate, DateTime(2026, 12, 6));
      expect(task.isCompleted, isTrue);
      expect(task.successorScheduled, isFalse);
      expect(list.history, [record]);
      expect(record.taskTitle, 'Buy eggs');
      expect(record.outcome, CompletionOutcome.noDueDate);
    });

    test('omitting optional fields clears a None description and due date', () {
      final list = formList(RepeatFrequency.none);
      final task = service.addTask(
        list: list,
        title: 'Buy eggs',
        description: 'A dozen',
        today: DateTime(2026, 12, 4),
        dueDate: DateTime(2026, 12, 5),
      );

      service.editTask(
        list: list,
        taskId: task.id,
        title: task.title,
        priority: task.priority,
        today: DateTime(2026, 12, 4),
      );

      expect(task.description, isNull);
      expect(task.dueDate, isNull);
    });

    for (final invalidName in [true, false]) {
      test(
        'invalid ${invalidName ? 'name' : 'priority'} leaves all saved details unchanged',
        () {
          final list = formList(RepeatFrequency.none);
          final task = service.addTask(
            list: list,
            title: 'Buy eggs',
            description: 'A dozen',
            priority: 'Low',
            today: DateTime(2026, 12, 4),
            dueDate: DateTime(2026, 12, 5),
          );

          expect(
            () => service.editTask(
              list: list,
              taskId: task.id,
              title: invalidName ? '  ' : 'New title',
              description: 'Changed description',
              priority: invalidName ? 'High' : 'Urgent',
              today: DateTime(2026, 12, 4),
              dueDate: DateTime(2026, 12, 6),
            ),
            throwsArgumentError,
          );
          expect(task.title, 'Buy eggs');
          expect(task.description, 'A dozen');
          expect(task.priority, 'Low');
          expect(task.dueDate, DateTime(2026, 12, 5));
          expect(task.isCompleted, isFalse);
          expect(list.history, isEmpty);
        },
      );
    }

    test('Daily edits keep their automatic deadline and period metadata', () {
      final list = formList(RepeatFrequency.daily);
      final task = service.addTask(
        list: list,
        title: 'Exercise',
        today: DateTime(2026, 12, 6),
      );
      service.editTask(
        list: list,
        taskId: task.id,
        title: 'Walk',
        priority: 'Low',
        today: DateTime(2026, 12, 6, 18),
      );

      expect(task.title, 'Walk');
      expect(task.dueDate, DateTime(2026, 12, 6));
      expect(task.availableOn, DateTime(2026, 12, 6));
      expect(task.occurrenceNumber, 3);
    });

    test('Daily edits reject a manually changed deadline', () {
      final list = formList(RepeatFrequency.daily);
      final task = service.addTask(
        list: list,
        title: 'Exercise',
        today: DateTime(2026, 12, 4),
      );

      expect(
        () => service.editTask(
          list: list,
          taskId: task.id,
          title: 'Changed',
          priority: 'High',
          today: DateTime(2026, 12, 4),
          dueDate: DateTime(2026, 12, 5),
        ),
        throwsArgumentError,
      );
      expect(task.title, 'Exercise');
      expect(task.dueDate, DateTime(2026, 12, 4));
    });

    test('Weekly edits can select an earlier date within the active week', () {
      final list = formList(RepeatFrequency.weekly);
      final task = service.addTask(
        list: list,
        title: 'Clean kitchen',
        today: DateTime(2026, 12, 4),
        dueDate: DateTime(2026, 12, 10),
      );

      service.editTask(
        list: list,
        taskId: task.id,
        title: 'Clean bathroom',
        priority: 'High',
        today: DateTime(2026, 12, 7),
        dueDate: DateTime(2026, 12, 4),
      );

      expect(task.title, 'Clean bathroom');
      expect(task.dueDate, DateTime(2026, 12, 4));
      expect(task.availableOn, DateTime(2026, 12, 4));
      expect(task.occurrenceNumber, 1);
      expect(
        TaskStatusService().isOverdue(task, DateTime(2026, 12, 7)),
        isTrue,
      );
    });

    for (final invalidDate in [
      null,
      DateTime(2026, 12, 3),
      DateTime(2026, 12, 11),
    ]) {
      test('invalid Weekly edit deadline $invalidDate preserves the task', () {
        final list = formList(RepeatFrequency.weekly);
        final task = service.addTask(
          list: list,
          title: 'Clean kitchen',
          today: DateTime(2026, 12, 4),
          dueDate: DateTime(2026, 12, 6),
        );

        expect(
          () => service.editTask(
            list: list,
            taskId: task.id,
            title: 'Changed',
            priority: 'High',
            today: DateTime(2026, 12, 4),
            dueDate: invalidDate,
          ),
          throwsArgumentError,
        );
        expect(task.title, 'Clean kitchen');
        expect(task.priority, 'Medium');
        expect(task.dueDate, DateTime(2026, 12, 6));
        expect(list.history, isEmpty);
      });
    }

    test('expired recurring tasks cannot be edited into the new period', () {
      final list = formList(RepeatFrequency.daily);
      final task = service.addTask(
        list: list,
        title: 'Exercise',
        today: DateTime(2026, 12, 4),
      );

      expect(
        () => service.editTask(
          list: list,
          taskId: task.id,
          title: 'Changed',
          priority: 'High',
          today: DateTime(2026, 12, 5),
        ),
        throwsStateError,
      );
      expect(task.title, 'Exercise');
      expect(task.occurrenceNumber, 1);
      expect(task.dueDate, DateTime(2026, 12, 4));
      expect(list.history, isEmpty);
    });

    test(
      'future successors cannot be edited before their availability date',
      () {
        final list = formList(RepeatFrequency.daily);
        final task = service.addTask(
          list: list,
          title: 'Exercise',
          today: DateTime(2026, 12, 4),
        );
        RecurringTaskService().completeTask(
          list,
          task.id,
          DateTime(2026, 12, 4, 10),
        );
        final successor = list.tasks.single;
        final history = list.history;

        expect(
          () => service.editTask(
            list: list,
            taskId: successor.id,
            title: 'Changed',
            priority: 'High',
            today: DateTime(2026, 12, 4, 12),
          ),
          throwsStateError,
        );
        expect(successor.title, 'Exercise');
        expect(successor.availableOn, DateTime(2026, 12, 5));
        expect(list.history, history);
      },
    );

    test('missing and foreign IDs do not change either list', () {
      final list = formList(RepeatFrequency.none);
      final other = formList(RepeatFrequency.none);
      final foreignTask = service.addTask(
        list: other,
        title: 'Study',
        today: DateTime(2026, 12, 4),
      );

      for (final taskId in ['missing', foreignTask.id]) {
        expect(
          () => service.editTask(
            list: list,
            taskId: taskId,
            title: 'Changed',
            priority: 'High',
            today: DateTime(2026, 12, 4),
          ),
          throwsArgumentError,
        );
      }
      expect(list.tasks, isEmpty);
      expect(other.tasks, [foreignTask]);
      expect(foreignTask.title, 'Study');
    });

    test(
      'edited Weekly details carry into completion history and successors',
      () {
        final list = formList(RepeatFrequency.weekly);
        final task = service.addTask(
          list: list,
          title: 'Clean kitchen',
          today: DateTime(2026, 12, 4),
          dueDate: DateTime(2026, 12, 6),
        );
        service.editTask(
          list: list,
          taskId: task.id,
          title: 'Clean bathroom',
          description: 'Scrub tiles',
          priority: 'High',
          today: DateTime(2026, 12, 5),
          dueDate: DateTime(2026, 12, 7),
        );
        final recurring = RecurringTaskService();
        recurring.completeTask(list, task.id, DateTime(2026, 12, 7, 18));

        expect(list.history.single.taskTitle, 'Clean bathroom');
        expect(list.history.single.outcome, CompletionOutcome.onTime);
        final successor = list.tasks.single;
        expect(successor.title, 'Clean bathroom');
        expect(successor.description, 'Scrub tiles');
        expect(successor.priority, 'High');
        expect(successor.availableOn, DateTime(2026, 12, 11));
        expect(successor.dueDate, DateTime(2026, 12, 14));
        expect(
          TaskStatusService().calculateProgress(list, DateTime(2026, 12, 7)),
          100,
        );

        expect(
          () => service.editTask(
            list: list,
            taskId: task.id,
            title: 'Changed',
            priority: 'Low',
            today: DateTime(2026, 12, 7),
            dueDate: DateTime(2026, 12, 7),
          ),
          throwsArgumentError,
        );
        recurring.refreshPeriod(list, DateTime(2026, 12, 11));
        expect(TaskStatusService().currentTasks(list, DateTime(2026, 12, 11)), [
          successor,
        ]);
        expect(
          TaskStatusService().calculateProgress(list, DateTime(2026, 12, 11)),
          0,
        );
      },
    );
  });

  group('Task deletion', () {
    late TaskList shopping;

    setUp(() {
      shopping = service.createList(
        lists: lists,
        name: 'Shopping',
        frequency: RepeatFrequency.none,
      );
      shopping.addTask(Task(id: 'task-1', title: 'Buy eggs'));
      shopping.addTask(Task(id: 'task-2', title: 'Buy rice'));

      for (final task in shopping.tasks) {
        shopping.recordOutcome(
          CompletionRecord(
            taskId: task.id,
            taskTitle: task.title,
            recordedAt: DateTime(2026, 12, 4, 10),
            frequencyAtRecording: RepeatFrequency.none,
            outcome: CompletionOutcome.noDueDate,
          ),
        );
      }
    });

    test('canceling preserves tasks and history', () {
      service.deleteTask(list: shopping, taskId: 'task-1', confirmed: false);

      expect(shopping.tasks, hasLength(2));
      expect(shopping.history, hasLength(2));
    });

    test('confirmation removes only the selected task and its history', () {
      service.deleteTask(list: shopping, taskId: 'task-1', confirmed: true);

      expect(shopping.tasks, hasLength(1));
      expect(shopping.tasks.single.id, 'task-2');
      expect(shopping.history, hasLength(1));
      expect(shopping.history.single.taskId, 'task-2');
    });

    test('a nonexistent task is rejected without changing data', () {
      expect(
        () => service.deleteTask(
          list: shopping,
          taskId: 'missing-task',
          confirmed: true,
        ),
        throwsArgumentError,
      );

      expect(shopping.tasks, hasLength(2));
      expect(shopping.history, hasLength(2));
    });

    test('a task from another list cannot be deleted', () {
      final work = service.createList(
        lists: lists,
        name: 'Work',
        frequency: RepeatFrequency.none,
      );
      work.addTask(Task(id: 'work-task', title: 'Send report'));

      expect(
        () => service.deleteTask(
          list: shopping,
          taskId: 'work-task',
          confirmed: true,
        ),
        throwsArgumentError,
      );

      expect(shopping.tasks, hasLength(2));
      expect(shopping.history, hasLength(2));
      expect(work.tasks.single.id, 'work-task');
    });
  });
}
