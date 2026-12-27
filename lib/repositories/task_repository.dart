import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../core/constants/collection_names.dart';
import '../core/rules/task_workflow_rules.dart';
import '../models/subtask_model.dart';
import '../models/task_comment_model.dart';
import '../models/task_dependency_model.dart';
import '../models/task_model.dart';

class TaskRepository {
  TaskRepository({FirebaseFirestore? firestore, FirebaseAuth? auth})
    : _firestore = firestore ?? FirebaseFirestore.instance,
      _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  Stream<List<TaskModel>> watchTasks({String? projectId, String? assignedTo}) {
    Query<Map<String, dynamic>> query = _firestore.collection(
      CollectionNames.tasks,
    );
    if (projectId != null) {
      query = query.where('projectId', isEqualTo: projectId);
    }
    if (assignedTo != null) {
      query = query.where('assignedTo', isEqualTo: assignedTo);
    }
    return query.snapshots().map(
      (snapshot) => snapshot.docs
          .map((doc) => TaskModel.fromMap(doc.data(), doc.id))
          .toList(),
    );
  }

  Stream<TaskModel?> watchTask(String taskId) {
    return _firestore
        .collection(CollectionNames.tasks)
        .doc(taskId)
        .snapshots()
        .map(
          (doc) => doc.exists ? TaskModel.fromMap(doc.data()!, doc.id) : null,
        );
  }

