import 'package:flutter/material.dart';

import '../data/local_storage.dart';
import '../model/task.dart';
import '../model/task_list.dart';
import '../service/list_task_service.dart';
import '../service/recurring_task_service.dart';
import '../service/task_status_service.dart';

class AppState extends ChangeNotifier {
  AppState(this.storage, {DateTime Function()? clock})
    : clock = clock ?? DateTime.now;
  final LocalStorage storage;
  final DateTime Function() clock;
  final forms = ListTaskService();
  final recurring = RecurringTaskService();
  final status = TaskStatusService();
  List<TaskList> _lists = [];
  bool ready = false;
  bool busy = false;
  String? error;
  bool _disposed = false;
  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  List<TaskList> get lists => List.unmodifiable(_lists);
  TaskList? listById(String id) {
    for (final list in _lists) {
      if (list.id == id) return list;
    }
    return null;
  }

  Future<void> initialize() async {
    if (busy) return;
    busy = true;
    error = null;
    notifyListeners();
    try {
      _lists = await storage.loadLists(today: clock());
      ready = true;
    } catch (_) {
      error = 'Could not load your lists. Your saved data has been preserved.';
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  Future<void> change(void Function(List<TaskList> lists) action) async {
    if (busy) throw StateError('Please wait for the current change to finish.');
    busy = true;
    error = null;
    notifyListeners();
    try {
      final draft = _lists.map(_copyList).toList();
      for (final list in draft) {
        recurring.refreshPeriod(list, clock());
      }
      action(draft);
      await storage.saveLists(draft);
      _lists = draft;
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  Future<void> refresh() async {
    if (!ready || busy) return;
    try {
      await change((_) {});
    } catch (_) {
      error = 'Could not refresh your lists. Please try again.';
      notifyListeners();
    }
  }

  TaskList _copyList(TaskList list) => TaskList(
    id: list.id,
    name: list.name,
    repeatRule: list.repeatRule,
    createdOn: list.createdOn,
    history: list.history,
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
  );
}

class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child})
    : super(notifier: state);
  static AppState of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;
}

String formError(Object error) {
  if (error is ArgumentError) {
    return error.message?.toString() ?? 'Please check the entered details.';
  }
  if (error is StateError) return error.message;
  return 'Could not save changes. Please try again.';
}

Future<void> runAction(
  BuildContext context,
  Future<void> Function() action,
) async {
  try {
    await action();
  } catch (error) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.black,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          content: Text(
            formError(error),
            style: const TextStyle(
              fontFamily: 'Roboto',
              fontSize: 16,
              color: Colors.white,
            ),
          ),
        ),
      );
    }
  }
}
