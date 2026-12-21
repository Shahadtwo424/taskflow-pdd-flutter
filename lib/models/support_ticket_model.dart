import 'model_utils.dart';

class SupportTicketModel {
  const SupportTicketModel({
    required this.ticketId,
    required this.userId,
    required this.subject,
    required this.message,
    required this.status,
    required this.createdAt,
  });

  final String ticketId;
  final String userId;
  final String subject;
  final String message;
  final String status;
  final DateTime createdAt;

  factory SupportTicketModel.fromMap(
    Map<String, dynamic> map, [
    String? documentId,
  ]) {
    return SupportTicketModel(
      ticketId: documentId ?? map['ticketId'] as String? ?? '',
      userId: map['userId'] as String? ?? '',
      subject: map['subject'] as String? ?? '',
      message: map['message'] as String? ?? '',
      status: map['status'] as String? ?? 'open',
      createdAt: ModelUtils.dateTimeFrom(map['createdAt']),
    );
  }

  Map<String, dynamic> toMap() => {
    'ticketId': ticketId,
    'userId': userId,
    'subject': subject,
    'message': message,
    'status': status,
    'createdAt': ModelUtils.dateTimeTo(createdAt),
  };
}