  Stream<List<SubtaskModel>> watchSubtasks(String taskId) {
    return _firestore
        .collection(CollectionNames.subtasks)
        .where('taskId', isEqualTo: taskId)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => SubtaskModel.fromMap(doc.data(), doc.id))
              .toList(),
        );
  }

  Stream<List<TaskDependencyModel>> watchDependencies(String taskId) {
    return _firestore
        .collection(CollectionNames.taskDependencies)
        .where('taskId', isEqualTo: taskId)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => TaskDependencyModel.fromMap(doc.data(), doc.id))
              .toList(),
        );
  }

  Stream<List<TaskCommentModel>> watchComments(String taskId) {
    return _firestore
        .collection(CollectionNames.taskComments)
        .where('taskId', isEqualTo: taskId)
        .orderBy('createdAt')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => TaskCommentModel.fromMap(doc.data(), doc.id))
              .toList(),
        );
  }

  Future<String> createTask(TaskModel task, {String? dependsOnTaskId}) async {
    final ref = _firestore.collection(CollectionNames.tasks).doc();
    final value = TaskModel(
      taskId: ref.id,
      projectId: task.projectId,
      milestoneId: task.milestoneId,
      assignedTo: task.assignedTo,
      title: task.title,
      description: task.description,
      priority: task.priority,
      status: 'pending',
      rejectionReason: null,
      dueDate: task.dueDate,
      createdAt: task.createdAt,
    );
    await ref.set(value.toMap());
    if (dependsOnTaskId != null && dependsOnTaskId.isNotEmpty) {
      final dependencyRef = _firestore
          .collection(CollectionNames.taskDependencies)
          .doc();
      await dependencyRef.set(
        TaskDependencyModel(
          dependencyId: dependencyRef.id,
          taskId: ref.id,
          dependsOnTaskId: dependsOnTaskId,
          createdAt: DateTime.now(),
        ).toMap(),
      );
    }
    await _createNotification(
      userId: task.assignedTo,
      title: 'Yeni görev',
      message: '${task.title} görevi size atandı.',
      type: 'task_assigned',
    );
    return ref.id;
  }

  Future<void> updateTask(TaskModel task) {
    return _firestore
        .collection(CollectionNames.tasks)
        .doc(task.taskId)
        .update(task.toMap());
  }

  Future<void> deleteTask(String taskId) async {
    final batch = _firestore.batch();
    batch.delete(_firestore.collection(CollectionNames.tasks).doc(taskId));
    final subtasks = await _firestore
        .collection(CollectionNames.subtasks)
        .where('taskId', isEqualTo: taskId)
        .get();
    final dependencies = await _firestore
        .collection(CollectionNames.taskDependencies)
        .where('taskId', isEqualTo: taskId)
        .get();
    final comments = await _firestore
        .collection(CollectionNames.taskComments)
        .where('taskId', isEqualTo: taskId)
        .get();
    for (final doc in [
      ...subtasks.docs,
      ...dependencies.docs,
      ...comments.docs,
    ]) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }

  Future<void> setTaskStatus({
    required TaskModel task,
    required String status,
    String? rejectionReason,
  }) async {
    if (status == 'in_progress') {
      await _ensureDependenciesApproved(task.taskId);
    }
    if (status == 'rejected') {
      final reason = rejectionReason?.trim() ?? '';
      if (!TaskWorkflowRules.hasValidRejectionReason(reason)) {
        throw ArgumentError('Görev reddedilirken red sebebi zorunludur.');
      }
      await _firestore
          .collection(CollectionNames.tasks)
          .doc(task.taskId)
          .update({'status': 'rejected', 'rejectionReason': reason});
      await _createNotification(
        userId: task.assignedTo,
        title: 'Görev reddedildi',
        message: '${task.title} görevi reddedildi. Sebep: $reason',
        type: 'task_status',
      );
      await _logActivity('TASK_REJECTED', task.taskId);
      return;
    }

    await _firestore.collection(CollectionNames.tasks).doc(task.taskId).update({
      'status': status,
      'rejectionReason': status == 'approved' ? null : task.rejectionReason,
    });
    if (status == 'approved' || status == 'under_review') {
      await _createNotification(
        userId: task.assignedTo,
        title: status == 'approved' ? 'Görev onaylandı' : 'Görev incelemede',
        message: status == 'approved'
            ? '${task.title} göreviniz onaylandı.'
            : '${task.title} görevi incelemeye gönderildi.',
        type: 'task_status',
      );
    }
    if (status == 'approved') {
      await _logActivity('TASK_APPROVED', task.taskId);
    }
  }

  Future<void> _ensureDependenciesApproved(String taskId) async {
    final dependencies = await _firestore
        .collection(CollectionNames.taskDependencies)
        .where('taskId', isEqualTo: taskId)
        .get();
    for (final dependency in dependencies.docs) {
      final data = dependency.data();
      final prerequisiteId = data['dependsOnTaskId'] as String? ?? '';
      if (prerequisiteId.isEmpty) continue;
      final prerequisite = await _firestore
          .collection(CollectionNames.tasks)
          .doc(prerequisiteId)
          .get();
      final status = prerequisite.data()?['status'] as String?;
      if (status != 'approved') {
        throw StateError(
          'Bu görevin ön koşul görevi onaylanmadan ilerleme başlatılamaz.',
        );
      }
    }
  }

  Future<void> createSubtask(SubtaskModel subtask) {
    return _firestore
        .collection(CollectionNames.subtasks)
        .doc(subtask.subtaskId)
        .set(subtask.toMap());
  }

  Future<void> updateSubtask(SubtaskModel subtask) {
    return _firestore
        .collection(CollectionNames.subtasks)
        .doc(subtask.subtaskId)
        .update(subtask.toMap());
  }

  Future<void> deleteSubtask(String subtaskId) {
    return _firestore
        .collection(CollectionNames.subtasks)
        .doc(subtaskId)
        .delete();
  }

  Future<void> createDependency(TaskDependencyModel dependency) {
    return _firestore
        .collection(CollectionNames.taskDependencies)
        .doc(dependency.dependencyId)
        .set(dependency.toMap());
  }

  Future<void> deleteDependency(String dependencyId) {
    return _firestore
        .collection(CollectionNames.taskDependencies)
        .doc(dependencyId)
        .delete();
  }

  Future<void> createComment(TaskCommentModel comment) {
    if (_auth.currentUser == null || comment.userId != _auth.currentUser!.uid) {
      throw StateError(
        'Yorum yalnızca oturum açan kullanıcı tarafından eklenebilir.',
      );
    }
    return _firestore
        .collection(CollectionNames.taskComments)
        .doc(comment.commentId)
        .set(comment.toMap());
  }

  Future<void> updateComment(TaskCommentModel comment) {
    return _firestore
        .collection(CollectionNames.taskComments)
        .doc(comment.commentId)
        .update(comment.toMap());
  }

  Future<void> deleteComment(String commentId) {
    return _firestore
        .collection(CollectionNames.taskComments)
        .doc(commentId)
        .delete();
  }

  Future<void> _createNotification({
    required String userId,
    required String title,
    required String message,
    required String type,
  }) {
    final ref = _firestore.collection(CollectionNames.notifications).doc();
    return ref.set({
      'notificationId': ref.id,
      'userId': userId,
      'title': title,
      'message': message,
      'type': type,
      'isRead': false,
      'createdAt': Timestamp.fromDate(DateTime.now()),
    });
  }

  Future<void> _logActivity(String action, String targetId) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;
    final ref = _firestore.collection(CollectionNames.activityLogs).doc();
    await ref.set({
      'activityId': ref.id,
      'userId': uid,
      'action': action,
      'targetCollection': CollectionNames.tasks,
      'targetId': targetId,
      'timestamp': Timestamp.fromDate(DateTime.now()),
    });
  }
}
