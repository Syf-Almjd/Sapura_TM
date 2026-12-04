import 'package:flutter/material.dart';
import 'package:sapura_tm/src/data/remote/RemoteData_cubit/RemoteData_cubit.dart';

import '../../../Cubits/appNavi_cubit/navi_cubit.dart';
import '../../../Shared/Components.dart';
import '../Builders/TaskForm.dart';

class AddTaskPage extends StatelessWidget {
  const AddTaskPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create task')),
      body: TaskForm(
        submitLabel: 'Create task',
        onSubmit: (task) {
          RemoteDataCubit.get(context).addTask(task).then((_) {
            if (!context.mounted) return;
            showToast('Task created', context);
            NaviCubit.get(context).pop(context);
          });
        },
      ),
    );
  }
}
