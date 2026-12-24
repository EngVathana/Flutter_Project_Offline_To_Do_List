import 'package:flutter/material.dart';

import '../app_state.dart';
import '../widgets/shared/app_button.dart';
import '../widgets/shared/empty_state_section.dart';
import '../widgets/history/outcome_card.dart';

class ListHistoryScreen extends StatelessWidget {
  const ListHistoryScreen({super.key, required this.listId});
  final String listId;
  @override
  Widget build(BuildContext context) {
    final list = AppScope.of(context).listById(listId);
    final history = list?.history ?? [];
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
        title: const Text('Completion History'),
      ),
      body: PageBody(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              list?.name ?? 'List unavailable',
              style: const TextStyle(
                fontFamily: 'Roboto',
                color: Colors.black,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Task outcomes',
              style: TextStyle(
                fontFamily: 'Roboto',
                fontSize: 16,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 24),
            Expanded(
              child: history.isEmpty
                  ? const EmptyStateSection(
                      message: 'No completion history yet',
                    )
                  : ListView.separated(
                      itemCount: history.length,
                      separatorBuilder: (_, index) =>
                          const SizedBox(height: 12),
                      itemBuilder: (_, index) =>
                          OutcomeCard(record: history[index]),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
