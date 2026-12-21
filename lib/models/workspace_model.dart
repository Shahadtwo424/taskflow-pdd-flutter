import 'model_utils.dart';

class WorkspaceModel {
  const WorkspaceModel({
    required this.workspaceId,
    required this.name,
    required this.description,
    required this.createdBy,
    required this.createdAt,
  });

  final String workspaceId;
  final String name;
  final String description;
  final String createdBy;
  final DateTime createdAt;

  factory WorkspaceModel.fromMap(
    Map<String, dynamic> map, [
    String? documentId,
  ]) {
    return WorkspaceModel(
      workspaceId: documentId ?? map['workspaceId'] as String? ?? '',
      name: map['name'] as String? ?? '',
      description: map['description'] as String? ?? '',
      createdBy: map['createdBy'] as String? ?? '',
      createdAt: ModelUtils.dateTimeFrom(map['createdAt']),
    );
  }

  Map<String, dynamic> toMap() => {
    'workspaceId': workspaceId,
    'name': name,
    'description': description,
    'createdBy': createdBy,
    'createdAt': ModelUtils.dateTimeTo(createdAt),
  };
}
