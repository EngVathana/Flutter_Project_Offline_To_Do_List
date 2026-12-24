import 'package:flutter/material.dart';

import 'app_button.dart';

class FormActionsSection extends StatelessWidget {
  const FormActionsSection({
    super.key,
    required this.submitLabel,
    required this.onCancel,
    required this.onSubmit,
    this.busy = false,
  });
  final String submitLabel;
  final VoidCallback onCancel;
  final VoidCallback onSubmit;
  final bool busy;
  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerRight,
    child: Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        AppButton(label: 'Cancel', onPressed: onCancel, enabled: !busy),
        AppButton(
          label: busy ? 'Saving...' : submitLabel,
          isPrimary: true,
          onPressed: onSubmit,
          enabled: !busy,
        ),
      ],
    ),
  );
}
