import 'model_utils.dart';

class InvoiceModel {
  const InvoiceModel({
    required this.invoiceId,
    required this.projectId,
    required this.amount,
    required this.status,
    required this.issuedAt,
  });

  final String invoiceId;
  final String projectId;
  final double amount;
  final String status;
  final DateTime issuedAt;

  factory InvoiceModel.fromMap(Map<String, dynamic> map, [String? documentId]) {
    return InvoiceModel(
      invoiceId: documentId ?? map['invoiceId'] as String? ?? '',
      projectId: map['projectId'] as String? ?? '',
      amount: ModelUtils.doubleFrom(map['amount']),
      status: map['status'] as String? ?? 'draft',
      issuedAt: ModelUtils.dateTimeFrom(map['issuedAt']),
    );
  }

  Map<String, dynamic> toMap() => {
    'invoiceId': invoiceId,
    'projectId': projectId,
    'amount': amount,
    'status': status,
    'issuedAt': ModelUtils.dateTimeTo(issuedAt),
  };
}
