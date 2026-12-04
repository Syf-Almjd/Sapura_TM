import 'package:flutter/material.dart';
import 'package:sapura_tm/src/config/theme/app_theme.dart';
import 'package:sapura_tm/src/data/remote/RemoteData_cubit/RemoteData_cubit.dart';
import 'package:sapura_tm/src/presentation/Cubits/appNavi_cubit/navi_cubit.dart';
import 'package:sapura_tm/src/presentation/Modules/Tasks/updateTasks/editTaskPage.dart';
import 'package:sapura_tm/src/presentation/Shared/Components.dart';

import '../../../../domain/models/TaskModel.dart';

class CardList extends StatelessWidget {
  final Task task;

  const CardList({super.key, required this.task});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final status = StatusStyle.of(task.status, scheme);
    final muted = text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant);
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 8, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(task.project,
                          style: text.labelLarge?.copyWith(
                              color: scheme.primary,
                              fontWeight: FontWeight.w700)),
                      const SizedBox(height: 4),
                      Text(task.task,
                          style: text.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Edit',
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () => NaviCubit.get(context)
                      .navigate(context, EditTaskPage(task: task)),
                ),
                IconButton(
                  tooltip: 'Delete',
                  icon: Icon(Icons.delete_outline_rounded,
                      color: scheme.onSurfaceVariant),
                  onPressed: () => showChoiceDialog(
                      context: context,
                      title: 'Delete task?',
                      content: 'This removes "${task.task}" for everyone.',
                      onYes: () => RemoteDataCubit.get(context).deleteTask(task)),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Row(
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                        color: status.background,
                        borderRadius: BorderRadius.circular(100)),
                    child: Text(task.status,
                        style: text.labelMedium?.copyWith(
                            color: status.foreground,
                            fontWeight: FontWeight.w600)),
                  ),
                  const SizedBox(width: 12),
                  Icon(Icons.person_outline_rounded,
                      size: 18, color: scheme.onSurfaceVariant),
                  const SizedBox(width: 4),
                  Expanded(
                      child: Text(task.assignedTo,
                          overflow: TextOverflow.ellipsis, style: muted)),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Icon(Icons.event_outlined,
                    size: 18, color: scheme.onSurfaceVariant),
                const SizedBox(width: 6),
                Text('${task.dateFrom}  to  ${task.dateTo}', style: muted),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
