import 'model_utils.dart';

class TaskCommentModel {
  const TaskCommentModel({
    required this.commentId,
    required this.taskId,
    required this.userId,
    required this.content,
    required this.createdAt,
  });

  final String commentId;
  final String taskId;
  final String userId;
  final String content;
  final DateTime createdAt;

  factory TaskCommentModel.fromMap(
    Map<String, dynamic> map, [
    String? documentId,
  ]) {
    return TaskCommentModel(
      commentId: documentId ?? map['commentId'] as String? ?? '',
      taskId: map['taskId'] as String? ?? '',
      userId: map['userId'] as String? ?? '',
      content: map['content'] as String? ?? '',
      createdAt: ModelUtils.dateTimeFrom(map['createdAt']),
    );
  }

  Map<String, dynamic> toMap() => {
    'commentId': commentId,
    'taskId': taskId,
    'userId': userId,
    'content': content,
    'createdAt': ModelUtils.dateTimeTo(createdAt),
  };
}
