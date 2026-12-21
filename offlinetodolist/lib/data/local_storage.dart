import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../model/completion_outcome.dart';
import '../model/completion_record.dart';
import '../model/repeat_frequency.dart';
import '../model/repeat_rule.dart';
import '../model/task.dart';
import '../model/task_list.dart';
import '../service/recurring_task_service.dart';

class StorageVersionException implements Exception {
  const StorageVersionException(this.version);

  final int version;

  @override
  String toString() => 'Unsupported saved-data version: $version.';
}

class LocalStorage {
  LocalStorage({required Directory directory})
    : _file = File(
        '${directory.path}${Platform.pathSeparator}offline_to_do_list.json',
      );

  static const _version = 1;
  static final Map<String, Future<void>> _pending = {};
  final File _file;

  static Future<LocalStorage> open() async {
    return LocalStorage(directory: await getApplicationSupportDirectory());
  }

  Future<List<TaskList>> loadLists({DateTime? today}) {
    return _withLock(() async {
      if (!await _exists(_file)) {
        return <TaskList>[];
      }
      final raw = utf8.decode(await _file.readAsBytes());
      final lists = _decode(raw);
      if (today != null) {
        final recurring = RecurringTaskService();
        for (final list in lists) {
          recurring.refreshPeriod(list, today);
        }
        final refreshed = _encode(lists);
        if (refreshed != raw) {
          await _replaceFile(_file, refreshed);
        }
      }
      return lists;
    });
  }

  Future<void> saveLists(List<TaskList> lists) async {
    // Capture model values before the caller can change them during the write.
    final raw = _encode(lists);
    _decode(raw);

    await _withLock(() async {
      if (await _exists(_file)) {
        _decode(utf8.decode(await _file.readAsBytes()));
      }
      await _file.parent.create(recursive: true);
      await _replaceFile(_file, raw);
    });
  }

  // Operations on the same path share a queue within the app isolate.
  Future<T> _withLock<T>(Future<T> Function() operation) async {
    final absolutePath = _file.absolute.path;
    final key = Platform.isWindows ? absolutePath.toLowerCase() : absolutePath;
    final previous = _pending[key] ?? Future<void>.value();
    final released = Completer<void>();
    _pending[key] = released.future;

    try {
      await previous;
      return await operation();
    } finally {
      released.complete();
      if (identical(_pending[key], released.future)) {
        _pending.remove(key);
      }
    }
  }

  String _encode(List<TaskList> lists) => jsonEncode({
    'version': _version,
    'lists': lists.map(_listToJson).toList(),
  });

  Future<bool> _exists(File file) async {
    final type = await FileSystemEntity.type(file.path);
    if (type == FileSystemEntityType.notFound) {
      return false;
    }
    if (type != FileSystemEntityType.file) {
      throw FileSystemException('Saved-data path is not a file.', file.path);
    }
    return true;
  }

  Future<void> _replaceFile(File target, String raw) async {
    final temporary = File('${target.path}.tmp');
    await temporary.writeAsString(raw, flush: true);
    await temporary.rename(target.path);
  }

  Map<String, Object?> _listToJson(TaskList list) => {
    'id': list.id,
    'name': list.name,
    'createdOn': list.createdOn.toIso8601String(),
    'frequency': list.repeatRule.frequency.name,
    'tasks': list.tasks.map(_taskToJson).toList(),
    'history': list.history.map(_recordToJson).toList(),
  };

  Map<String, Object?> _taskToJson(Task task) => {
    'id': task.id,
    'title': task.title,
    'description': task.description,
    'priority': task.priority,
    'dueDate': task.dueDate?.toIso8601String(),
    'availableOn': task.availableOn?.toIso8601String(),
    'occurrenceNumber': task.occurrenceNumber,
    'isCompleted': task.isCompleted,
    'successorScheduled': task.successorScheduled,
  };

