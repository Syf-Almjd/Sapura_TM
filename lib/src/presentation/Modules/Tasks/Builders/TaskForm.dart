import 'package:flutter/material.dart';

import '../../../../data/task_source.dart';
import '../../../../domain/models/TaskModel.dart';
import '../../../Shared/Components.dart';
import '../../../Shared/WidgetBuilders.dart';

/// Shared create / edit form.
class TaskForm extends StatefulWidget {
  const TaskForm(
      {super.key,
      this.initial,
      required this.submitLabel,
      required this.onSubmit});

  final Task? initial;
  final String submitLabel;
  final void Function(Task task) onSubmit;

  @override
  State<TaskForm> createState() => _TaskFormState();
}

class _TaskFormState extends State<TaskForm> {
  final _formKey = GlobalKey<FormState>();
  late final _project = TextEditingController(text: widget.initial?.project);
  late final _task = TextEditingController(text: widget.initial?.task);
  late final _from = TextEditingController(text: widget.initial?.dateFrom);
  late final _to = TextEditingController(text: widget.initial?.dateTo);
  List<String> _statuses = [];
  List<String> _users = [];
  String? _status;
  String? _user;

  @override
  void initState() {
    super.initState();
    _status = widget.initial?.status;
    _user = widget.initial?.assignedTo;
    _load();
  }

  Future<void> _load() async {
    final statuses = await TaskSource.instance.statuses();
    final users = await TaskSource.instance.users();
    if (!mounted) return;
    setState(() {
      _statuses = {...statuses, if (_status != null) _status!}.toList();
      _users = {...users, if (_user != null) _user!}.toList();
      _status ??= _statuses.isEmpty ? null : _statuses.first;
      _user ??= _users.isEmpty ? null : _users.first;
    });
  }

  @override
  void dispose() {
    for (final c in [_project, _task, _from, _to]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickDate(TextEditingController c) async {
    final parsed = DateTime.tryParse(c.text);
    final picked = await showDatePicker(
      context: context,
      initialDate: parsed ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      c.text = picked.toIso8601String().substring(0, 10);
    }
  }

  String? _required(String? v) =>
      (v == null || v.trim().isEmpty) ? 'Required' : null;

  void _submit() {
    if (!validateForm(_formKey)) return;
    widget.onSubmit(Task(
      id: widget.initial?.id ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      project: _project.text.trim(),
      task: _task.text.trim(),
      assignedTo: _user ?? '',
      dateFrom: _from.text.trim(),
      dateTo: _to.text.trim(),
      status: _status ?? '',
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          TextFormField(
            controller: _project,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
                labelText: 'Project',
                prefixIcon: Icon(Icons.work_outline_rounded)),
            validator: _required,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _task,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
                labelText: 'Task', prefixIcon: Icon(Icons.task_alt_rounded)),
            validator: _required,
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            key: ValueKey('user-$_user-${_users.length}'),
            initialValue: _user,
            isExpanded: true,
            decoration: const InputDecoration(
                labelText: 'Assigned to',
                prefixIcon: Icon(Icons.person_outline_rounded)),
            items: [
              for (final u in _users) DropdownMenuItem(value: u, child: Text(u))
            ],
            onChanged: (v) => setState(() => _user = v),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _from,
                  readOnly: true,
                  onTap: () => _pickDate(_from),
                  decoration: const InputDecoration(
                      labelText: 'From',
                      prefixIcon: Icon(Icons.event_outlined)),
                  validator: _required,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  controller: _to,
                  readOnly: true,
                  onTap: () => _pickDate(_to),
                  decoration: const InputDecoration(
                      labelText: 'To',
                      prefixIcon: Icon(Icons.event_available_outlined)),
                  validator: _required,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            key: ValueKey('status-$_status-${_statuses.length}'),
            initialValue: _status,
            isExpanded: true,
            decoration: const InputDecoration(
                labelText: 'Status', prefixIcon: Icon(Icons.flag_outlined)),
            items: [
              for (final s in _statuses)
                DropdownMenuItem(value: s, child: Text(s))
            ],
            onChanged: (v) => setState(() => _status = v),
          ),
          const SizedBox(height: 28),
          loadButton(
              buttonText: widget.submitLabel,
              buttonWidth: double.infinity,
              onPressed: _submit),
        ],
      ),
    );
  }
}
