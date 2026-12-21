import 'model_utils.dart';

class ActivityLogModel {
  const ActivityLogModel({
    required this.activityId,
    required this.userId,
    required this.action,
    required this.targetCollection,
    required this.targetId,
    required this.timestamp,
  });

  final String activityId;
  final String userId;
  final String action;
  final String targetCollection;
  final String targetId;
  final DateTime timestamp;

  factory ActivityLogModel.fromMap(
    Map<String, dynamic> map, [
    String? documentId,
  ]) {
    return ActivityLogModel(
      activityId: documentId ?? map['activityId'] as String? ?? '',
      userId: map['userId'] as String? ?? '',
      action: map['action'] as String? ?? '',
      targetCollection: map['targetCollection'] as String? ?? '',
      targetId: map['targetId'] as String? ?? '',
      timestamp: ModelUtils.dateTimeFrom(map['timestamp']),
    );
  }

  Map<String, dynamic> toMap() => {
    'activityId': activityId,
    'userId': userId,
    'action': action,
    'targetCollection': targetCollection,
    'targetId': targetId,
    'timestamp': ModelUtils.dateTimeTo(timestamp),
  };
}
