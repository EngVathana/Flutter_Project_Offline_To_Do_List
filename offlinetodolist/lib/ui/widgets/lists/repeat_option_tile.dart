import 'package:flutter/material.dart';

import '../../../model/repeat_frequency.dart';
import '../shared/schedule_label.dart';

class RepeatOptionTile extends StatelessWidget {
  const RepeatOptionTile({
    super.key,
    required this.frequency,
    required this.selected,
    required this.onTap,
  });
  final RepeatFrequency frequency;
  final bool selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Semantics(
      checked: selected,
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: selected ? Colors.blue[100]! : Colors.grey[100]!,
            border: Border.all(
              color: selected ? Colors.blue[700]! : Colors.grey[300]!,
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      scheduleName(frequency),
                      style: const TextStyle(
                        fontFamily: 'Roboto',
                        color: Colors.black,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      switch (frequency) {
                        RepeatFrequency.none => 'One-time tasks',
                        RepeatFrequency.daily =>
                          'A fresh set of tasks every day',
                        RepeatFrequency.weekly =>
                          'A fresh set of tasks every week',
                      },
                      style: const TextStyle(
                        fontFamily: 'Roboto',
                        fontSize: 13,
                        color: Colors.blueGrey,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                selected
                    ? Icons.radio_button_checked
                    : Icons.radio_button_unchecked,
                size: 30,
                color: selected ? Colors.blue[700]! : Colors.blueGrey,
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