  Map<String, Object?> _recordToJson(CompletionRecord record) => {
    'taskId': record.taskId,
    'taskTitle': record.taskTitle,
    'recordedAt': record.recordedAt.toIso8601String(),
    'frequencyAtRecording': record.frequencyAtRecording.name,
    'occurrenceNumber': record.occurrenceNumber,
    'outcome': record.outcome?.name,
  };

  List<TaskList> _decode(String raw) {
    try {
      final document = _object(jsonDecode(raw));
      final version = _field<int>(document, 'version');
      if (version != _version) {
        // Preserve data written by an unsupported app version.
        throw StorageVersionException(version);
      }
      final listIds = <String>{};
      final listNames = <String>{};
      final lists = <TaskList>[];

      for (final value in _field<List<dynamic>>(document, 'lists')) {
        final list = _listFromJson(_object(value));
        if (!listIds.add(list.id) || !listNames.add(list.name.toLowerCase())) {
          throw const FormatException(
            'Saved lists have duplicate IDs or names.',
          );
        }
        lists.add(list);
      }
      return lists;
    } on ArgumentError catch (error) {
      throw FormatException('Invalid saved data: ${error.message}');
    }
  }

  TaskList _listFromJson(Map<String, dynamic> json) {
    final records = _field<List<dynamic>>(
      json,
      'history',
    ).map((value) => _recordFromJson(_object(value))).toList();
    final historyIds = <String>{};
    for (final record in records) {
      if (!historyIds.add(record.taskId)) {
        throw const FormatException('Saved history has duplicate task IDs.');
      }
    }

    return TaskList(
      id: _field<String>(json, 'id'),
      name: _field<String>(json, 'name'),
      createdOn: _date(_field<String>(json, 'createdOn'), dateOnly: true),
      repeatRule: RepeatRule(
        RepeatFrequency.values.byName(_field<String>(json, 'frequency')),
      ),
      tasks: _field<List<dynamic>>(
        json,
        'tasks',
      ).map((value) => _taskFromJson(_object(value))).toList(),
      history: records,
    );
  }

  Task _taskFromJson(Map<String, dynamic> json) => Task(
    id: _field<String>(json, 'id'),
    title: _field<String>(json, 'title'),
    description: _field<String?>(json, 'description'),
    priority: _field<String>(json, 'priority'),
    dueDate: _optionalDate(json, 'dueDate'),
    availableOn: _optionalDate(json, 'availableOn'),
    occurrenceNumber: _field<int?>(json, 'occurrenceNumber'),
    isCompleted: _field<bool>(json, 'isCompleted'),
    successorScheduled: _field<bool>(json, 'successorScheduled'),
  );

  CompletionRecord _recordFromJson(Map<String, dynamic> json) {
    final outcome = _field<String?>(json, 'outcome');
    return CompletionRecord(
      taskId: _field<String>(json, 'taskId'),
      taskTitle: _field<String>(json, 'taskTitle'),
      recordedAt: _date(_field<String>(json, 'recordedAt')),
      frequencyAtRecording: RepeatFrequency.values.byName(
        _field<String>(json, 'frequencyAtRecording'),
      ),
      occurrenceNumber: _field<int?>(json, 'occurrenceNumber'),
      outcome: outcome == null
          ? null
          : CompletionOutcome.values.byName(outcome),
    );
  }

  Map<String, dynamic> _object(Object? value) {
    if (value is! Map<String, dynamic>) {
      throw const FormatException('Expected a JSON object.');
    }
    return value;
  }

  T _field<T>(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (!json.containsKey(key) || value is! T) {
      throw FormatException('Missing or invalid field: $key.');
    }
    return value;
  }

  DateTime? _optionalDate(Map<String, dynamic> json, String key) {
    final value = _field<String?>(json, key);
    return value == null ? null : _date(value, dateOnly: true);
  }

  DateTime _date(String value, {bool dateOnly = false}) {
    final date = DateTime.tryParse(value);
    if (date == null ||
        date.toIso8601String() != value ||
        (dateOnly &&
            (date.isUtc ||
                date != DateTime(date.year, date.month, date.day)))) {
      throw FormatException('Invalid saved date: $value.');
    }
    return date;
  }
}
