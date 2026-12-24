import 'package:offlinetodolist/data/local_storage.dart';
import 'package:offlinetodolist/model/completion_outcome.dart';
import 'package:offlinetodolist/model/repeat_frequency.dart';
import 'package:offlinetodolist/model/task_list.dart';
import 'package:offlinetodolist/service/list_task_service.dart';
import 'package:offlinetodolist/service/recurring_task_service.dart';

void check(bool passed, String message) {
  if (!passed) throw StateError(message);
}

/// Uses isolated SQLite databases, never the user's actual saved lists.
Future<void> verifyBrowserStorage() async {
  const name = 'offline_todo_drift_browser_smoke';
  var storage = LocalStorage(databaseName: name);
  try {
    final oldLists = await storage.loadLists();
    // On a second page load, assert persistence before replacing the fixture.
    if (oldLists.isNotEmpty) {
      check(
        oldLists.single.name == 'Browser verification',
        'Page reload lost SQLite lists',
      );
      check(oldLists.single.history.length == 2, 'Page reload lost history');
      check(
        oldLists.single.tasks.single.occurrenceNumber == 3,
        'Page reload lost rollover',
      );
    }
    await storage.saveLists([]);
    final lists = <TaskList>[];
    final forms = ListTaskService();
    final list = forms.createList(
      lists: lists,
      name: 'Browser verification',
      frequency: RepeatFrequency.daily,
      createdOn: DateTime(2026, 12, 4),
    );
    final task = forms.addTask(
      list: list,
      title: 'Check SQLite persistence',
      today: DateTime(2026, 12, 4),
    );
    RecurringTaskService().completeTask(
      list,
      task.id,
      DateTime(2026, 12, 4, 10),
    );
    await storage.saveLists(lists);
    await storage.close();
    storage = LocalStorage(databaseName: name);
    final restored = (await storage.loadLists()).single;
    check(
      restored.history.single.outcome == CompletionOutcome.onTime,
      'Reopen lost outcome',
    );
    check(restored.tasks.single.occurrenceNumber == 2, 'Reopen lost successor');
    final refreshed = (await storage.loadLists(today: DateTime(2026, 12, 6)))
        .single;
    final repeated = (await storage.loadLists(today: DateTime(2026, 12, 6)))
        .single;
    check(
      refreshed.history.length == 2 && repeated.history.length == 2,
      'Duplicate rollover',
    );
    check(repeated.tasks.single.occurrenceNumber == 3, 'Missing rollover');
  } finally {
    await storage.close();
  }
}
