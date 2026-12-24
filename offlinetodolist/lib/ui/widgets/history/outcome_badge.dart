import 'package:flutter/material.dart';

import '../../../model/completion_record.dart';
import '../../../model/completion_outcome.dart';

class OutcomeBadge extends StatelessWidget {
  const OutcomeBadge({super.key, required this.record});
  final CompletionRecord record;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
    decoration: BoxDecoration(
      color: switch (record.outcome) {
        CompletionOutcome.onTime => Colors.green[100]!,
        CompletionOutcome.late => Colors.red[100]!,
        CompletionOutcome.noDueDate => Colors.amber[100]!,
        _ => Colors.blueGrey[100]!,
      },
      border: Border.all(
        color: switch (record.outcome) {
          CompletionOutcome.onTime => Colors.green[100]!,
          CompletionOutcome.late => Colors.red[100]!,
          CompletionOutcome.noDueDate => Colors.amber[200]!,
          _ => Colors.grey[300]!,
        },
      ),
      borderRadius: BorderRadius.circular(8),
    ),
    child: Text(
      record.outcomeLabel().isEmpty ? 'No outcome' : record.outcomeLabel(),
      style: TextStyle(
        fontFamily: 'Roboto',
        color: switch (record.outcome) {
          CompletionOutcome.onTime => Colors.green[900]!,
          CompletionOutcome.late => Colors.red[900]!,
          CompletionOutcome.noDueDate => Colors.brown[800]!,
          _ => Colors.blueGrey,
        },
        fontSize: 13,
        fontWeight: FontWeight.w600,
      ),
    ),
  );
}
