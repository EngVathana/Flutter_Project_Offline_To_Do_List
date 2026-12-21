import 'package:flutter_test/flutter_test.dart';
import 'package:offlinetodolist/model/completion_outcome.dart';
import 'package:offlinetodolist/model/repeat_frequency.dart';
import 'package:offlinetodolist/model/repeat_rule.dart';
import 'package:offlinetodolist/model/task.dart';
import 'package:offlinetodolist/model/task_list.dart';
import 'package:offlinetodolist/service/recurring_task_service.dart';

void main() {
  late RecurringTaskService service;
  late TaskList list;

  setUp(() {
    service = RecurringTaskService();
    list = _routine();
  });

  group('Checkbox actions', () {
    test('None check and uncheck preserve history while updating progress', () {
      list = _checklist();
      final task = list.tasks.single;
      service.setTaskCompleted(list, task.id, true, DateTime(2026, 12, 4, 10));
      final record = list.history.single;
      expect(task.isCompleted, isTrue);
      service.setTaskCompleted(list, task.id, false, DateTime(2026, 12, 4, 11));
      service.setTaskCompleted(list, task.id, false, DateTime(2026, 12, 4, 12));
      expect(task.isCompleted, isFalse);
      expect(list.history, [record]);
      service.setTaskCompleted(list, task.id, true, DateTime(2026, 12, 4, 13));
      expect(task.isCompleted, isTrue);
      expect(list.history, hasLength(1));
      expect(list.history.single.recordedAt, DateTime(2026, 12, 4, 13));
    });

    test(
      'recurring checkbox completion archives and schedules one successor',
      () {
        service.setTaskCompleted(
          list,
          'task-1',
          true,
          DateTime(2026, 12, 4, 10),
        );
        final successor = list.tasks.single;
        expect(list.history, hasLength(1));
        expect(successor.occurrenceNumber, 2);
        expect(
          () => service.setTaskCompleted(
            list,
            successor.id,
            false,
            DateTime(2026, 12, 4),
          ),
          throwsArgumentError,
        );
        expect(list.tasks, [successor]);
      },
    );

    test('unchecking a missing None task preserves existing tasks', () {
      list = _checklist();
      expect(
        () => service.setTaskCompleted(
          list,
          'missing',
          false,
          DateTime(2026, 12, 4),
        ),
        throwsArgumentError,
      );
      expect(list.tasks, hasLength(1));
      expect(list.history, isEmpty);
    });
  });

  group('Next period date', () {
    test('Daily advances one calendar day across a month boundary', () {
      expect(
        service.calculateNextDate(
          const RepeatRule(RepeatFrequency.daily),
          DateTime(2026, 12, 31, 23, 59),
        ),
        DateTime(2027, 1, 1),
      );
    });

    test('Weekly advances seven calendar days across a year boundary', () {
      expect(
        service.calculateNextDate(
          const RepeatRule(RepeatFrequency.weekly),
          DateTime(2026, 12, 28, 18),
        ),
        DateTime(2027, 1, 4),
      );
    });

    test('None has no next period', () {
      expect(
        () => service.calculateNextDate(
          const RepeatRule(RepeatFrequency.none),
          DateTime(2026, 12, 4),
        ),
        throwsArgumentError,
      );
    });
  });

  group('Complete tasks', () {
    test('Daily completion archives the occurrence and schedules tomorrow', () {
      final original = list.tasks.single;
      final completedAt = DateTime(2026, 12, 4, 23, 59);

      service.completeTask(list, original.id, completedAt);

      expect(list.history, hasLength(1));
      final record = list.history.single;
      expect(record.taskId, original.id);
      expect(record.taskTitle, 'Exercise');
      expect(record.recordedAt, completedAt);
      expect(record.frequencyAtRecording, RepeatFrequency.daily);
      expect(record.occurrenceNumber, 1);
      expect(record.outcome, CompletionOutcome.onTime);
      expect(original.isCompleted, isTrue);
      expect(original.successorScheduled, isTrue);

      expect(list.tasks, hasLength(1));
      final next = list.tasks.single;
      expect(next.id, isNot(original.id));
      expect(next.title, original.title);
      expect(next.description, original.description);
      expect(next.priority, original.priority);
      expect(next.availableOn, DateTime(2026, 12, 5));
      expect(next.dueDate, DateTime(2026, 12, 5));
      expect(next.occurrenceNumber, 2);
      expect(next.isCompleted, isFalse);
      expect(next.successorScheduled, isFalse);
    });

    test('retrying an archived ID cannot create a second successor', () {
      service.completeTask(list, 'task-1', DateTime(2026, 12, 4, 10));
      final next = list.tasks.single;
      final record = list.history.single;

      expect(
        () => service.completeTask(list, 'task-1', DateTime(2026, 12, 4, 11)),
        throwsArgumentError,
      );
      expect(list.tasks, [next]);
      expect(list.history, [record]);
    });

    test('a future occurrence cannot be completed', () {
      final original = list.tasks.single;

      expect(
        () => service.completeTask(list, original.id, DateTime(2026, 12, 3)),
        throwsStateError,
      );
      expect(list.tasks, [original]);
      expect(original.isCompleted, isFalse);
      expect(original.successorScheduled, isFalse);
      expect(list.history, isEmpty);
    });

    test('an expired Daily occurrence cannot be completed before refresh', () {
      final original = list.tasks.single;

      expect(
        () => service.completeTask(list, original.id, DateTime(2026, 12, 5)),
        throwsStateError,
      );
      expect(list.tasks, [original]);
      expect(original.isCompleted, isFalse);
      expect(list.history, isEmpty);
    });

    test('a task belonging to another list is rejected', () {
      final other = _routine();
      other.addTask(Task(id: 'foreign-task', title: 'Study'));

      expect(
        () => service.completeTask(list, 'foreign-task', DateTime(2026, 12, 4)),
        throwsArgumentError,
      );
      expect(list.tasks.single.id, 'task-1');
      expect(list.history, isEmpty);
      expect(other.tasks.last.isCompleted, isFalse);
    });

    test('a recurring task with missing schedule details is rejected', () {
      final invalid = Task(id: 'invalid', title: 'Missing dates');
      list.addTask(invalid);

      expect(
        () => service.completeTask(list, invalid.id, DateTime(2026, 12, 4)),
        throwsArgumentError,
      );
      expect(list.tasks, hasLength(2));
      expect(invalid.isCompleted, isFalse);
      expect(list.history, isEmpty);
    });

    test('Weekly completion may be late while its week is still active', () {
      list = _routine(
        frequency: RepeatFrequency.weekly,
        dueDate: DateTime(2026, 12, 6),
      );

      service.completeTask(list, 'task-1', DateTime(2026, 12, 7, 10));

      expect(list.history.single.outcome, CompletionOutcome.late);
      expect(list.history.single.occurrenceNumber, 1);
      expect(list.tasks.single.availableOn, DateTime(2026, 12, 11));
      expect(list.tasks.single.dueDate, DateTime(2026, 12, 13));
      expect(list.tasks.single.occurrenceNumber, 2);
    });

    test('Weekly completion is allowed through the last day of its period', () {
      list = _routine(
        frequency: RepeatFrequency.weekly,
        dueDate: DateTime(2026, 12, 10),
      );

      service.completeTask(list, 'task-1', DateTime(2026, 12, 10, 23, 59));

      expect(list.history.single.outcome, CompletionOutcome.onTime);
      expect(list.tasks.single.availableOn, DateTime(2026, 12, 11));
    });

    test('Weekly completion is rejected at the next period boundary', () {
      list = _routine(frequency: RepeatFrequency.weekly);

      expect(
        () => service.completeTask(list, 'task-1', DateTime(2026, 12, 11)),
        throwsStateError,
      );
      expect(list.tasks.single.isCompleted, isFalse);
      expect(list.history, isEmpty);
    });

    test('None completion keeps the checkmark and records no due date', () {
      list = _checklist();
      final task = list.tasks.single;

      service.completeTask(list, task.id, DateTime(2026, 12, 4, 10));

      expect(list.tasks, [task]);
      expect(task.isCompleted, isTrue);
      expect(task.successorScheduled, isFalse);
      expect(list.history.single.outcome, CompletionOutcome.noDueDate);
      expect(list.history.single.occurrenceNumber, isNull);
      expect(list.history.single.periodLabel(), isEmpty);
    });

    test('None tasks can be completed after their optional due date', () {
      list = _checklist(dueDate: DateTime(2026, 12, 3));

      service.completeTask(list, 'task-1', DateTime(2026, 12, 4));

      expect(list.tasks.single.isCompleted, isTrue);
      expect(list.history.single.outcome, CompletionOutcome.late);
    });

    test('a checked None task cannot be completed again without a reset', () {
      list = _checklist();
      service.completeTask(list, 'task-1', DateTime(2026, 12, 4, 10));
      final record = list.history.single;

      expect(
        () => service.completeTask(list, 'task-1', DateTime(2026, 12, 4, 11)),
        throwsStateError,
      );
      expect(list.history, [record]);
      expect(list.tasks, hasLength(1));
    });
  });

  group('Refresh periods', () {
    test('Daily rollover archives a missed day and creates a pending task', () {
      final oldTask = list.tasks.single;
      final refreshedAt = DateTime(2026, 12, 5, 8);

      service.refreshPeriod(list, refreshedAt);

      expect(list.history.single.taskId, oldTask.id);
      expect(list.history.single.outcome, CompletionOutcome.notCompleted);
      expect(list.history.single.occurrenceNumber, 1);
      expect(list.history.single.recordedAt, refreshedAt);
      expect(list.tasks.single.id, isNot(oldTask.id));
      expect(list.tasks.single.availableOn, DateTime(2026, 12, 5));
      expect(list.tasks.single.dueDate, DateTime(2026, 12, 5));
      expect(list.tasks.single.occurrenceNumber, 2);
      expect(list.tasks.single.isCompleted, isFalse);
    });

    test('repeating refresh on the same date creates no duplicates', () {
      service.refreshPeriod(list, DateTime(2026, 12, 5, 8));
      final next = list.tasks.single;
      final record = list.history.single;

      service.refreshPeriod(list, DateTime(2026, 12, 5, 23, 59));

      expect(list.tasks, [next]);
      expect(list.history, [record]);
    });

    test('an overdue Weekly task remains active until the week ends', () {
      list = _routine(
        frequency: RepeatFrequency.weekly,
        dueDate: DateTime(2026, 12, 5),
      );
      final original = list.tasks.single;

      service.refreshPeriod(list, DateTime(2026, 12, 10, 23, 59));

      expect(list.tasks, [original]);
      expect(list.history, isEmpty);
    });

    test('Weekly rollover keeps the deadline offset within the new week', () {
      list = _routine(
        frequency: RepeatFrequency.weekly,
        dueDate: DateTime(2026, 12, 6),
      );

      service.refreshPeriod(list, DateTime(2026, 12, 11));

      expect(list.history.single.outcome, CompletionOutcome.notCompleted);
      expect(list.history.single.frequencyAtRecording, RepeatFrequency.weekly);
      expect(list.history.single.occurrenceNumber, 1);
      expect(list.tasks.single.availableOn, DateTime(2026, 12, 11));
      expect(list.tasks.single.dueDate, DateTime(2026, 12, 13));
      expect(list.tasks.single.occurrenceNumber, 2);
    });

    test('several skipped days retain each missed occurrence', () {
      service.refreshPeriod(list, DateTime(2026, 12, 7));

      expect(list.tasks, hasLength(1));
      expect(list.tasks.single.availableOn, DateTime(2026, 12, 7));
      expect(list.tasks.single.occurrenceNumber, 4);
      expect(list.history, hasLength(3));
      expect(list.history.map((record) => record.occurrenceNumber), [1, 2, 3]);
      expect(list.history.map((record) => record.taskId).toSet(), hasLength(3));
      expect(
        list.history.every(
          (record) => record.outcome == CompletionOutcome.notCompleted,
        ),
        isTrue,
      );

      service.refreshPeriod(list, DateTime(2026, 12, 7, 12));
      expect(list.tasks, hasLength(1));
      expect(list.history, hasLength(3));
    });

    test(
      'refresh preserves completion history while archiving later misses',
      () {
        service.completeTask(list, 'task-1', DateTime(2026, 12, 4, 10));
        final completedRecord = list.history.single;

        service.refreshPeriod(list, DateTime(2026, 12, 6));

        expect(list.history, hasLength(2));
        expect(list.history.first, same(completedRecord));
        expect(list.history.first.outcome, CompletionOutcome.onTime);
        expect(list.history.last.outcome, CompletionOutcome.notCompleted);
        expect(list.history.last.occurrenceNumber, 2);
        expect(list.tasks.single.occurrenceNumber, 3);
        expect(list.tasks.single.availableOn, DateTime(2026, 12, 6));
      },
    );

    test('a scheduled successor is unchanged before its availability date', () {
      service.completeTask(list, 'task-1', DateTime(2026, 12, 4, 10));
      final next = list.tasks.single;

      service.refreshPeriod(list, DateTime(2026, 12, 4, 18));

      expect(list.tasks, [next]);
      expect(list.history, hasLength(1));
      expect(next.availableOn, DateTime(2026, 12, 5));
      expect(
        () => service.completeTask(list, next.id, DateTime(2026, 12, 4, 18)),
        throwsStateError,
      );
    });

    test('None lists do not roll over when an optional deadline passes', () {
      list = _checklist(dueDate: DateTime(2026, 12, 3));
      final task = list.tasks.single;

      service.refreshPeriod(list, DateTime(2027, 1, 1));

      expect(list.tasks, [task]);
      expect(task.dueDate, DateTime(2026, 12, 3));
      expect(task.isCompleted, isFalse);
      expect(list.history, isEmpty);
    });

    test('invalid schedule data prevents partial rollover of other tasks', () {
      final original = list.tasks.single;
      list.addTask(
        Task(
          id: 'invalid',
          title: 'Invalid deadline',
          availableOn: DateTime(2026, 12, 4),
          dueDate: DateTime(2026, 12, 5),
          occurrenceNumber: 1,
        ),
      );

      expect(
        () => service.refreshPeriod(list, DateTime(2026, 12, 6)),
        throwsArgumentError,
      );
      expect(list.tasks, hasLength(2));
      expect(list.tasks.first, same(original));
      expect(original.successorScheduled, isFalse);
      expect(list.history, isEmpty);
    });
  });

  group('Reset a checklist', () {
    test(
      'reset clears checkmarks while preserving tasks, dates and history',
      () {
        list = _checklist(dueDate: DateTime(2026, 12, 4));
        service.completeTask(list, 'task-1', DateTime(2026, 12, 4, 10));
        final task = list.tasks.single;
        final record = list.history.single;

        service.resetChecklist(list);
        service.resetChecklist(list);

        expect(list.tasks, [task]);
        expect(task.isCompleted, isFalse);
        expect(task.title, 'Buy eggs');
        expect(task.dueDate, DateTime(2026, 12, 4));
        expect(list.history, [record]);
      },
    );

    test('recurring lists reject manual reset without changing data', () {
      service.completeTask(list, 'task-1', DateTime(2026, 12, 4, 10));
      final next = list.tasks.single;
      final record = list.history.single;

      expect(() => service.resetChecklist(list), throwsArgumentError);
      expect(list.tasks, [next]);
      expect(list.history, [record]);
    });
  });
}

TaskList _routine({
  RepeatFrequency frequency = RepeatFrequency.daily,
  DateTime? dueDate,
}) {
  return TaskList(
    id: 'routine',
    name: 'Workout',
    repeatRule: RepeatRule(frequency),
    tasks: [
      Task(
        id: 'task-1',
        title: 'Exercise',
        description: 'Walk for 30 minutes',
        priority: 'High',
        availableOn: DateTime(2026, 12, 4),
        dueDate: dueDate ?? DateTime(2026, 12, 4),
        occurrenceNumber: 1,
      ),
    ],
  );
}

TaskList _checklist({DateTime? dueDate}) {
  return TaskList(
    id: 'checklist',
    name: 'Shopping',
    repeatRule: const RepeatRule(RepeatFrequency.none),
    tasks: [Task(id: 'task-1', title: 'Buy eggs', dueDate: dueDate)],
  );
}
