import 'model_utils.dart';

class ProjectMemberModel {
  const ProjectMemberModel({
    required this.memberDocId,
    required this.projectId,
    required this.userId,
    required this.projectRole,
    required this.joinedAt,
  });

  final String memberDocId;
  final String projectId;
  final String userId;
  final String projectRole;
  final DateTime joinedAt;

  factory ProjectMemberModel.fromMap(
    Map<String, dynamic> map, [
    String? documentId,
  ]) {
    return ProjectMemberModel(
      memberDocId: documentId ?? map['memberDocId'] as String? ?? '',
      projectId: map['projectId'] as String? ?? '',
      userId: map['userId'] as String? ?? '',
      projectRole: map['projectRole'] as String? ?? 'member',
      joinedAt: ModelUtils.dateTimeFrom(map['joinedAt']),
    );
  }

  Map<String, dynamic> toMap() => {
    'memberDocId': memberDocId,
    'projectId': projectId,
    'userId': userId,
    'projectRole': projectRole,
    'joinedAt': ModelUtils.dateTimeTo(joinedAt),
  };
}
