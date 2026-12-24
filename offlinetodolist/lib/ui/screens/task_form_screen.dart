import 'package:flutter/material.dart';

import '../../model/repeat_frequency.dart';
import '../app_state.dart';
import '../widgets/shared/app_button.dart';
import '../widgets/shared/name_field.dart';
import '../widgets/shared/form_actions_section.dart';
import '../widgets/shared/schedule_label.dart';
import '../widgets/tasks/priority_field.dart';
import '../widgets/tasks/due_date_field.dart';

class TaskFormScreen extends StatefulWidget {
  const TaskFormScreen({super.key, required this.listId, this.taskId});
  final String listId;
  final String? taskId;
  @override
  State<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends State<TaskFormScreen> {
  final form = GlobalKey<FormState>();
  final name = TextEditingController(), description = TextEditingController();
  String priority = 'Medium';
  DateTime? dueDate;
  String? error;
  bool filled = false, submitting = false;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!filled) {
      final list = AppScope.of(context).listById(widget.listId);
      if (widget.taskId != null && list != null) {
        for (final task in list.tasks) {
          if (task.id == widget.taskId) {
            name.text = task.title;
            description.text = task.description ?? '';
            priority = task.priority;
            dueDate = task.dueDate;
            break;
          }
        }
      }
      filled = true;
    }
  }

  @override
  void dispose() {
    name.dispose();
    description.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (submitting || !form.currentState!.validate()) return;
    final state = AppScope.of(context);
    setState(() {
      submitting = true;
      error = null;
    });
    try {
      await state.change((draft) {
        final list = draft.firstWhere((item) => item.id == widget.listId);
        final deadline = list.repeatRule.frequency == RepeatFrequency.daily
            ? null
            : dueDate;
        if (widget.taskId == null) {
          state.forms.addTask(
            list: list,
            title: name.text,
            description: description.text,
            priority: priority,
            dueDate: deadline,
            today: state.clock(),
          );
        } else {
          state.forms.editTask(
            list: list,
            taskId: widget.taskId!,
            title: name.text,
            description: description.text,
            priority: priority,
            dueDate: deadline,
            today: state.clock(),
          );
        }
      });
      if (mounted) {
        setState(() => submitting = false);
        Navigator.pop(context);
      }
    } catch (failure) {
      if (mounted) {
        setState(() {
          error = formError(failure);
          submitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final list = state.listById(widget.listId);
    if (list == null) {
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
        ),
        body: const Center(
          child: Text(
            'This list is no longer available.',
            style: TextStyle(
              fontFamily: 'Roboto',
              fontSize: 16,
              color: Colors.black,
            ),
          ),
        ),
      );
    }
    final weekly = list.repeatRule.frequency == RepeatFrequency.weekly;
    final daily = list.repeatRule.frequency == RepeatFrequency.daily;
    final period = state.status.currentPeriod(list, state.clock()) ?? 1;
    final origin = list.createdOn;
    final start = DateTime(
      origin.year,
      origin.month,
      origin.day + (period - 1) * 7,
    );
    final end = DateTime(start.year, start.month, start.day + 6);
    return PopScope(
      canPop: !submitting,
      child: Scaffold(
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
          title: Text(list.name),
        ),
        body: PageBody(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.taskId == null ? 'Add Task' : 'Edit Task',
                  style: const TextStyle(
                    fontFamily: 'Roboto',
                    color: Colors.black,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 24),
                Panel(
                  child: Form(
                    key: form,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        NameField(label: 'Task Name', controller: name),
                        const SizedBox(height: 16),
                        TextSelectionTheme(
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
                            controller: description,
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
                              errorStyle: TextStyle(
                                fontFamily: 'Roboto',
                                color: Colors.red[900]!,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(
                                  color: Colors.grey[300]!,
                                  width: 1,
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(
                                  color: Colors.grey[300]!,
                                  width: 1,
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(
                                  color: Colors.blue[700]!,
                                  width: 1.5,
                                ),
                              ),
                              errorBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(
                                  color: Colors.red[900]!,
                                  width: 1,
                                ),
                              ),
                              focusedErrorBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(
                                  color: Colors.red[900]!,
                                  width: 1.5,
                                ),
                              ),
                              contentPadding: const EdgeInsets.all(12),
                              labelText: 'Description (optional)',
                            ),
                            minLines: 3,
                            maxLines: 6,
                          ),
                        ),
                        const SizedBox(height: 16),
                        PriorityField(
                          value: priority,
                          onChanged: (value) =>
                              setState(() => priority = value),
                        ),
                        const SizedBox(height: 16),
                        ScheduleLabel(
                          frequency: list.repeatRule.frequency,
                          labelPrefix: 'List repeat: ',
                        ),
                        if (!daily) ...[
                          const SizedBox(height: 16),
                          DueDateField(
                            value: dueDate,
                            onChanged: (value) =>
                                setState(() => dueDate = value),
                            firstDate: weekly ? start : DateTime(1),
                            lastDate: weekly ? end : DateTime(9999, 12, 31),
                            requiredDate: weekly,
                            today: state.clock(),
                          ),
                        ],
                        if (error != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 12),
                            child: Text(
                              error!,
                              style: const TextStyle(
                                fontFamily: 'Roboto',
                                fontSize: 16,
                                color: Colors.red,
                              ),
                            ),
                          ),
                        const SizedBox(height: 24),
                        FormActionsSection(
                          submitLabel: widget.taskId == null
                              ? 'Create Task'
                              : 'Save Task',
                          busy: submitting || state.busy,
                          onCancel: () => Navigator.pop(context),
                          onSubmit: submit,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
