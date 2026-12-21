import 'model_utils.dart';

class SubtaskModel {
  const SubtaskModel({
    required this.subtaskId,
    required this.taskId,
    required this.title,
    required this.isCompleted,
    required this.createdAt,
  });

  final String subtaskId;
  final String taskId;
  final String title;
  final bool isCompleted;
  final DateTime createdAt;

  factory SubtaskModel.fromMap(Map<String, dynamic> map, [String? documentId]) {
    return SubtaskModel(
      subtaskId: documentId ?? map['subtaskId'] as String? ?? '',
      taskId: map['taskId'] as String? ?? '',
      title: map['title'] as String? ?? '',
      isCompleted: map['isCompleted'] as bool? ?? false,
      createdAt: ModelUtils.dateTimeFrom(map['createdAt']),
    );
  }

  Map<String, dynamic> toMap() => {
    'subtaskId': subtaskId,
    'taskId': taskId,
    'title': title,
    'isCompleted': isCompleted,
    'createdAt': ModelUtils.dateTimeTo(createdAt),
  };
}
