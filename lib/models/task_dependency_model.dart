import 'model_utils.dart';

class TaskDependencyModel {
  const TaskDependencyModel({
    required this.dependencyId,
    required this.taskId,
    required this.dependsOnTaskId,
    required this.createdAt,
  });

  final String dependencyId;
  final String taskId;
  final String dependsOnTaskId;
  final DateTime createdAt;

  factory TaskDependencyModel.fromMap(
    Map<String, dynamic> map, [
    String? documentId,
  ]) {
    return TaskDependencyModel(
      dependencyId: documentId ?? map['dependencyId'] as String? ?? '',
      taskId: map['taskId'] as String? ?? '',
      dependsOnTaskId: map['dependsOnTaskId'] as String? ?? '',
      createdAt: ModelUtils.dateTimeFrom(map['createdAt']),
    );
  }

  Map<String, dynamic> toMap() => {
    'dependencyId': dependencyId,
    'taskId': taskId,
    'dependsOnTaskId': dependsOnTaskId,
    'createdAt': ModelUtils.dateTimeTo(createdAt),
  };
}
