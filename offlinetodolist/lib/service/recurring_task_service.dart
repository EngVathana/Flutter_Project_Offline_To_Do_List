import '../model/completion_outcome.dart';
import '../model/completion_record.dart';
import '../model/repeat_frequency.dart';
import '../model/repeat_rule.dart';
import '../model/task.dart';
import '../model/task_list.dart';
import 'task_status_service.dart';

class RecurringTaskService {
  static int _idCounter = 0;
  final TaskStatusService _statusService = TaskStatusService();

  void setTaskCompleted(
    TaskList list,
    String taskId,
    bool completed,
    DateTime changedAt,
  ) {
    if (completed) {
      completeTask(list, taskId, changedAt);
      return;
    }
    if (list.repeatRule.isRecurring()) {
      throw ArgumentError('Only a None-list task can be unchecked.');
    }
    final task = list.tasks.firstWhere(
      (task) => task.id == taskId,
      orElse: () => throw ArgumentError('Task was not found in this list.'),
    );
    task.markPending();
  }

  DateTime calculateNextDate(RepeatRule rule, DateTime scheduledDate) {
    if (!rule.isRecurring()) {
      throw ArgumentError('A one-time list does not have a next period.');
    }

    return _addDays(scheduledDate, rule.intervalInDays());
  }

  void completeTask(TaskList list, String taskId, DateTime completedAt) {
    final task = list.tasks.firstWhere(
      (task) => task.id == taskId,
      orElse: () => throw ArgumentError('Task was not found in this list.'),
    );

    if (task.isCompleted || task.successorScheduled) {
      throw StateError('This task has already been completed or scheduled.');
    }

    final completedDay = _dateOnly(completedAt);
    final availableOn = task.availableOn;
    if (availableOn != null && completedDay.isBefore(availableOn)) {
      throw StateError('A future task cannot be completed yet.');
    }

    Task? successor;
    if (list.repeatRule.isRecurring()) {
      _validateOccurrence(task, list.repeatRule);
      final nextStart = calculateNextDate(list.repeatRule, task.availableOn!);

      if (!completedDay.isBefore(nextStart)) {
        throw StateError('Refresh the list before completing an expired task.');
      }

      successor = _createSuccessor(task, list);
    }

    final record = CompletionRecord(
      taskId: task.id,
      taskTitle: task.title,
      recordedAt: completedAt,
      frequencyAtRecording: list.repeatRule.frequency,
      occurrenceNumber: list.repeatRule.isRecurring()
          ? task.occurrenceNumber
          : null,
      outcome: _statusService.classifyCompletion(task.dueDate, completedAt),
    );

    list.recordOutcome(record);
    task.markCompleted();

    if (successor != null) {
      task.markSuccessorScheduled();
      list.removeTask(task.id);
      list.addTask(successor);
    }
  }

  void refreshPeriod(TaskList list, DateTime today) {
    if (!list.repeatRule.isRecurring()) {
      return;
    }

    // Validate every occurrence before changing any tasks or history.
    final tasks = list.tasks;
    for (final task in tasks) {
      _validateOccurrence(task, list.repeatRule);
    }

    final currentDay = _dateOnly(today);
    final replacements = <({Task original, Task successor})>[];
    final records = <CompletionRecord>[];

    for (final task in tasks) {
      var current = task;
      while (!currentDay.isBefore(
        calculateNextDate(list.repeatRule, current.availableOn!),
      )) {
        records.add(
          CompletionRecord(
            taskId: current.id,
            taskTitle: current.title,
            recordedAt: today,
            frequencyAtRecording: list.repeatRule.frequency,
            occurrenceNumber: current.occurrenceNumber,
            outcome: CompletionOutcome.notCompleted,
          ),
        );
        current = _createSuccessor(current, list);
      }

      if (!identical(current, task)) {
        replacements.add((original: task, successor: current));
      }
    }

    for (final record in records) {
      list.recordOutcome(record);
    }
    for (final replacement in replacements) {
      replacement.original.markSuccessorScheduled();
      list.removeTask(replacement.original.id);
      list.addTask(replacement.successor);
    }
  }

  void resetChecklist(TaskList list) {
    if (list.repeatRule.frequency != RepeatFrequency.none) {
      throw ArgumentError('Only a one-time list can be reset manually.');
    }

    for (final task in list.tasks) {
      task.markPending();
    }
  }

  void _validateOccurrence(Task task, RepeatRule rule) {
    if (task.isCompleted || task.successorScheduled) {
      throw StateError('A recurring occurrence must be pending.');
    }

    final start = task.availableOn;
    final dueDate = task.dueDate;
    if (start == null || task.occurrenceNumber == null || dueDate == null) {
      throw ArgumentError(
        'A recurring task requires an availability date, period number, '
        'and due date.',
      );
    }

    final nextStart = calculateNextDate(rule, start);
    if (dueDate.isBefore(start) || !dueDate.isBefore(nextStart)) {
      throw ArgumentError('The due date must be within the task period.');
    }
  }

  Task _createSuccessor(Task task, TaskList list) {
    final interval = list.repeatRule.intervalInDays();

    return Task(
      id: _generateId(list),
      title: task.title,
      description: task.description,
      priority: task.priority,
      dueDate: _addDays(task.dueDate!, interval),
      availableOn: _addDays(task.availableOn!, interval),
      occurrenceNumber: task.occurrenceNumber! + 1,
    );
  }

  String _generateId(TaskList list) {
    String id;
    do {
      _idCounter++;
      id = 'recurring-${DateTime.now().microsecondsSinceEpoch}-$_idCounter';
    } while (list.tasks.any((task) => task.id == id) ||
        list.history.any((record) => record.taskId == id));
    return id;
  }

  DateTime _addDays(DateTime date, int days) {
    return DateTime(date.year, date.month, date.day + days);
  }

  DateTime _dateOnly(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }
}
