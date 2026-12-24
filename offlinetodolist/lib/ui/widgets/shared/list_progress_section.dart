import 'package:flutter/material.dart';

class ListProgressSection extends StatelessWidget {
  const ListProgressSection({
    super.key,
    required this.completedCount,
    required this.totalCount,
    this.periodLabel = '',
    this.showProgressBar = false,
  });
  final int completedCount;
  final int totalCount;
  final String periodLabel;
  final bool showProgressBar;
  @override
  Widget build(BuildContext context) {
    final fraction = totalCount == 0 ? 0.0 : completedCount / totalCount;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$completedCount of $totalCount complete - ${(fraction * 100).round()}%${periodLabel.isEmpty ? '' : ' - $periodLabel'}',
          style: const TextStyle(
            fontFamily: 'Roboto',
            fontSize: 16,
            color: Colors.blueGrey,
          ),
        ),
        if (showProgressBar)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Container(
              height: 7,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.blueGrey[100]!),
                borderRadius: BorderRadius.circular(3),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(3),
                child: LinearProgressIndicator(
                  value: fraction,
                  minHeight: 6,
                  backgroundColor: Colors.blueGrey[100]!,
                  color: Colors.blue[700]!,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
