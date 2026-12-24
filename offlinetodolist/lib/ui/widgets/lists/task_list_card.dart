import 'package:flutter/material.dart';

import '../../../model/task_list.dart';
import '../shared/app_button.dart';
import '../shared/expandable_settings_section.dart';
import '../shared/list_progress_section.dart';
import '../shared/schedule_label.dart';

class TaskListCard extends StatelessWidget {
  const TaskListCard({
    super.key,
    required this.list,
    required this.completed,
    required this.total,
    required this.period,
    required this.onOpen,
    required this.onRename,
    required this.onDelete,
    required this.enabled,
  });
  final TaskList list;
  final int completed, total;
  final String period;
  final VoidCallback onOpen, onRename, onDelete;
  final bool enabled;
  @override
  Widget build(BuildContext context) => Panel(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: enabled ? onOpen : null,
          child: SizedBox(
            width: double.infinity,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 24),
              child: Text(
                list.name,
                style: const TextStyle(
                  fontFamily: 'Roboto',
                  color: Colors.black,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),
        ScheduleLabel(frequency: list.repeatRule.frequency),
        const SizedBox(height: 12),
        ListProgressSection(
          completedCount: completed,
          totalCount: total,
          periodLabel: period,
          showProgressBar: true,
        ),
        ExpandableSettingsSection(
          label: 'List settings',
          children: [
            AppButton(label: 'Rename', onPressed: onRename, enabled: enabled),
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
