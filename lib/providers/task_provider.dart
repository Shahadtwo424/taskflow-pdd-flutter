import 'package:flutter/foundation.dart';

import '../core/utils/error_handler.dart';
import '../models/subtask_model.dart';
import '../models/task_comment_model.dart';
import '../models/task_dependency_model.dart';
import '../models/task_model.dart';
import '../repositories/task_repository.dart';

class TaskProvider extends ChangeNotifier {
  TaskProvider({TaskRepository? repository})
    : _repository = repository ?? TaskRepository();

  final TaskRepository _repository;
  bool _isLoading = false;
  String? _errorMessage;
  String _statusFilter = 'all';
  String _priorityFilter = 'all';

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get statusFilter => _statusFilter;
  String get priorityFilter => _priorityFilter;

  void setStatusFilter(String value) {
    _statusFilter = value;
    notifyListeners();
  }

  void setPriorityFilter(String value) {
    _priorityFilter = value;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
  }

  void refresh() => notifyListeners();

  List<TaskModel> filterTasks(List<TaskModel> tasks) {
    var result = tasks;
    if (_statusFilter != 'all') {
      result = result.where((task) => task.status == _statusFilter).toList();
    }
    if (_priorityFilter != 'all') {
      result = result
          .where((task) => task.priority == _priorityFilter)
          .toList();
    }
    return result;
  }

  Stream<List<TaskModel>> watchTasks({String? projectId, String? assignedTo}) =>
      _repository.watchTasks(projectId: projectId, assignedTo: assignedTo);
  Stream<TaskModel?> watchTask(String taskId) => _repository.watchTask(taskId);
  Stream<List<SubtaskModel>> watchSubtasks(String taskId) =>
      _repository.watchSubtasks(taskId);
  Stream<List<TaskDependencyModel>> watchDependencies(String taskId) =>
      _repository.watchDependencies(taskId);
  Stream<List<TaskCommentModel>> watchComments(String taskId) =>
      _repository.watchComments(taskId);

  Future<bool> createTask(TaskModel task, {String? dependsOnTaskId}) => _run(
    () => _repository.createTask(task, dependsOnTaskId: dependsOnTaskId),
  );
  Future<bool> updateTask(TaskModel task) =>
      _run(() => _repository.updateTask(task));
  Future<bool> deleteTask(String taskId) =>
      _run(() => _repository.deleteTask(taskId));
  Future<bool> setTaskStatus({
    required TaskModel task,
    required String status,
    String? rejectionReason,
  }) => _run(
    () => _repository.setTaskStatus(
      task: task,
      status: status,
      rejectionReason: rejectionReason,
    ),
  );
  Future<bool> createSubtask(SubtaskModel subtask) =>
      _run(() => _repository.createSubtask(subtask));
  Future<bool> updateSubtask(SubtaskModel subtask) =>
      _run(() => _repository.updateSubtask(subtask));
  Future<bool> deleteSubtask(String subtaskId) =>
      _run(() => _repository.deleteSubtask(subtaskId));
  Future<bool> createDependency(TaskDependencyModel dependency) =>
      _run(() => _repository.createDependency(dependency));
  Future<bool> deleteDependency(String dependencyId) =>
      _run(() => _repository.deleteDependency(dependencyId));
  Future<bool> createComment(TaskCommentModel comment) =>
      _run(() => _repository.createComment(comment));
  Future<bool> updateComment(TaskCommentModel comment) =>
      _run(() => _repository.updateComment(comment));
  Future<bool> deleteComment(String commentId) =>
      _run(() => _repository.deleteComment(commentId));

  Future<bool> _run(Future<void> Function() action) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await action();
      return true;
    } catch (error) {
      if (error is StateError || error is ArgumentError) {
        _errorMessage = error
            .toString()
            .replaceFirst('Bad state: ', '')
            .replaceFirst('Invalid argument(s): ', '');
      } else {
        _errorMessage = ErrorHandler.from(error);
      }
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
