class TaskWorkflowRules {
  const TaskWorkflowRules._();

  static bool canMemberAdvanceStatus(String currentStatus, String nextStatus) {
    if (nextStatus == 'approved' || nextStatus == 'rejected') return false;
    if (currentStatus == 'pending') return nextStatus == 'in_progress';
    if (currentStatus == 'in_progress') return nextStatus == 'under_review';
    if (currentStatus == 'rejected') {
      return nextStatus == 'in_progress' || nextStatus == 'under_review';
    }
    return false;
  }

  static bool dependenciesAllowStart(Iterable<String> prerequisiteStatuses) {
    for (final status in prerequisiteStatuses) {
      if (status != 'approved') return false;
    }
    return true;
  }

  static bool hasValidRejectionReason(String? rejectionReason) =>
      rejectionReason?.trim().isNotEmpty == true;
}
