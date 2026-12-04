import 'package:flutter/material.dart';

import '../Builders/TaskListView.dart';

class SearchTasks extends StatelessWidget {
  final String taskName;

  const SearchTasks({super.key, required this.taskName});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Results for "$taskName"')),
      body: TaskListView(query: taskName),
    );
  }
}
