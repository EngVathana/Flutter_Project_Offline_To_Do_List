import 'package:flutter_test/flutter_test.dart';
import 'package:offlinetodolist/model/completion_outcome.dart';
import 'package:offlinetodolist/model/completion_record.dart';
import 'package:offlinetodolist/model/repeat_frequency.dart';
import 'package:offlinetodolist/model/repeat_rule.dart';
import 'package:offlinetodolist/model/task.dart';
import 'package:offlinetodolist/model/task_list.dart';
import 'package:offlinetodolist/service/recurring_task_service.dart';
import 'package:offlinetodolist/service/task_status_service.dart';

void main() {
  late TaskStatusService service;

  setUp(() {
    service = TaskStatusService();
  });

  group('Overdue tasks', () {
    test('a pending task due yesterday is overdue', () {
      final task = Task(
        id: 'task-1',
        title: 'Buy eggs',
        dueDate: DateTime(2026, 12, 3),
      );

      expect(service.isOverdue(task, DateTime(2026, 12, 4)), isTrue);
    });

    test('a task due today is not overdue even at the end of the day', () {
      final task = Task(
        id: 'task-1',
        title: 'Buy eggs',
        dueDate: DateTime(2026, 12, 4),
      );

      expect(
        service.isOverdue(task, DateTime(2026, 12, 4, 23, 59, 59)),
        isFalse,
      );
    });

    test('a task due tomorrow is not overdue', () {
      final task = Task(
        id: 'task-1',
        title: 'Buy eggs',
        dueDate: DateTime(2026, 12, 5),
      );

      expect(service.isOverdue(task, DateTime(2026, 12, 4)), isFalse);
    });

    test('a task without a due date is not overdue', () {
      final task = Task(id: 'task-1', title: 'Buy eggs');

      expect(service.isOverdue(task, DateTime(2026, 12, 4)), isFalse);
    });

    test('a completed task is not overdue after its deadline', () {
      final task = Task(
        id: 'task-1',
        title: 'Buy eggs',
        dueDate: DateTime(2026, 12, 3),
        isCompleted: true,
      );

      expect(service.isOverdue(task, DateTime(2026, 12, 4)), isFalse);
    });

    test('checking overdue status leaves the task unchanged', () {
      final task = Task(
        id: 'task-1',
        title: 'Buy eggs',
        description: 'A dozen',
        priority: 'High',
        dueDate: DateTime(2026, 12, 3),
      );

      service.isOverdue(task, DateTime(2026, 12, 4));

      expect(task.title, 'Buy eggs');
      expect(task.description, 'A dozen');
      expect(task.priority, 'High');
      expect(task.dueDate, DateTime(2026, 12, 3));
      expect(task.isCompleted, isFalse);
      expect(task.successorScheduled, isFalse);
    });
  });

  group('Completion outcomes', () {
    test('completion before the due date is on time', () {
      expect(
        service.classifyCompletion(
          DateTime(2026, 12, 4),
          DateTime(2026, 12, 3, 18),
        ),
        CompletionOutcome.onTime,
      );
    });

    test('completion late on the due day is still on time', () {
      expect(
        service.classifyCompletion(
          DateTime(2026, 12, 4),
          DateTime(2026, 12, 4, 23, 59, 59),
        ),
        CompletionOutcome.onTime,
      );
    });

    test('completion at midnight after the due day is late', () {
      expect(
        service.classifyCompletion(
          DateTime(2026, 12, 31, 23, 59),
          DateTime(2027, 1, 1),
        ),
        CompletionOutcome.late,
      );
    });

    test('completion without a deadline has no due date', () {
      expect(
        service.classifyCompletion(null, DateTime(2026, 12, 4, 10)),
        CompletionOutcome.noDueDate,
      );
    });
  });

  group('Mockup filters', () {
    test(
      'None supports All, Pending and Completed without changing progress',
      () {
        final list = _progressList(
          frequency: RepeatFrequency.none,
          taskCount: 2,
        );
        list.tasks.first.markCompleted();
        final today = DateTime(2026, 12, 4);
        expect(service.filterTasks(list, today), list.tasks);
        expect(
          service.filterTasks(list, today, filter: TaskStatusFilter.pending),
          [list.tasks.last],
        );
        expect(
          service.filterTasks(list, today, filter: TaskStatusFilter.completed),
          [list.tasks.first],
        );
        expect(service.calculateProgress(list, today), 50);
        expect(
          () => service.filterTasks(list, today).clear(),
          throwsUnsupportedError,
        );
      },
    );

    test('an unmatched task filter returns an empty result', () {
      final list = _progressList(frequency: RepeatFrequency.none);
      expect(
        service.filterTasks(
          list,
          DateTime(2026, 12, 4),
          filter: TaskStatusFilter.completed,
        ),
        isEmpty,
      );
    });

    test(
      'recurring lists show current tasks and reject status-only filters',
      () {
        final list = _progressList();
        final today = DateTime(2026, 12, 4);
        expect(service.filterTasks(list, today), list.tasks);
        expect(
          () => service.filterTasks(
            list,
            today,
            filter: TaskStatusFilter.pending,
          ),
          throwsArgumentError,
        );
        expect(
          () => service.filterTasks(
            list,
            today,
            filter: TaskStatusFilter.completed,
          ),
          throwsArgumentError,
        );
      },
    );

    test('History shows lists with recorded outcomes only', () {
      final empty = _progressList(taskCount: 0);
      final recorded = _progressList(taskCount: 0);
      recorded.recordOutcome(_progressRecord('recorded'));
      expect(service.listsWithHistory([empty, recorded]), [recorded]);
      expect(service.listsWithHistory([empty]), isEmpty);
      expect(recorded.history, hasLength(1));
    });
  });

  group('Current period', () {
    test('None lists have no period number', () {
      final list = _progressList(frequency: RepeatFrequency.none);

      expect(service.currentPeriod(list, DateTime(2026, 12, 4)), isNull);
      expect(service.currentPeriod(list, DateTime(2027, 1, 1)), isNull);
    });

    test('Daily numbering changes at midnight across a year boundary', () {
      final list = TaskList(
        id: 'daily',
        name: 'Daily',
        repeatRule: const RepeatRule(RepeatFrequency.daily),
        createdOn: DateTime(2026, 12, 31, 18),
      );

      expect(service.currentPeriod(list, DateTime(2026, 12, 31, 23, 59)), 1);
      expect(service.currentPeriod(list, DateTime(2027, 1, 1)), 2);
      expect(service.currentPeriod(list, DateTime(2027, 1, 3)), 4);
    });

    test('Weekly numbering changes only after seven calendar days', () {
      final list = _progressList(frequency: RepeatFrequency.weekly);

      expect(service.currentPeriod(list, DateTime(2026, 12, 4)), 1);
      expect(service.currentPeriod(list, DateTime(2026, 12, 10, 23, 59)), 1);
      expect(service.currentPeriod(list, DateTime(2026, 12, 11)), 2);
      expect(service.currentPeriod(list, DateTime(2026, 12, 18)), 3);
    });

    test('removing the final task does not restart period numbering', () {
      final list = _progressList();
      list.removeTask('task-1');

      expect(service.currentPeriod(list, DateTime(2026, 12, 6)), 3);
      expect(service.calculateProgress(list, DateTime(2026, 12, 6)), 0);
    });

    test('dates before creation have no active tasks or progress', () {
      final list = _progressList();
      final previousDay = DateTime(2026, 12, 3);

      expect(service.currentPeriod(list, previousDay), 1);
      expect(service.currentTasks(list, previousDay), isEmpty);
      expect(service.progressCounts(list, previousDay), (
        completedCount: 0,
        totalCount: 0,
      ));
      expect(service.calculateProgress(list, previousDay), 0);
    });
  });

  group('Current tasks', () {
    test('recurring views exclude expired and future occurrences', () {
      final list = _progressList(period: 2);
      final current = list.tasks.single;
      list.addTask(
        Task(
          id: 'expired',
          title: 'Old occurrence',
          availableOn: DateTime(2026, 12, 4),
          dueDate: DateTime(2026, 12, 4),
          occurrenceNumber: 1,
        ),
      );
      list.addTask(
        Task(
          id: 'future',
          title: 'Future occurrence',
          availableOn: DateTime(2026, 12, 6),
          dueDate: DateTime(2026, 12, 6),
          occurrenceNumber: 3,
        ),
      );

      final visible = service.currentTasks(list, DateTime(2026, 12, 5, 23, 59));

      expect(visible, [current]);
      expect(() => visible.clear(), throwsUnsupportedError);
      expect(list.tasks, hasLength(3));
      expect(list.history, isEmpty);
    });

    test('None views include both checked and pending tasks', () {
      final list = _progressList(frequency: RepeatFrequency.none, taskCount: 2);
      list.tasks.first.markCompleted();

      final visible = service.currentTasks(list, DateTime(2026, 12, 4));

      expect(visible, list.tasks);
      expect(visible.first.isCompleted, isTrue);
      expect(visible.last.isCompleted, isFalse);
      expect(() => visible.clear(), throwsUnsupportedError);
    });
  });

  group('Progress', () {
    test('empty checklists and recurring periods return zero', () {
      for (final frequency in RepeatFrequency.values) {
        final list = _progressList(frequency: frequency, taskCount: 0);

        expect(service.progressCounts(list, DateTime(2026, 12, 4)), (
          completedCount: 0,
          totalCount: 0,
        ));
        expect(service.calculateProgress(list, DateTime(2026, 12, 4)), 0);
      }
    });

    test(
      'None progress uses checkmarks and ignores retained history after reset',
      () {
        final list = _progressList(
          frequency: RepeatFrequency.none,
          taskCount: 2,
        );
        final recurring = RecurringTaskService();
        final today = DateTime(2026, 12, 4, 10);
        recurring.completeTask(list, 'task-1', today);

        expect(service.progressCounts(list, today), (
          completedCount: 1,
          totalCount: 2,
        ));
        expect(service.calculateProgress(list, today), 50);

        recurring.resetChecklist(list);

        expect(list.history, hasLength(1));
        expect(service.progressCounts(list, today), (
          completedCount: 0,
          totalCount: 2,
        ));
        expect(service.calculateProgress(list, today), 0);
      },
    );

    test(
      'Daily archived completions count until rollover then progress resets',
      () {
        final list = _progressList(taskCount: 3);
        final recurring = RecurringTaskService();
        final today = DateTime(2026, 12, 4, 10);
        recurring.completeTask(list, 'task-1', today);
        recurring.completeTask(list, 'task-2', today);

        expect(service.currentTasks(list, today).single.id, 'task-3');
        expect(service.progressCounts(list, today), (
          completedCount: 2,
          totalCount: 3,
        ));
        expect(
          service.calculateProgress(list, today),
          closeTo(200 / 3, 0.0001),
        );

        recurring.completeTask(list, 'task-3', today);

        expect(service.currentTasks(list, today), isEmpty);
        expect(service.progressCounts(list, today), (
          completedCount: 3,
          totalCount: 3,
        ));
        expect(
          service.calculateProgress(list, DateTime(2026, 12, 4, 23, 59)),
          100,
        );

        recurring.refreshPeriod(list, DateTime(2026, 12, 5));

        expect(service.currentPeriod(list, DateTime(2026, 12, 5)), 2);
        expect(service.progressCounts(list, DateTime(2026, 12, 5)), (
          completedCount: 0,
          totalCount: 3,
        ));
        expect(service.calculateProgress(list, DateTime(2026, 12, 5)), 0);
        expect(list.history, hasLength(3));
      },
    );

    test('Weekly late completions count only toward their original week', () {
      final list = _progressList(
        frequency: RepeatFrequency.weekly,
        taskCount: 2,
      );
      final recurring = RecurringTaskService();
      recurring.completeTask(list, 'task-1', DateTime(2026, 12, 7, 10));

      expect(list.history.single.outcome, CompletionOutcome.late);
      expect(
        service.calculateProgress(list, DateTime(2026, 12, 10, 23, 59)),
        50,
      );

      recurring.refreshPeriod(list, DateTime(2026, 12, 11));

      expect(service.progressCounts(list, DateTime(2026, 12, 11)), (
        completedCount: 0,
        totalCount: 2,
      ));
      expect(service.calculateProgress(list, DateTime(2026, 12, 11)), 0);
      expect(list.history, hasLength(2));
      expect(list.history.last.outcome, CompletionOutcome.notCompleted);
    });

    test('an occurrence present in both tasks and history is counted once', () {
      final list = _progressList(taskCount: 2);
      list.tasks.first.markCompleted();
      list.recordOutcome(_progressRecord('task-1'));

      expect(service.progressCounts(list, DateTime(2026, 12, 4, 12)), (
        completedCount: 1,
        totalCount: 2,
      ));
      expect(service.calculateProgress(list, DateTime(2026, 12, 4, 12)), 50);
    });

    test('old periods, wrong schedules, future dates and unset outcomes are ignored', () {
      final list = _progressList(period: 2);
      list.recordOutcome(_progressRecord('old', period: 1));
      list.recordOutcome(_progressRecord('future-period', period: 3));
      list.recordOutcome(
        _progressRecord(
          'wrong-frequency',
          period: 2,
          frequency: RepeatFrequency.weekly,
        ),
      );
      list.recordOutcome(
        _progressRecord('unset-outcome', period: 2, outcome: null),
      );
      list.recordOutcome(
        _progressRecord(
          'future-recording',
          period: 2,
          recordedAt: DateTime(2026, 12, 6),
        ),
      );
      list.recordOutcome(_progressRecord('completed', period: 2));

      expect(service.progressCounts(list, DateTime(2026, 12, 5, 12)), (
        completedCount: 1,
        totalCount: 2,
      ));
      expect(service.calculateProgress(list, DateTime(2026, 12, 5, 12)), 50);
    });

    test(
      'Not completed outcomes contribute to the total but not completions',
      () {
        final list = _progressList(taskCount: 0);
        list.recordOutcome(_progressRecord('finished'));
        list.recordOutcome(
          _progressRecord('missed', outcome: CompletionOutcome.notCompleted),
        );

        expect(service.progressCounts(list, DateTime(2026, 12, 4, 12)), (
          completedCount: 1,
          totalCount: 2,
        ));
        expect(service.calculateProgress(list, DateTime(2026, 12, 4, 12)), 50);
      },
    );

    test('skipped periods do not inflate the current progress total', () {
      final list = _progressList(taskCount: 2);
      final recurring = RecurringTaskService();

      recurring.refreshPeriod(list, DateTime(2026, 12, 7));

      expect(list.history, hasLength(6));
      expect(service.currentPeriod(list, DateTime(2026, 12, 7)), 4);
      expect(service.progressCounts(list, DateTime(2026, 12, 7)), (
        completedCount: 0,
        totalCount: 2,
      ));
      expect(service.calculateProgress(list, DateTime(2026, 12, 7)), 0);
    });

    test('calculations leave tasks, history and schedule unchanged', () {
      final list = _progressList(taskCount: 2);
      final recurring = RecurringTaskService();
      final today = DateTime(2026, 12, 4, 12);
      recurring.completeTask(list, 'task-1', today);
      final tasks = list.tasks;
      final history = list.history;
      final start = list.createdOn;

      service.currentPeriod(list, today);
      service.currentTasks(list, today);
      service.progressCounts(list, today);
      service.calculateProgress(list, today);
      service.calculateProgress(list, DateTime(2026, 12, 8));

      expect(list.createdOn, start);
      expect(list.tasks, tasks);
      expect(list.history, history);
      expect(list.tasks.every((task) => !task.isCompleted), isTrue);
      expect(list.tasks.every((task) => !task.successorScheduled), isTrue);
      expect(list.history.single.outcome, CompletionOutcome.onTime);
    });
  });
}

