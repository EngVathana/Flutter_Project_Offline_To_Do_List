import '../model/repeat_frequency.dart';
import '../model/repeat_rule.dart';
import '../model/task.dart';
import '../model/task_list.dart';
import 'task_status_service.dart';

class ListTaskService {
  static int _idCounter = 0;
  final TaskStatusService _statusService = TaskStatusService();

  List<TaskList> filterLists(
    List<TaskList> lists, {
    RepeatFrequency? frequency,
  }) {
    return List<TaskList>.unmodifiable(
      lists.where(
        (list) => frequency == null || list.repeatRule.frequency == frequency,
      ),
    );
  }

  TaskList createList({
    required List<TaskList> lists,
    required String name,
    required RepeatFrequency frequency,
    DateTime? createdOn,
  }) {
    final validName = _validateName(lists, name);

    final taskList = TaskList(
      id: _generateId(),
      name: validName,
      repeatRule: RepeatRule(frequency),
      createdOn: createdOn,
    );

    lists.add(taskList);

    return taskList;
  }

  void renameList({
    required List<TaskList> lists,
    required String listId,
    required String newName,
  }) {
    final taskList = _findList(lists, listId);

    final validName = _validateName(lists, newName, excludingId: listId);

    taskList.rename(validName);
  }

  void deleteList({
    required List<TaskList> lists,
    required String listId,
    required bool confirmed,
  }) {
    if (!confirmed) {
      return;
    }

    final taskList = _findList(lists, listId);

    lists.remove(taskList);
  }

  Task addTask({
    required TaskList list,
    required String title,
    required DateTime today,
    String? description,
    String priority = 'Medium',
    DateTime? dueDate,
  }) {
    final schedule = _taskSchedule(list, today, dueDate);
    String id;
    do {
      id = _generateId();
    } while (list.tasks.any((task) => task.id == id) ||
        list.history.any((record) => record.taskId == id));

    final task = Task(
      id: id,
      title: title,
      description: description,
      priority: priority,
      dueDate: schedule.dueDate,
      availableOn: schedule.availableOn,
      occurrenceNumber: schedule.occurrenceNumber,
    );

    list.addTask(task);
    return task;
  }

  // Saves the whole form. Omitted optional fields are cleared.
  Task editTask({
    required TaskList list,
    required String taskId,
    required String title,
    required String priority,
    required DateTime today,
    String? description,
    DateTime? dueDate,
  }) {
    final task = list.tasks.firstWhere(
      (task) => task.id == taskId,
      orElse: () => throw ArgumentError('Task was not found in this list.'),
    );
    final schedule = _taskSchedule(list, today, dueDate);

    if (list.repeatRule.isRecurring() &&
        (task.isCompleted ||
            task.successorScheduled ||
            task.availableOn != schedule.availableOn ||
            task.occurrenceNumber != schedule.occurrenceNumber)) {
      throw StateError('Only a current, pending recurring task can be edited.');
    }

    // The model validates the name and priority before changing any fields.
    task.updateDetails(
      title: title,
      description: description,
      priority: priority,
      dueDate: schedule.dueDate,
    );
    return task;
  }

  void deleteTask({
    required TaskList list,
    required String taskId,
    required bool confirmed,
  }) {
    if (!confirmed) {
      return;
    }

    list.removeTask(taskId);
    list.removeHistoryForTask(taskId);
  }

  ({DateTime? availableOn, int? occurrenceNumber, DateTime? dueDate})
  _taskSchedule(TaskList list, DateTime today, DateTime? dueDate) {
    final day = _dateOnly(today);
    if (day.isBefore(list.createdOn)) {
      throw ArgumentError('The task date cannot precede the list start date.');
    }

    final deadline = dueDate == null ? null : _dateOnly(dueDate);
    if (!list.repeatRule.isRecurring()) {
      return (availableOn: null, occurrenceNumber: null, dueDate: deadline);
    }

    final period = _statusService.currentPeriod(list, day)!;
    final interval = list.repeatRule.intervalInDays();
    final origin = list.createdOn;
    final start = DateTime(
      origin.year,
      origin.month,
      origin.day + (period - 1) * interval,
    );
    final end = DateTime(start.year, start.month, start.day + interval);

    if (list.repeatRule.frequency == RepeatFrequency.daily) {
      if (deadline != null && deadline != start) {
        throw ArgumentError('Daily deadlines are assigned automatically.');
      }
      return (availableOn: start, occurrenceNumber: period, dueDate: start);
    }

    if (deadline == null ||
        deadline.isBefore(start) ||
        !deadline.isBefore(end)) {
      throw ArgumentError(
        'Choose a due date within the current seven-day period.',
      );
    }
    return (availableOn: start, occurrenceNumber: period, dueDate: deadline);
  }

  DateTime _dateOnly(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  String _validateName(
    List<TaskList> lists,
    String name, {
    String? excludingId,
  }) {
    final trimmedName = name.trim();

    if (trimmedName.isEmpty) {
      throw ArgumentError('List name cannot be empty.');
    }

    final duplicateExists = lists.any(
      (list) =>
          list.id != excludingId &&
          list.name.toLowerCase() == trimmedName.toLowerCase(),
    );

    if (duplicateExists) {
      throw ArgumentError('A list with this name already exists.');
    }

    return trimmedName;
  }

  TaskList _findList(List<TaskList> lists, String listId) {
    return lists.firstWhere(
      (list) => list.id == listId,
      orElse: () => throw ArgumentError('List was not found.'),
    );
  }

  String _generateId() {
    _idCounter++;

    return '${DateTime.now().microsecondsSinceEpoch}-$_idCounter';
  }
}
