import 'package:flutter/material.dart';

class PriorityField extends StatelessWidget {
  const PriorityField({
    super.key,
    required this.value,
    required this.onChanged,
  });
  final String value;
  final ValueChanged<String> onChanged;
  @override
  Widget build(BuildContext context) => DropdownButtonFormField<String>(
    style: const TextStyle(
      fontFamily: 'Roboto',
      fontSize: 16,
      color: Colors.black,
      fontWeight: FontWeight.w600,
    ),
    dropdownColor: Colors.white,
    initialValue: value,
    decoration: InputDecoration(
      filled: true,
      fillColor: Colors.grey[100]!,
      labelStyle: const TextStyle(fontFamily: 'Roboto', color: Colors.blueGrey),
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
      labelText: 'Priority',
    ),
    items: [
      for (final priority in ['Low', 'Medium', 'High'])
        DropdownMenuItem(value: priority, child: Text(priority)),
    ],
    onChanged: (next) {
      if (next != null) onChanged(next);
    },
  );
}
