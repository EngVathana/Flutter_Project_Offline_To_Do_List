class Task {
  final String id;
  final DateTime? availableOn;
  final int? occurrenceNumber;

  String _title;
  String? _description;
  String _priority;
  DateTime? _dueDate;
  bool _isCompleted;
  bool _successorScheduled;

  static const _priorities = ['Low', 'Medium', 'High'];

  Task({
    required this.id,
    required String title,
    String? description,
    String priority = 'Medium',
    DateTime? dueDate,
    DateTime? availableOn,
    this.occurrenceNumber,
    bool isCompleted = false,
    bool successorScheduled = false,
  }) : _title = title.trim(),
       _description = description?.trim(),
       _priority = priority,
       _dueDate = _dateOnly(dueDate),
       availableOn = _dateOnly(availableOn),
       _isCompleted = isCompleted,
       _successorScheduled = successorScheduled {
    if (id.trim().isEmpty) {
      throw ArgumentError('Task ID cannot be empty.');
    }

    _validateDetails(_title, _priority);

    if (occurrenceNumber != null && occurrenceNumber! < 1) {
      throw ArgumentError('Occurrence number must be at least 1.');
    }
  }

  String get title => _title;

  String? get description => _description;

  String get priority => _priority;

  DateTime? get dueDate => _dueDate;

  bool get isCompleted => _isCompleted;

  bool get successorScheduled => _successorScheduled;

  void updateDetails({
    required String title,
    String? description,
    required String priority,
    DateTime? dueDate,
  }) {
    final trimmedTitle = title.trim();

    _validateDetails(trimmedTitle, priority);

    _title = trimmedTitle;
    _description = description?.trim();
    _priority = priority;
    _dueDate = _dateOnly(dueDate);
  }

  void markCompleted() {
    _isCompleted = true;
  }

  void markPending() {
    _isCompleted = false;
  }

  void markSuccessorScheduled() {
    _successorScheduled = true;
  }

  static void _validateDetails(String title, String priority) {
    if (title.isEmpty) {
      throw ArgumentError('Task name cannot be empty.');
    }

    if (!_priorities.contains(priority)) {
      throw ArgumentError('Priority must be Low, Medium, or High.');
    }
  }

  static DateTime? _dateOnly(DateTime? value) {
    if (value == null) {
      return null;
    }

    return DateTime(value.year, value.month, value.day);
  }
}