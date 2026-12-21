import 'model_utils.dart';

class TaskModel {
  const TaskModel({
    required this.taskId,
    required this.projectId,
    required this.milestoneId,
    required this.assignedTo,
    required this.title,
    required this.description,
    required this.priority,
    required this.status,
    required this.rejectionReason,
    required this.dueDate,
    required this.createdAt,
  });

  final String taskId;
  final String projectId;
  final String? milestoneId;
  final String assignedTo;
  final String title;
  final String description;
  final String priority;
  final String status;
  final String? rejectionReason;
  final DateTime dueDate;
  final DateTime createdAt;

  factory TaskModel.fromMap(Map<String, dynamic> map, [String? documentId]) {
    return TaskModel(
      taskId: documentId ?? map['taskId'] as String? ?? '',
      projectId: map['projectId'] as String? ?? '',
      milestoneId: map['milestoneId'] as String?,
      assignedTo: map['assignedTo'] as String? ?? '',
      title: map['title'] as String? ?? '',
      description: map['description'] as String? ?? '',
      priority: map['priority'] as String? ?? 'medium',
      status: map['status'] as String? ?? 'pending',
      rejectionReason: map['rejectionReason'] as String?,
      dueDate: ModelUtils.dateTimeFrom(map['dueDate']),
      createdAt: ModelUtils.dateTimeFrom(map['createdAt']),
    );
  }

  Map<String, dynamic> toMap() => {
    'taskId': taskId,
    'projectId': projectId,
    'milestoneId': milestoneId,
    'assignedTo': assignedTo,
    'title': title,
    'description': description,
    'priority': priority,
    'status': status,
    'rejectionReason': rejectionReason,
    'dueDate': ModelUtils.dateTimeTo(dueDate),
    'createdAt': ModelUtils.dateTimeTo(createdAt),
  };
}
