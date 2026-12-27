import 'package:flutter/foundation.dart';

import '../core/utils/error_handler.dart';
import '../models/invoice_model.dart';
import '../models/notification_model.dart';
import '../models/time_log_model.dart';
import '../repositories/time_budget_repository.dart';

class TimeBudgetProvider extends ChangeNotifier {
  TimeBudgetProvider({TimeBudgetRepository? repository})
    : _repository = repository ?? TimeBudgetRepository();

  final TimeBudgetRepository _repository;
  bool _isLoading = false;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  void clearError() {
    _errorMessage = null;
  }

  void refresh() => notifyListeners();

  Stream<List<TimeLogModel>> watchTimeLogs({
    String? projectId,
    String? taskId,
    String? userId,
  }) => _repository.watchTimeLogs(
    projectId: projectId,
    taskId: taskId,
    userId: userId,
  );
  Stream<List<InvoiceModel>> watchInvoices(String projectId) =>
      _repository.watchInvoices(projectId);
  Stream<List<NotificationModel>> watchNotifications(String userId) =>
      _repository.watchNotifications(userId);

  Future<bool> createTimeLog({
    required String taskId,
    required String projectId,
    required double hours,
  }) => _run(
    () => _repository.createTimeLog(
      taskId: taskId,
      projectId: projectId,
      hours: hours,
    ),
  );

  Future<bool> approveTimeLog({
    required TimeLogModel log,
    required String actorRole,
  }) => _run(() => _repository.approveTimeLog(log: log, actorRole: actorRole));

  Future<bool> rejectTimeLog(TimeLogModel log) =>
      _run(() => _repository.rejectTimeLog(log));

  Future<bool> markNotificationRead(String notificationId) =>
      _run(() => _repository.markNotificationRead(notificationId));

  Future<bool> updateInvoiceStatus({
    required InvoiceModel invoice,
    required String status,
  }) => _run(
    () => _repository.updateInvoiceStatus(invoice: invoice, status: status),
  );

  Future<bool> _run(Future<void> Function() action) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await action();
      return true;
    } catch (error) {
      if (error is StateError || error is ArgumentError) {
        _errorMessage = error
            .toString()
            .replaceFirst('Bad state: ', '')
            .replaceFirst('Invalid argument(s): ', '');
      } else {
        _errorMessage = ErrorHandler.from(error);
      }
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
