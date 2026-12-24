import 'package:flutter/material.dart';

import '../../../model/completion_record.dart';
import '../shared/app_button.dart';
import '../shared/schedule_label.dart';
import 'outcome_badge.dart';

class OutcomeCard extends StatelessWidget {
  const OutcomeCard({super.key, required this.record});
  final CompletionRecord record;
  @override
  Widget build(BuildContext context) => Panel(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                record.taskTitle,
                style: const TextStyle(
                  fontFamily: 'Roboto',
                  color: Colors.black,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 8),
            OutcomeBadge(record: record),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          '${record.periodLabel().isEmpty ? '' : '${record.periodLabel()} - '}${formatRecordedAt(record.recordedAt)}',
          style: const TextStyle(
            fontFamily: 'Roboto',
            fontSize: 16,
            color: Colors.black,
          ),
        ),
      ],
    ),
  );
}
