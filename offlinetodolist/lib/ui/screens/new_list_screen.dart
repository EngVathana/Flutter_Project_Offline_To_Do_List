import 'package:flutter/material.dart';

import '../../model/repeat_frequency.dart';
import '../app_state.dart';
import '../widgets/shared/app_button.dart';
import '../widgets/shared/name_field.dart';
import '../widgets/shared/form_actions_section.dart';
import '../widgets/shared/schedule_label.dart';
import '../widgets/lists/repeat_option_tile.dart';

class NewListScreen extends StatefulWidget {
  const NewListScreen({super.key, this.listId});
  final String? listId;
  @override
  State<NewListScreen> createState() => _NewListScreenState();
}

class _NewListScreenState extends State<NewListScreen> {
  final form = GlobalKey<FormState>();
  final name = TextEditingController();
  RepeatFrequency frequency = RepeatFrequency.none;
  bool filled = false, submitting = false;
  String? error;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!filled) {
      final existing = widget.listId == null
          ? null
          : AppScope.of(context).listById(widget.listId!);
      if (existing != null) {
        name.text = existing.name;
        frequency = existing.repeatRule.frequency;
      }
      filled = true;
    }
  }

  @override
  void dispose() {
    name.dispose();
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
        if (widget.listId == null) {
          state.forms.createList(
            lists: draft,
            name: name.text,
            frequency: frequency,
            createdOn: state.clock(),
          );
        } else {
          state.forms.renameList(
            lists: draft,
            listId: widget.listId!,
            newName: name.text,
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
    final renaming = widget.listId != null;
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
          title: const Text('My Lists'),
        ),
        body: PageBody(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  renaming ? 'Rename List' : 'New List',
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
                        NameField(
                          label: 'List Name',
                          controller: name,
                          validator: (value) {
                            final trimmed = (value ?? '').trim();
                            if (trimmed.isEmpty) return 'Name cannot be empty.';
                            if (state.lists.any(
                              (list) =>
                                  list.id != widget.listId &&
                                  list.name.toLowerCase() ==
                                      trimmed.toLowerCase(),
                            )) {
                              return 'A list with this name already exists.';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        if (renaming)
                          ScheduleLabel(
                            frequency: frequency,
                            labelPrefix: 'Repeat schedule: ',
                          )
                        else ...[
                          const Text(
                            'Repeat schedule',
                            style: TextStyle(
                              fontFamily: 'Roboto',
                              fontSize: 16,
                              color: Colors.black,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),
                          for (final option in RepeatFrequency.values)
                            RepeatOptionTile(
                              frequency: option,
                              selected: frequency == option,
                              onTap: () => setState(() => frequency = option),
                            ),
                        ],
                        if (error != null)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 12),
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
                          submitLabel: renaming ? 'Save Name' : 'Create List',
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
