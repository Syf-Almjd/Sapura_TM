import 'package:flutter/material.dart';
import 'package:sapura_tm/src/presentation/Cubits/appNavi_cubit/navi_cubit.dart';

import '../Builders/TaskListView.dart';
import '../addTasks/addTasksPage.dart';

class TasksPage extends StatelessWidget {
  const TasksPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('All tasks')),
      body: const TaskListView(),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Create task',
        onPressed: () =>
            NaviCubit.get(context).navigate(context, const AddTaskPage()),
        child: const Icon(Icons.add_rounded),
      ),
    );
  }
}
