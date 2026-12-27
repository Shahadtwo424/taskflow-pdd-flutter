import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../core/constants/collection_names.dart';
import '../core/rules/budget_rules.dart';
import '../models/invoice_model.dart';
import '../models/notification_model.dart';
import '../models/time_log_model.dart';

class TimeBudgetRepository {
  TimeBudgetRepository({FirebaseFirestore? firestore, FirebaseAuth? auth})
    : _firestore = firestore ?? FirebaseFirestore.instance,
      _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  Stream<List<TimeLogModel>> watchTimeLogs({
    String? projectId,
    String? taskId,
    String? userId,
  }) {
    Query<Map<String, dynamic>> query = _firestore.collection(
      CollectionNames.timeLogs,
    );
    if (projectId != null) {
      query = query.where('projectId', isEqualTo: projectId);
    }
    if (taskId != null) {
      query = query.where('taskId', isEqualTo: taskId);
    }
    if (userId != null) {
      query = query.where('userId', isEqualTo: userId);
    }
    return query.snapshots().map(
      (snapshot) => snapshot.docs
          .map((doc) => TimeLogModel.fromMap(doc.data(), doc.id))
          .toList(),
    );
  }

  Stream<List<InvoiceModel>> watchInvoices(String projectId) {
    return _firestore
        .collection(CollectionNames.invoices)
        .where('projectId', isEqualTo: projectId)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => InvoiceModel.fromMap(doc.data(), doc.id))
              .toList(),
        );
  }

  Stream<List<NotificationModel>> watchNotifications(String userId) {
    return _firestore
        .collection(CollectionNames.notifications)
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => NotificationModel.fromMap(doc.data(), doc.id))
              .toList(),
        );
  }

  Future<void> createTimeLog({
    required String taskId,
    required String projectId,
    required double hours,
  }) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw StateError('Oturum açmanız gerekiyor.');
    if (hours <= 0) {
      throw ArgumentError('Çalışma saati sıfırdan büyük olmalıdır.');
    }

    final userDoc = await _firestore
        .collection(CollectionNames.users)
        .doc(uid)
        .get();
    final hourlyRate =
        (userDoc.data()?['hourlyRate'] as num?)?.toDouble() ?? 0.0;
    final calculatedCost = BudgetRules.calculateCost(hours, hourlyRate);
    final ref = _firestore.collection(CollectionNames.timeLogs).doc();
    await ref.set(
      TimeLogModel(
        logId: ref.id,
        taskId: taskId,
        projectId: projectId,
        userId: uid,
        hours: hours,
        calculatedCost: calculatedCost,
        approvalStatus: 'pending',
        loggedAt: DateTime.now(),
      ).toMap(),
    );
  }

  Future<void> approveTimeLog({
    required TimeLogModel log,
    required String actorRole,
  }) async {
    final actorId = _auth.currentUser?.uid;
    if (actorId == null) throw StateError('Oturum açmanız gerekiyor.');
    if (!BudgetRules.canApproveTimeLog(
      actorRole: actorRole,
      actorId: actorId,
      logUserId: log.userId,
    )) {
      throw StateError(
        actorId == log.userId
            ? 'Kullanıcı kendi girdiği çalışma süresini onaylayamaz.'
            : 'Çalışma süresi yalnızca takım lideri veya admin tarafından onaylanabilir.',
      );
    }

    final draftInvoiceQuery = await _firestore
        .collection(CollectionNames.invoices)
        .where('projectId', isEqualTo: log.projectId)
        .where('status', isEqualTo: 'draft')
        .limit(1)
        .get();
    final draftInvoice = draftInvoiceQuery.docs.isEmpty
        ? null
        : draftInvoiceQuery.docs.first;
    final admins = await _firestore
        .collection(CollectionNames.users)
        .where('role', isEqualTo: 'admin')
        .where('isActive', isEqualTo: true)
        .get();

    await _firestore.runTransaction((transaction) async {
      final logRef = _firestore
          .collection(CollectionNames.timeLogs)
          .doc(log.logId);
      final projectRef = _firestore
          .collection(CollectionNames.projects)
          .doc(log.projectId);
      final logSnapshot = await transaction.get(logRef);
      final projectSnapshot = await transaction.get(projectRef);
      if (!logSnapshot.exists) {
        throw StateError('Çalışma süresi kaydı bulunamadı.');
      }
      if (!projectSnapshot.exists) throw StateError('Proje bulunamadı.');
      final currentStatus =
          logSnapshot.data()?['approvalStatus'] as String? ?? 'pending';
      if (currentStatus == 'approved') {
        throw StateError('Bu çalışma süresi zaten onaylanmış.');
      }

      final cost =
          (logSnapshot.data()?['calculatedCost'] as num?)?.toDouble() ??
          log.calculatedCost;
      final oldSpent =
          (projectSnapshot.data()?['spentBudget'] as num?)?.toDouble() ?? 0.0;
      final totalBudget =
          (projectSnapshot.data()?['totalBudget'] as num?)?.toDouble() ?? 0.0;
      final newSpent = BudgetRules.calculateSpentBudget(oldSpent, cost);

      transaction.update(logRef, {'approvalStatus': 'approved'});
      transaction.update(projectRef, {'spentBudget': newSpent});

      if (draftInvoice != null) {
        final invoiceDoc = draftInvoice;
        final oldAmount =
            (invoiceDoc.data()['amount'] as num?)?.toDouble() ?? 0.0;
        transaction.update(invoiceDoc.reference, {'amount': oldAmount + cost});
      } else {
        final invoiceRef = _firestore
            .collection(CollectionNames.invoices)
            .doc();
        transaction.set(invoiceRef, {
          'invoiceId': invoiceRef.id,
          'projectId': log.projectId,
          'amount': cost,
          'status': 'draft',
          'issuedAt': Timestamp.fromDate(DateTime.now()),
        });
      }

      if (BudgetRules.crossed80Percent(
        previousSpent: oldSpent,
        newSpent: newSpent,
        totalBudget: totalBudget,
      )) {
        final leadId = projectSnapshot.data()?['leadId'] as String? ?? '';
        final recipients = <String>{leadId};
        for (final admin in admins.docs) {
          recipients.add(admin.id);
        }
        recipients.remove('');
        for (final recipient in recipients) {
          final notificationRef = _firestore
              .collection(CollectionNames.notifications)
              .doc();
          transaction.set(notificationRef, {
            'notificationId': notificationRef.id,
            'userId': recipient,
            'title': 'Bütçe uyarısı',
            'message':
                'Projenin harcanan bütçesi toplam bütçenin %80 eşiğini geçti.',
            'type': 'budget_alert',
            'isRead': false,
            'createdAt': Timestamp.fromDate(DateTime.now()),
          });
        }
      }
    });

    await _logActivity('TIME_LOG_APPROVED', log.logId);
  }

  Future<void> rejectTimeLog(TimeLogModel log) async {
    final actorRole = await _currentRole();
    if (actorRole != 'team_lead' && actorRole != 'admin') {
      throw StateError(
        'Çalışma süresi yalnızca takım lideri veya admin tarafından reddedilebilir.',
      );
    }
    await _firestore.collection(CollectionNames.timeLogs).doc(log.logId).update(
      {'approvalStatus': 'rejected'},
    );
  }

  Future<String?> _currentRole() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return null;
    final doc = await _firestore
        .collection(CollectionNames.users)
        .doc(uid)
        .get();
    return doc.data()?['role'] as String?;
  }

  Future<void> markNotificationRead(String notificationId) {
    return _firestore
        .collection(CollectionNames.notifications)
        .doc(notificationId)
        .update({'isRead': true});
  }

  Future<void> updateInvoiceStatus({
    required InvoiceModel invoice,
    required String status,
  }) {
    return _firestore
        .collection(CollectionNames.invoices)
        .doc(invoice.invoiceId)
        .update({'status': status});
  }

  Future<void> _logActivity(String action, String targetId) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;
    final ref = _firestore.collection(CollectionNames.activityLogs).doc();
    await ref.set({
      'activityId': ref.id,
      'userId': uid,
      'action': action,
      'targetCollection': CollectionNames.timeLogs,
      'targetId': targetId,
      'timestamp': Timestamp.fromDate(DateTime.now()),
    });
  }
}
