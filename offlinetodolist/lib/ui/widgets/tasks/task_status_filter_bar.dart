import 'package:flutter/material.dart';

import '../../../service/task_status_service.dart';

class TaskStatusFilterBar extends StatelessWidget {
  const TaskStatusFilterBar({
    super.key,
    required this.selected,
    required this.onChanged,
  });
  final TaskStatusFilter selected;
  final ValueChanged<TaskStatusFilter> onChanged;
  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 10,
    children: [
      for (final filter in TaskStatusFilter.values)
        Semantics(
          selected: selected == filter,
          child: OutlinedButton(
            style: OutlinedButton.styleFrom(
              textStyle: const TextStyle(
                fontFamily: 'Roboto',
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
              foregroundColor: selected == filter
                  ? Colors.white
                  : Colors.blueGrey,
              backgroundColor: selected == filter
                  ? Colors.blue[700]!
                  : Colors.white,
              side: BorderSide(
                color: selected == filter
                    ? Colors.blue[700]!
                    : Colors.grey[300]!,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () => onChanged(filter),
            child: Text(switch (filter) {
              TaskStatusFilter.all => 'All',
              TaskStatusFilter.pending => 'Pending',
              TaskStatusFilter.completed => 'Completed',
            }),
          ),
        ),
    ],
  );
}