TaskList _progressList({
  RepeatFrequency frequency = RepeatFrequency.daily,
  int taskCount = 1,
  int period = 1,
}) {
  final recurring = frequency != RepeatFrequency.none;
  final interval = frequency == RepeatFrequency.weekly ? 7 : 1;
  final availableOn = DateTime(2026, 12, 4 + (period - 1) * interval);
  return TaskList(
    id: 'progress-list',
    name: 'Progress',
    repeatRule: RepeatRule(frequency),
    createdOn: DateTime(2026, 12, 4),
    tasks: List.generate(
      taskCount,
      (index) => Task(
        id: 'task-${index + 1}',
        title: 'Task ${index + 1}',
        availableOn: recurring ? availableOn : null,
        occurrenceNumber: recurring ? period : null,
        dueDate: recurring
            ? DateTime(
                availableOn.year,
                availableOn.month,
                availableOn.day + (frequency == RepeatFrequency.weekly ? 2 : 0),
              )
            : null,
      ),
    ),
  );
}

CompletionRecord _progressRecord(
  String taskId, {
  int period = 1,
  RepeatFrequency frequency = RepeatFrequency.daily,
  CompletionOutcome? outcome = CompletionOutcome.onTime,
  DateTime? recordedAt,
}) {
  return CompletionRecord(
    taskId: taskId,
    taskTitle: 'Recorded task',
    recordedAt: recordedAt ?? DateTime(2026, 12, 4 + period - 1, 10),
    frequencyAtRecording: frequency,
    occurrenceNumber: period,
    outcome: outcome,
  );
}
