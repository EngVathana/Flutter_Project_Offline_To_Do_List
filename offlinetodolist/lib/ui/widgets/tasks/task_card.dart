import 'package:flutter/material.dart';

import '../../../model/task.dart';
import '../shared/app_button.dart';
import '../shared/expandable_settings_section.dart';
import '../shared/schedule_label.dart';

class TaskCard extends StatelessWidget {
  const TaskCard({
    super.key,
    required this.task,
    required this.overdue,
    required this.enabled,
    required this.onChanged,
    required this.onEdit,
    required this.onDelete,
  });
  final Task task;
  final bool overdue, enabled;
  final ValueChanged<bool> onChanged;
  final VoidCallback onEdit, onDelete;
  @override
  Widget build(BuildContext context) => Panel(
    child: Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              label: 'Complete ${task.title}',
              child: Checkbox(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(4),
                ),
                side: BorderSide(color: Colors.blueGrey[300]!, width: 1.5),
                fillColor: WidgetStateProperty.resolveWith(
                  (states) => states.contains(WidgetState.selected)
                      ? Colors.blue[700]!
                      : Colors.white,
                ),
                checkColor: Colors.white,
                value: task.isCompleted,
                onChanged: enabled
                    ? (value) => onChanged(value ?? false)
                    : null,
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    task.title,
                    style: TextStyle(
                      fontFamily: 'Roboto',
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: task.isCompleted ? Colors.blueGrey : Colors.black,
                      decoration: task.isCompleted
                          ? TextDecoration.lineThrough
                          : TextDecoration.none,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text:
                              '${task.priority}${task.dueDate == null ? '' : ' - Due ${formatDate(task.dueDate!)}'}',
                        ),
                        if (overdue)
                          TextSpan(
                            text: ' - Overdue',
                            style: TextStyle(
                              color: Colors.red[900]!,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                      ],
                    ),
                    style: const TextStyle(
                      fontFamily: 'Roboto',
                      fontSize: 16,
                      color: Colors.black,
                    ),
                  ),
                  if ((task.description ?? '').isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        'Description: ${task.description}',
                        style: const TextStyle(
                          fontFamily: 'Roboto',
                          fontSize: 16,
                          color: Colors.blueGrey,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
        ExpandableSettingsSection(
          label: 'Task settings',
          children: [
            AppButton(label: 'Edit', onPressed: onEdit, enabled: enabled),
            AppButton(
              label: 'Delete',
              onPressed: onDelete,
              enabled: enabled,
              isDestructive: true,
            ),
          ],
        ),
      ],
    ),
  );
}
