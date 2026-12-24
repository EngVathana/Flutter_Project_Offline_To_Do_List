import 'package:flutter/material.dart';

import '../app_state.dart';
import '../widgets/shared/app_button.dart';
import '../widgets/shared/empty_state_section.dart';
import '../widgets/history/list_history_card.dart';
import 'list_history_screen.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final lists = state.status.listsWithHistory(state.lists);
    return PageBody(
      child: lists.isEmpty
          ? const EmptyStateSection(message: 'No completion history yet')
          : ListView.separated(
              itemCount: lists.length,
              separatorBuilder: (_, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) => ListHistoryCard(
                list: lists[index],
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => ListHistoryScreen(listId: lists[index].id),
                  ),
                ),
              ),
            ),
    );
  }
}
