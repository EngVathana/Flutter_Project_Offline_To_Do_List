import 'package:flutter/material.dart';

import '../../../model/repeat_frequency.dart';
import '../shared/schedule_label.dart';

class RepeatFilterBar extends StatelessWidget {
  const RepeatFilterBar({
    super.key,
    required this.selected,
    required this.onChanged,
  });
  final RepeatFrequency? selected;
  final ValueChanged<RepeatFrequency?> onChanged;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(2),
    decoration: BoxDecoration(
      color: Colors.blueGrey[100]!,
      border: Border.all(color: Colors.grey[300]!),
      borderRadius: BorderRadius.circular(10),
    ),
    child: Row(
      children: [
        for (final frequency in <RepeatFrequency?>[
          null,
          ...RepeatFrequency.values,
        ])
          Expanded(
            child: Semantics(
              selected: frequency == selected,
              child: TextButton(
                style: TextButton.styleFrom(
                  foregroundColor: selected == frequency
                      ? Colors.blue[700]!
                      : Colors.blueGrey,
                  backgroundColor: selected == frequency
                      ? Colors.white
                      : Colors.transparent,
                  textStyle: TextStyle(
                    fontFamily: 'Roboto',
                    fontSize: 14,
                    fontWeight: selected == frequency
                        ? FontWeight.w700
                        : FontWeight.w500,
                  ),
                ),
                onPressed: () => onChanged(frequency),
                child: Text(
                  frequency == null ? 'All' : scheduleName(frequency),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}
