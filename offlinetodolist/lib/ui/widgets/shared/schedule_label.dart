import 'package:flutter/material.dart';

import '../../../model/repeat_frequency.dart';

String scheduleName(RepeatFrequency frequency) => switch (frequency) {
  RepeatFrequency.none => 'None',
  RepeatFrequency.daily => 'Daily',
  RepeatFrequency.weekly => 'Weekly',
};
String formatDate(DateTime date) => '${date.day}/${date.month}/${date.year}';
String formatRecordedAt(DateTime date) {
  final local = date.toLocal();
  return '${formatDate(local)}, ${local.hour.toString().padLeft(2, '0')}:${local.minute.toString().padLeft(2, '0')}:${local.second.toString().padLeft(2, '0')}';
}

class ScheduleLabel extends StatelessWidget {
  const ScheduleLabel({
    super.key,
    required this.frequency,
    this.labelPrefix = '',
  });
  final RepeatFrequency frequency;
  final String labelPrefix;
  @override
  Widget build(BuildContext context) => Text(
    '$labelPrefix${scheduleName(frequency)}',
    style: TextStyle(
      fontFamily: 'Roboto',
      fontSize: 16,
      color: labelPrefix.isEmpty ? Colors.blue[700]! : Colors.blueGrey,
      fontWeight: labelPrefix.isEmpty ? FontWeight.w600 : FontWeight.normal,
    ),
  );
}
