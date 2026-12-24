import 'package:flutter/material.dart';

import '../../model/repeat_frequency.dart';
import '../app_state.dart';
import '../widgets/shared/app_button.dart';
import '../widgets/shared/app_bottom_navigation.dart';
import '../widgets/shared/delete_confirmation_dialog.dart';
import '../widgets/shared/empty_state_section.dart';
import '../widgets/lists/repeat_filter_bar.dart';
import '../widgets/lists/task_list_card.dart';
import 'history_screen.dart';
import 'list_tasks_screen.dart';
import 'new_list_screen.dart';
import 'rename_list_screen.dart';

class MyListsScreen extends StatefulWidget {
  const MyListsScreen({super.key});
  @override
  State<MyListsScreen> createState() => _MyListsScreenState();
}

class _MyListsScreenState extends State<MyListsScreen> {
  int tab = 0;
  RepeatFrequency? filter;
  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final lists = state.forms.filterLists(state.lists, frequency: filter);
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
        title: Text(
          tab == 0 ? 'My Lists' : 'Completion History',
          style: const TextStyle(
            fontFamily: 'Roboto',
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          if (tab == 0)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Center(
                child: AppButton(
                  label: 'New List',
                  isPrimary: true,
                  enabled: !state.busy,
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => const NewListScreen(),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          if (state.error != null)
            MaterialBanner(
              content: Text(
                state.error!,
                style: const TextStyle(
                  fontFamily: 'Roboto',
                  fontSize: 16,
                  color: Colors.black,
                ),
              ),
              actions: [
                TextButton(
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.blue[700]!,
                    textStyle: const TextStyle(
                      fontFamily: 'Roboto',
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  onPressed: state.busy ? null : state.refresh,
                  child: const Text('Retry'),
                ),
              ],
            ),
          Expanded(
            child: tab == 1
                ? const HistoryScreen()
                : PageBody(
                    child: Column(
                      children: [
                        RepeatFilterBar(
                          selected: filter,
                          onChanged: (value) => setState(() => filter = value),
                        ),
                        const SizedBox(height: 12),
                        Expanded(
                          child: lists.isEmpty
                              ? EmptyStateSection(
                                  message: state.lists.isEmpty
                                      ? 'No lists yet. Create a list to get started.'
                                      : 'No lists match this filter.',
                                )
                              : ListView.separated(
                                  itemCount: lists.length,
                                  separatorBuilder: (_, index) =>
                                      const SizedBox(height: 16),
                                  itemBuilder: (context, index) {
                                    final list = lists[index];
                                    final counts = state.status.progressCounts(
                                      list,
                                      state.clock(),
                                    );
                                    final period = state.status.currentPeriod(
                                      list,
                                      state.clock(),
                                    );
                                    return TaskListCard(
                                      key: ValueKey(list.id),
                                      list: list,
                                      completed: counts.completedCount,
                                      total: counts.totalCount,
                                      period: period == null
                                          ? ''
                                          : '${list.repeatRule.frequency == RepeatFrequency.daily ? 'Day' : 'Week'} $period',
                                      enabled: !state.busy,
                                      onOpen: () async {
                                        await state.refresh();
                                        if (context.mounted &&
                                            state.error == null) {
                                          await Navigator.push(
                                            context,
                                            MaterialPageRoute<void>(
                                              builder: (_) => ListTasksScreen(
                                                listId: list.id,
                                              ),
                                            ),
                                          );
                                        }
                                      },
                                      onRename: () => Navigator.push(
                                        context,
                                        MaterialPageRoute<void>(
                                          builder: (_) =>
                                              RenameListScreen(listId: list.id),
                                        ),
                                      ),
                                      onDelete: () => runAction(context, () async {
                                        final confirmed =
                                            await DeleteConfirmationDialog.confirm(
                                              context,
                                              title: 'Delete ${list.name}?',
                                              message:
                                                  'This removes ${list.tasks.length} tasks and this list’s history.',
                                              confirmLabel: 'Delete List',
                                            );
                                        if (confirmed) {
                                          await state.change(
                                            (draft) => state.forms.deleteList(
                                              lists: draft,
                                              listId: list.id,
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
          ),
        ],
      ),
      bottomNavigationBar: AppBottomNavigation(
        currentIndex: tab,
        onDestinationSelected: (index) => setState(() => tab = index),
      ),
    );
  }
}
