import 'model_utils.dart';

class MilestoneModel {
  const MilestoneModel({
    required this.milestoneId,
    required this.projectId,
    required this.title,
    required this.dueDate,
    required this.status,
  });

  final String milestoneId;
  final String projectId;
  final String title;
  final DateTime dueDate;
  final String status;

  factory MilestoneModel.fromMap(
    Map<String, dynamic> map, [
    String? documentId,
  ]) {
    return MilestoneModel(
      milestoneId: documentId ?? map['milestoneId'] as String? ?? '',
      projectId: map['projectId'] as String? ?? '',
      title: map['title'] as String? ?? '',
      dueDate: ModelUtils.dateTimeFrom(map['dueDate']),
      status: map['status'] as String? ?? 'pending',
    );
  }

  Map<String, dynamic> toMap() => {
    'milestoneId': milestoneId,
    'projectId': projectId,
    'title': title,
    'dueDate': ModelUtils.dateTimeTo(dueDate),
    'status': status,
  };
}
