import 'completion_outcome.dart';
import 'repeat_frequency.dart';

class CompletionRecord {
  final String taskId;
  final String taskTitle;
  final DateTime recordedAt;
  final RepeatFrequency frequencyAtRecording;
  final int? occurrenceNumber;
  final CompletionOutcome? outcome;

  CompletionRecord({
    required this.taskId,
    required String taskTitle,
    required this.recordedAt,
    required this.frequencyAtRecording,
    this.occurrenceNumber,
    this.outcome,
  }) : taskTitle = taskTitle.trim() {
    if (taskId.trim().isEmpty) {
      throw ArgumentError('Task ID cannot be empty.');
    }

    if (this.taskTitle.isEmpty) {
      throw ArgumentError('Task title cannot be empty.');
    }

    if (occurrenceNumber != null && occurrenceNumber! < 1) {
      throw ArgumentError('Occurrence number must be at least 1.');
    }
  }

  String periodLabel() {
    if (occurrenceNumber == null) {
      return '';
    }

    switch (frequencyAtRecording) {
      case RepeatFrequency.none:
        return '';

      case RepeatFrequency.daily:
        return 'Day $occurrenceNumber';

      case RepeatFrequency.weekly:
        return 'Week $occurrenceNumber';
    }
  }

  String outcomeLabel() {
    switch (outcome) {
      case CompletionOutcome.onTime:
        return 'On time';

      case CompletionOutcome.late:
        return 'Completed late';

      case CompletionOutcome.noDueDate:
        return 'No due date';

      case CompletionOutcome.notCompleted:
        return 'Not completed';

      case null:
        return '';
    }
  }
}