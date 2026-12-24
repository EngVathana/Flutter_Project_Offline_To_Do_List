import 'package:flutter/material.dart';

import 'app_button.dart';

class DeleteConfirmationDialog extends StatelessWidget {
  const DeleteConfirmationDialog({
    super.key,
    required this.title,
    required this.message,
    required this.confirmLabel,
  });
  final String title;
  final String message;
  final String confirmLabel;
  static Future<bool> confirm(
    BuildContext context, {
    required String title,
    required String message,
    required String confirmLabel,
  }) async =>
      await showDialog<bool>(
        context: context,
        builder: (_) => DeleteConfirmationDialog(
          title: title,
          message: message,
          confirmLabel: confirmLabel,
        ),
      ) ??
      false;
  @override
  Widget build(BuildContext context) => AlertDialog(
    backgroundColor: Colors.white,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: BorderSide(color: Colors.grey[300]!),
    ),
    title: Text(
      title,
      style: const TextStyle(
        fontFamily: 'Roboto',
        fontSize: 20,
        color: Colors.black,
        fontWeight: FontWeight.bold,
      ),
    ),
    content: Text(
      message,
      style: const TextStyle(
        fontFamily: 'Roboto',
        fontSize: 16,
        color: Colors.blueGrey,
      ),
    ),
    actions: [
      AppButton(
        label: 'Cancel',
        onPressed: () => Navigator.pop(context, false),
      ),
      AppButton(
        label: confirmLabel,
        isDestructive: true,
        onPressed: () => Navigator.pop(context, true),
      ),
    ],
  );
}
