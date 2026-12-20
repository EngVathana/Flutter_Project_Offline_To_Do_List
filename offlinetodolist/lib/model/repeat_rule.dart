import 'repeat_frequency.dart';

class RepeatRule {
  final RepeatFrequency _frequency;

  const RepeatRule(RepeatFrequency frequency)
      : _frequency = frequency;

  RepeatFrequency get frequency => _frequency;

  bool isRecurring() {
    return _frequency != RepeatFrequency.none;
  }

  int intervalInDays() {
    switch (_frequency) {
      case RepeatFrequency.daily:
        return 1;

      case RepeatFrequency.weekly:
        return 7;

      case RepeatFrequency.none:
        throw StateError(
          'A one-time list does not have a repeat interval.',
        );
    }
  }
}