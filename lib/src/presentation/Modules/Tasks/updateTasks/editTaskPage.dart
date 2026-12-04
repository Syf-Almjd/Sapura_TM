import 'package:flutter/material.dart';
import 'package:sapura_tm/src/data/remote/RemoteData_cubit/RemoteData_cubit.dart';

import '../../../../domain/models/TaskModel.dart';
import '../../../Cubits/appNavi_cubit/navi_cubit.dart';
import '../../../Shared/Components.dart';
import '../Builders/TaskForm.dart';

class EditTaskPage extends StatelessWidget {
  final Task task;

  const EditTaskPage({super.key, required this.task});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit task')),
      body: TaskForm(
        initial: task,
        submitLabel: 'Save changes',
        onSubmit: (updated) {
          RemoteDataCubit.get(context).updateTask(updated).then((_) {
            if (!context.mounted) return;
            showToast('Task updated', context);
            NaviCubit.get(context).pop(context);
          });
        },
      ),
    );
  }
}
