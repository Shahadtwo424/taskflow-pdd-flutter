import 'model_utils.dart';

class TimeLogModel {
  const TimeLogModel({
    required this.logId,
    required this.taskId,
    required this.projectId,
    required this.userId,
    required this.hours,
    required this.calculatedCost,
    required this.approvalStatus,
    required this.loggedAt,
  });

  final String logId;
  final String taskId;
  final String projectId;
  final String userId;
  final double hours;
  final double calculatedCost;
  final String approvalStatus;
  final DateTime loggedAt;

  factory TimeLogModel.fromMap(Map<String, dynamic> map, [String? documentId]) {
    return TimeLogModel(
      logId: documentId ?? map['logId'] as String? ?? '',
      taskId: map['taskId'] as String? ?? '',
      projectId: map['projectId'] as String? ?? '',
      userId: map['userId'] as String? ?? '',
      hours: ModelUtils.doubleFrom(map['hours']),
      calculatedCost: ModelUtils.doubleFrom(map['calculatedCost']),
      approvalStatus: map['approvalStatus'] as String? ?? 'pending',
      loggedAt: ModelUtils.dateTimeFrom(map['loggedAt']),
    );
  }

  Map<String, dynamic> toMap() => {
    'logId': logId,
    'taskId': taskId,
    'projectId': projectId,
    'userId': userId,
    'hours': hours,
    'calculatedCost': calculatedCost,
    'approvalStatus': approvalStatus,
    'loggedAt': ModelUtils.dateTimeTo(loggedAt),
  };
}
