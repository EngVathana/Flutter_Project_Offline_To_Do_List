import 'package:flutter/material.dart';

import '../shared/schedule_label.dart';

class DueDateField extends StatelessWidget {
  const DueDateField({
    super.key,
    required this.value,
    required this.onChanged,
    required this.firstDate,
    required this.lastDate,
    required this.requiredDate,
    required this.today,
  });
  final DateTime? value;
  final ValueChanged<DateTime?> onChanged;
  final DateTime firstDate, lastDate, today;
  final bool requiredDate;
  Future<void> _pick(BuildContext context) async {
    var initial = value ?? today;
    if (initial.isBefore(firstDate)) initial = firstDate;
    if (initial.isAfter(lastDate)) initial = lastDate;
    final date = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: firstDate,
      lastDate: lastDate,
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: ColorScheme.light(
            primary: Colors.blue[700]!,
            secondary: Colors.blue[700]!,
            surface: Colors.white,
            onSurface: Colors.black,
            error: Colors.red[900]!,
          ),
          textTheme: Theme.of(context).textTheme.copyWith(
            bodyMedium: const TextStyle(
              fontFamily: 'Roboto',
              fontSize: 16,
              color: Colors.black,
            ),
            bodyLarge: const TextStyle(
              fontFamily: 'Roboto',
              fontSize: 16,
              color: Colors.black,
            ),
            titleMedium: const TextStyle(
              fontFamily: 'Roboto',
              color: Colors.black,
              fontWeight: FontWeight.w600,
            ),
            titleLarge: const TextStyle(
              fontFamily: 'Roboto',
              color: Colors.black,
              fontWeight: FontWeight.bold,
            ),
            labelLarge: const TextStyle(
              fontFamily: 'Roboto',
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          textButtonTheme: TextButtonThemeData(
            style: TextButton.styleFrom(
              foregroundColor: Colors.blue[700]!,
              textStyle: const TextStyle(
                fontFamily: 'Roboto',
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          inputDecorationTheme: InputDecorationThemeData(
            filled: true,
            fillColor: Colors.grey[100]!,
            labelStyle: const TextStyle(color: Colors.blueGrey),
            floatingLabelStyle: TextStyle(
              color: Colors.blue[700]!,
              fontWeight: FontWeight.w600,
            ),
            helperStyle: const TextStyle(color: Colors.blueGrey),
            contentPadding: const EdgeInsets.all(12),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.blue[700]!, width: 1.5),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.red[900]!),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.red[900]!, width: 1.5),
            ),
          ),
        ),
        child: child!,
      ),
    );
    if (date != null && context.mounted) onChanged(date);
  }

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
      key: ValueKey(value),
      initialValue: value == null ? '' : formatDate(value!),
      readOnly: true,
      onTap: () => _pick(context),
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
        labelText: requiredDate ? 'Due Date' : 'Due Date (optional)',
        helperText: requiredDate
            ? '${formatDate(firstDate)} - ${formatDate(lastDate)}'
            : null,
        suffixIcon: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!requiredDate && value != null)
              IconButton(
                tooltip: 'Clear due date',
                onPressed: () => onChanged(null),
                icon: const Icon(Icons.clear),
              ),
            IconButton(
              tooltip: 'Choose due date',
              onPressed: () => _pick(context),
              icon: const Icon(Icons.calendar_today, size: 20),
            ),
          ],
        ),
      ),
      validator: (_) {
        final date = value;
        if (date == null) {
          return requiredDate ? 'Choose a due date.' : null;
        }
        if (date.isBefore(firstDate) || date.isAfter(lastDate)) {
          return 'Choose a date within the allowed range.';
        }
        return null;
      },
    ),
  );
}
