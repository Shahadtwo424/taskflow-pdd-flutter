import 'package:flutter/material.dart';

class StatusColors {
  const StatusColors._();

  static const pending = Color(0xFF64748B);
  static const inProgress = Color(0xFF2563EB);
  static const underReview = Color(0xFFD97706);
  static const approved = Color(0xFF16A34A);
  static const rejected = Color(0xFFDC2626);

  static Color forStatus(String status) {
    switch (status) {
      case 'in_progress':
        return inProgress;
      case 'under_review':
        return underReview;
      case 'approved':
      case 'paid':
      case 'completed':
        return approved;
      case 'rejected':
      case 'closed':
        return rejected;
      default:
        return pending;
    }
  }
}
