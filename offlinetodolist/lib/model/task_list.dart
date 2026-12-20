import 'completion_record.dart';
import 'repeat_rule.dart';
import 'task.dart';

class TaskList {
  final String id;

  String _name;
  final RepeatRule _repeatRule;
  final List<Task> _tasks = [];
  final List<CompletionRecord> _history = [];

  TaskList({
    required this.id,
    required String name,
    required RepeatRule repeatRule,
    List<Task> tasks = const [],
    List<CompletionRecord> history = const [],
  }) : _name = name.trim(),
       _repeatRule = repeatRule {
    if (id.trim().isEmpty) {
      throw ArgumentError('List ID cannot be empty.');
    }

    _validateName(_name);

    for (final task in tasks) {
      addTask(task);
    }

    for (final record in history) {
      recordOutcome(record);
    }
  }

  String get name => _name;

  RepeatRule get repeatRule => _repeatRule;

  List<Task> get tasks => List<Task>.unmodifiable(_tasks);

  List<CompletionRecord> get history =>
      List<CompletionRecord>.unmodifiable(_history);

  void rename(String newName) {
    final trimmedName = newName.trim();

    _validateName(trimmedName);

    _name = trimmedName;
  }

  void addTask(Task task) {
    if (_tasks.any((existing) => existing.id == task.id)) {
      throw ArgumentError('A task with this ID already exists.');
    }

    _tasks.add(task);
  }

  void removeTask(String taskId) {
    final index = _tasks.indexWhere((task) => task.id == taskId);

    if (index == -1) {
      throw ArgumentError('Task was not found in this list.');
    }

    _tasks.removeAt(index);
  }

  void recordOutcome(CompletionRecord record) {
    final index = _history.indexWhere(
      (existing) => existing.taskId == record.taskId,
    );

    if (index == -1) {
      _history.add(record);
      return;
    }

    if (!record.recordedAt.isBefore(_history[index].recordedAt)) {
      _history[index] = record;
    }
  }

  void removeHistoryForTask(String taskId) {
    _history.removeWhere((record) => record.taskId == taskId);
  }

  static void _validateName(String name) {
    if (name.isEmpty) {
      throw ArgumentError('List name cannot be empty.');
    }
  }
}