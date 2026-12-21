import 'model_utils.dart';

class NotificationModel {
  const NotificationModel({
    required this.notificationId,
    required this.userId,
    required this.title,
    required this.message,
    required this.type,
    required this.isRead,
    required this.createdAt,
  });

  final String notificationId;
  final String userId;
  final String title;
  final String message;
  final String type;
  final bool isRead;
  final DateTime createdAt;

  factory NotificationModel.fromMap(
    Map<String, dynamic> map, [
    String? documentId,
  ]) {
    return NotificationModel(
      notificationId: documentId ?? map['notificationId'] as String? ?? '',
      userId: map['userId'] as String? ?? '',
      title: map['title'] as String? ?? '',
      message: map['message'] as String? ?? '',
      type: map['type'] as String? ?? 'task_assigned',
      isRead: map['isRead'] as bool? ?? false,
      createdAt: ModelUtils.dateTimeFrom(map['createdAt']),
    );
  }

  Map<String, dynamic> toMap() => {
    'notificationId': notificationId,
    'userId': userId,
    'title': title,
    'message': message,
    'type': type,
    'isRead': isRead,
    'createdAt': ModelUtils.dateTimeTo(createdAt),
  };
}
