import 'package:flutter/material.dart';

import '../../../../data/task_source.dart';
import '../../../../domain/models/TaskModel.dart';
import 'CardList.dart';

/// Streams tasks, optionally filtered, with loading, empty and error states
/// and pull to refresh.
class TaskListView extends StatefulWidget {
  const TaskListView({super.key, this.query = ''});

  final String query;

  @override
  State<TaskListView> createState() => _TaskListViewState();
}

class _TaskListViewState extends State<TaskListView> {
  late Stream<List<Task>> _stream = TaskSource.instance.watchTasks();

  Future<void> _refresh() async {
    setState(() => _stream = TaskSource.instance.watchTasks());
    await _stream.first.catchError((_) => <Task>[]);
  }

  bool _matches(Task t) {
    final q = widget.query.trim().toLowerCase();
    if (q.isEmpty) return true;
    return [t.task, t.project, t.assignedTo, t.status]
        .any((v) => v.toLowerCase().contains(q));
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Task>>(
      stream: _stream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return _Message(
            icon: Icons.cloud_off_rounded,
            title: 'Could not load tasks',
            body: 'Check your connection and try again.',
            action: FilledButton.tonal(
                style: FilledButton.styleFrom(
                    minimumSize: const Size(140, 48)),
                onPressed: () =>
                    setState(() => _stream = TaskSource.instance.watchTasks()),
                child: const Text('Retry')),
          );
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final tasks = snapshot.data!.where(_matches).toList();
        if (tasks.isEmpty) {
          final searching = widget.query.trim().isNotEmpty;
          return _Message(
            icon: searching ? Icons.search_off_rounded : Icons.inbox_outlined,
            title: searching ? 'No matching tasks' : 'No tasks yet',
            body: searching
                ? 'Nothing matches "${widget.query.trim()}".'
                : 'Create a task and it will show up here.',
          );
        }
        return RefreshIndicator(
          onRefresh: _refresh,
          child: ListView.separated(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 96),
            itemCount: tasks.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, i) => CardList(task: tasks[i]),
          ),
        );
      },
    );
  }
}

class _Message extends StatelessWidget {
  const _Message(
      {required this.icon, required this.title, required this.body, this.action});

  final IconData icon;
  final String title;
  final String body;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: scheme.onSurfaceVariant),
            const SizedBox(height: 16),
            Text(title,
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            Text(body,
                textAlign: TextAlign.center,
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(color: scheme.onSurfaceVariant)),
            if (action != null) ...[const SizedBox(height: 20), action!],
          ],
        ),
      ),
    );
  }
}
