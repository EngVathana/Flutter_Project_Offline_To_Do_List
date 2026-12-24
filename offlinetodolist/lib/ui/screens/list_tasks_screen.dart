import 'package:flutter/material.dart';

import '../../model/repeat_frequency.dart';
import '../../service/task_status_service.dart';
import '../app_state.dart';
import '../widgets/shared/app_button.dart';
import '../widgets/shared/delete_confirmation_dialog.dart';
import '../widgets/shared/empty_state_section.dart';
import '../widgets/shared/list_progress_section.dart';
import '../widgets/tasks/task_card.dart';
import '../widgets/tasks/task_status_filter_bar.dart';
import 'task_form_screen.dart';
import 'list_history_screen.dart';

class ListTasksScreen extends StatefulWidget {
  const ListTasksScreen({super.key, required this.listId});
  final String listId;
  @override
  State<ListTasksScreen> createState() => _ListTasksScreenState();
}

class _ListTasksScreenState extends State<ListTasksScreen> {
  TaskStatusFilter filter = TaskStatusFilter.all;
  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final list = state.listById(widget.listId);
    if (list == null) {
      return Scaffold(
        backgroundColor: Colors.grey[100]!,
        appBar: AppBar(
          backgroundColor: Colors.grey[100]!,
          foregroundColor: Colors.black,
          elevation: 0,
          iconTheme: const IconThemeData(color: Colors.black),
          titleTextStyle: const TextStyle(
            fontFamily: 'Roboto',
            fontSize: 20,
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
          title: const Text('My Lists'),
        ),
        body: const EmptyStateSection(
          message: 'This list is no longer available.',
        ),
      );
    }
    final today = state.clock();
    final recurring = list.repeatRule.isRecurring();
    final period = state.status.currentPeriod(list, today);
    final periodLabel = period == null
        ? ''
        : '${list.repeatRule.frequency == RepeatFrequency.daily ? 'Day' : 'Week'} $period';
    final counts = state.status.progressCounts(list, today);
    final tasks = state.status.filterTasks(
      list,
      today,
      filter: recurring ? TaskStatusFilter.all : filter,
    );
    return Scaffold(
      backgroundColor: Colors.grey[100]!,
      appBar: AppBar(
        backgroundColor: Colors.grey[100]!,
        foregroundColor: Colors.black,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
        titleTextStyle: const TextStyle(
          fontFamily: 'Roboto',
          fontSize: 20,
          color: Colors.black,
          fontWeight: FontWeight.bold,
        ),
        title: const Text('My Lists'),
      ),
      body: PageBody(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: 12,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  list.name,
                  style: const TextStyle(
                    fontFamily: 'Roboto',
                    color: Colors.black,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (!recurring && counts.completedCount > 0)
                  AppButton(
                    label: 'Reset List',
                    enabled: !state.busy,
                    onPressed: () => runAction(
                      context,
                      () => state.change(
                        (draft) => state.recurring.resetChecklist(
                          draft.firstWhere((item) => item.id == list.id),
                        ),
                      ),
                    ),
                  ),
                AppButton(
                  label: 'Add Task',
                  isPrimary: true,
                  enabled: !state.busy,
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => TaskFormScreen(listId: list.id),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ListProgressSection(
              completedCount: counts.completedCount,
              totalCount: counts.totalCount,
              periodLabel: periodLabel,
            ),
            const SizedBox(height: 16),
            if (!recurring)
              TaskStatusFilterBar(
                selected: filter,
                onChanged: (value) => setState(() => filter = value),
              )
            else
              Text(
                periodLabel,
                style: const TextStyle(
                  fontFamily: 'Roboto',
                  color: Colors.black,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            const SizedBox(height: 16),
            if (recurring && counts.completedCount > 0)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${counts.completedCount} completed this ${list.repeatRule.frequency == RepeatFrequency.daily ? 'day' : 'week'}',
                        style: const TextStyle(
                          fontFamily: 'Roboto',
                          fontSize: 16,
                          color: Colors.black,
                        ),
                      ),
                    ),
                    TextButton(
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.blue[700]!,
                        textStyle: const TextStyle(
                          fontFamily: 'Roboto',
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          builder: (_) => ListHistoryScreen(listId: list.id),
                        ),
                      ),
                      child: const Text('View History'),
                    ),
                  ],
                ),
              ),
            Expanded(
              child: tasks.isEmpty
                  ? EmptyStateSection(
                      message: recurring && counts.totalCount > 0
                          ? 'All tasks completed for this period.'
                          : !recurring && list.tasks.isNotEmpty
                          ? 'No tasks match this filter.'
                          : 'No tasks yet. Add a task to get started.',
                    )
                  : ListView.separated(
                      itemCount: tasks.length,
                      separatorBuilder: (_, index) =>
                          const SizedBox(height: 16),
                      itemBuilder: (context, index) {
                        final task = tasks[index];
                        return TaskCard(
                          key: ValueKey(task.id),
                          task: task,
                          overdue: state.status.isOverdue(task, today),
                          enabled: !state.busy,
                          onChanged: (completed) => runAction(
                            context,
                            () => state.change(
                              (draft) => state.recurring.setTaskCompleted(
                                draft.firstWhere((item) => item.id == list.id),
                                task.id,
                                completed,
                                state.clock(),
                              ),
                            ),
                          ),
                          onEdit: () => Navigator.push(
                            context,
                            MaterialPageRoute<void>(
                              builder: (_) => TaskFormScreen(
                                listId: list.id,
                                taskId: task.id,
                              ),
                            ),
                          ),
                          onDelete: () => runAction(context, () async {
                            final confirmed =
                                await DeleteConfirmationDialog.confirm(
                                  context,
                                  title: 'Delete ${task.title}?',
                                  message: 'This removes the task and its matching history.',
                                  confirmLabel: 'Delete Task',
                                );
                            if (confirmed) {
                              await state.change(
                                (draft) => state.forms.deleteTask(
                                  list: draft.firstWhere(
                                    (item) => item.id == list.id,
                                  ),
                                  taskId: task.id,
                                  confirmed: true,
                                ),
                              );
                            }
                          }),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
