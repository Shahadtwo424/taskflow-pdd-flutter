import 'model_utils.dart';

class ProjectModel {
  const ProjectModel({
    required this.projectId,
    required this.workspaceId,
    required this.categoryId,
    required this.title,
    required this.description,
    required this.leadId,
    required this.totalBudget,
    required this.spentBudget,
    required this.status,
    required this.deadline,
    required this.createdAt,
  });

  final String projectId;
  final String workspaceId;
  final String categoryId;
  final String title;
  final String description;
  final String leadId;
  final double totalBudget;
  final double spentBudget;
  final String status;
  final DateTime deadline;
  final DateTime createdAt;

  factory ProjectModel.fromMap(Map<String, dynamic> map, [String? documentId]) {
    return ProjectModel(
      projectId: documentId ?? map['projectId'] as String? ?? '',
      workspaceId: map['workspaceId'] as String? ?? '',
      categoryId: map['categoryId'] as String? ?? '',
      title: map['title'] as String? ?? '',
      description: map['description'] as String? ?? '',
      leadId: map['leadId'] as String? ?? '',
      totalBudget: ModelUtils.doubleFrom(map['totalBudget']),
      spentBudget: ModelUtils.doubleFrom(map['spentBudget']),
      status: map['status'] as String? ?? 'active',
      deadline: ModelUtils.dateTimeFrom(map['deadline']),
      createdAt: ModelUtils.dateTimeFrom(map['createdAt']),
    );
  }

  Map<String, dynamic> toMap() => {
    'projectId': projectId,
    'workspaceId': workspaceId,
    'categoryId': categoryId,
    'title': title,
    'description': description,
    'leadId': leadId,
    'totalBudget': totalBudget,
    'spentBudget': spentBudget,
    'status': status,
    'deadline': ModelUtils.dateTimeTo(deadline),
    'createdAt': ModelUtils.dateTimeTo(createdAt),
  };
}
