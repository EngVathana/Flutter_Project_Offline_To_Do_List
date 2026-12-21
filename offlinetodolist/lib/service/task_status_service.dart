import '../model/completion_outcome.dart';
import '../model/task.dart';
import '../model/task_list.dart';

enum TaskStatusFilter { all, pending, completed }

class TaskStatusService {
  List<Task> filterTasks(
    TaskList list,
    DateTime today, {
    TaskStatusFilter filter = TaskStatusFilter.all,
  }) {
    if (list.repeatRule.isRecurring() && filter != TaskStatusFilter.all) {
      throw ArgumentError('Task status filters apply only to None lists.');
    }
    return List<Task>.unmodifiable(
      currentTasks(list, today).where((task) {
        return switch (filter) {
          TaskStatusFilter.all => true,
          TaskStatusFilter.pending => !task.isCompleted,
          TaskStatusFilter.completed => task.isCompleted,
        };
      }),
    );
  }

  List<TaskList> listsWithHistory(List<TaskList> lists) {
    return List<TaskList>.unmodifiable(
      lists.where((list) => list.history.isNotEmpty),
    );
  }

  bool isOverdue(Task task, DateTime today) {
    final dueDate = task.dueDate;

    if (task.isCompleted || dueDate == null) {
      return false;
    }

    return _dateOnly(dueDate).isBefore(_dateOnly(today));
  }

  CompletionOutcome classifyCompletion(
    DateTime? dueDate,
    DateTime completedAt,
  ) {
    if (dueDate == null) {
      return CompletionOutcome.noDueDate;
    }

    if (_dateOnly(completedAt).isAfter(_dateOnly(dueDate))) {
      return CompletionOutcome.late;
    }

    return CompletionOutcome.onTime;
  }

  int? currentPeriod(TaskList list, DateTime today) {
    if (!list.repeatRule.isRecurring()) {
      return null;
    }

    // Count calendar dates rather than elapsed hours across clock changes.
    final start = list.createdOn;
    final startDay = DateTime.utc(start.year, start.month, start.day);
    final currentDay = DateTime.utc(today.year, today.month, today.day);
    final elapsedDays = currentDay.difference(startDay).inDays;

    if (elapsedDays < 0) {
      return 1;
    }

    return elapsedDays ~/ list.repeatRule.intervalInDays() + 1;
  }

  List<Task> currentTasks(TaskList list, DateTime today) {
    if (!list.repeatRule.isRecurring()) {
      return list.tasks;
    }

    final day = _dateOnly(today);
    if (day.isBefore(list.createdOn)) {
      return List<Task>.unmodifiable([]);
    }

    final period = currentPeriod(list, today);
    final interval = list.repeatRule.intervalInDays();

    return List<Task>.unmodifiable(
      list.tasks.where((task) {
        final start = task.availableOn;
        if (start == null || task.occurrenceNumber != period) {
          return false;
        }

        final end = DateTime(start.year, start.month, start.day + interval);
        return !day.isBefore(start) && day.isBefore(end);
      }),
    );
  }

  ({int completedCount, int totalCount}) progressCounts(
    TaskList list,
    DateTime today,
  ) {
    final tasks = currentTasks(list, today);
    if (!list.repeatRule.isRecurring()) {
      return (
        completedCount: tasks.where((task) => task.isCompleted).length,
        totalCount: tasks.length,
      );
    }

    final day = _dateOnly(today);
    if (day.isBefore(list.createdOn)) {
      return (completedCount: 0, totalCount: 0);
    }

    final totalIds = tasks.map((task) => task.id).toSet();
    final completedIds = tasks
        .where((task) => task.isCompleted)
        .map((task) => task.id)
        .toSet();
    final period = currentPeriod(list, today);

    for (final record in list.history) {
      if (record.frequencyAtRecording != list.repeatRule.frequency ||
          record.occurrenceNumber != period ||
          record.outcome == null ||
          _dateOnly(record.recordedAt).isAfter(day)) {
        continue;
      }

      totalIds.add(record.taskId);
      if (record.outcome != CompletionOutcome.notCompleted) {
        completedIds.add(record.taskId);
      }
    }

    return (completedCount: completedIds.length, totalCount: totalIds.length);
  }

  double calculateProgress(TaskList list, DateTime today) {
    final counts = progressCounts(list, today);
    if (counts.totalCount == 0) {
      return 0;
    }

    return counts.completedCount / counts.totalCount * 100;
  }

  DateTime _dateOnly(DateTime value) {
    return DateTime(value.year, value.month, value.day);
  }
}
