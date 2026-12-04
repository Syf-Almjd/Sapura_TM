import 'package:cloud_firestore/cloud_firestore.dart';

import '../config/utils/managers/app_constants.dart';
import '../config/utils/managers/app_strings.dart';
import '../domain/models/TaskModel.dart';

/// Read side of the task data. Pages read through [TaskSource.instance] so
/// tests can swap in fake data without starting Firebase.
abstract class TaskSource {
  static TaskSource instance = FirestoreTaskSource();

  Stream<List<Task>> watchTasks();
  Future<List<String>> statuses();
  Future<List<String>> users();
}

class FirestoreTaskSource implements TaskSource {
  @override
  Stream<List<Task>> watchTasks() => FirebaseFirestore.instance
      .collection(AppConstants.taskCollection)
      .snapshots()
      .map((s) => s.docs.map((d) => Task.fromMap(d.data())).toList());

  @override
  Future<List<String>> statuses() async {
    try {
      final data = await FirebaseFirestore.instance
          .collection(AppConstants.statusCollection)
          .get();
      final list = data.docs.map((d) => d.id).toList();
      return list.isEmpty ? AppStrings.defaultStatus : list;
    } catch (_) {
      return AppStrings.defaultStatus;
    }
  }

  @override
  Future<List<String>> users() async {
    try {
      final data = await FirebaseFirestore.instance
          .collection(AppConstants.usersCollection)
          .get();
      final list = data.docs.map((d) => d.id).toList();
      return list.isEmpty ? AppStrings.defaultUser : list;
    } catch (_) {
      return AppStrings.defaultUser;
    }
  }
}
