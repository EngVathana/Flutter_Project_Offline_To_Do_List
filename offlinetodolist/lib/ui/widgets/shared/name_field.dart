import 'package:flutter/material.dart';

class NameField extends StatelessWidget {
  const NameField({
    super.key,
    required this.label,
    required this.controller,
    this.validator,
  });
  final String label;
  final TextEditingController controller;
  final String? Function(String?)? validator;
  @override
  Widget build(BuildContext context) => TextSelectionTheme(
    data: TextSelectionThemeData(
      cursorColor: Colors.blue[700]!,
      selectionColor: Colors.blue[100]!,
      selectionHandleColor: Colors.blue[700]!,
    ),
    child: TextFormField(
      style: const TextStyle(
        fontFamily: 'Roboto',
        fontSize: 16,
        color: Colors.black,
        fontWeight: FontWeight.w600,
      ),
      cursorColor: Colors.blue[700]!,
      controller: controller,
      decoration: InputDecoration(
        filled: true,
        fillColor: Colors.grey[100]!,
        labelStyle: const TextStyle(
          fontFamily: 'Roboto',
          color: Colors.blueGrey,
        ),
        floatingLabelStyle: TextStyle(
          fontFamily: 'Roboto',
          color: Colors.blue[700]!,
          fontWeight: FontWeight.w600,
        ),
        helperStyle: const TextStyle(
          fontFamily: 'Roboto',
          color: Colors.blueGrey,
        ),
        errorStyle: TextStyle(fontFamily: 'Roboto', color: Colors.red[900]!),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey[300]!, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey[300]!, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.blue[700]!, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.red[900]!, width: 1),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.red[900]!, width: 1.5),
        ),
        contentPadding: const EdgeInsets.all(12),
        labelText: label,
      ),
      textCapitalization: TextCapitalization.sentences,
      validator:
          validator ??
          (value) =>
              (value ?? '').trim().isEmpty ? 'Name cannot be empty.' : null,
    ),
  );
}
