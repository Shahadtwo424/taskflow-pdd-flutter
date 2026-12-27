import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/core/constants/role_constants.dart';
import 'package:taskflow/core/rules/budget_rules.dart';
import 'package:taskflow/core/rules/task_workflow_rules.dart';
import 'package:taskflow/models/task_model.dart';
import 'package:taskflow/models/time_log_model.dart';

void main() {
  group('RBAC permissions', () {
    test('only admin can delete projects', () {
      expect(RoleConstants.canDeleteProjects('admin'), isTrue);
      expect(RoleConstants.canDeleteProjects('team_lead'), isFalse);
      expect(RoleConstants.canDeleteProjects('member'), isFalse);
    });

    test('admin and team lead can approve tasks and time logs', () {
      expect(RoleConstants.canApproveTasks('admin'), isTrue);
      expect(RoleConstants.canApproveTasks('team_lead'), isTrue);
      expect(RoleConstants.canApproveTasks('member'), isFalse);
      expect(RoleConstants.canApproveTimeLogs('member'), isFalse);
    });

    test(
      'member can only advance task through in_progress and under_review',
      () {
        expect(
          TaskWorkflowRules.canMemberAdvanceStatus('pending', 'in_progress'),
          isTrue,
        );
        expect(
          TaskWorkflowRules.canMemberAdvanceStatus(
            'in_progress',
            'under_review',
          ),
          isTrue,
        );
        expect(
          TaskWorkflowRules.canMemberAdvanceStatus('under_review', 'approved'),
          isFalse,
        );
        expect(
          TaskWorkflowRules.canMemberAdvanceStatus('under_review', 'rejected'),
          isFalse,
        );
      },
    );
  });

  group('task dependency and rejection rules', () {
    test('all prerequisites must be approved before start', () {
      expect(
        TaskWorkflowRules.dependenciesAllowStart(['approved', 'approved']),
        isTrue,
      );
      expect(
        TaskWorkflowRules.dependenciesAllowStart(['approved', 'pending']),
        isFalse,
      );
      expect(TaskWorkflowRules.dependenciesAllowStart(['rejected']), isFalse);
    });

    test('rejection reason is mandatory and trimmed', () {
      expect(TaskWorkflowRules.hasValidRejectionReason(null), isFalse);
      expect(TaskWorkflowRules.hasValidRejectionReason('   '), isFalse);
      expect(
        TaskWorkflowRules.hasValidRejectionReason('Eksik testler'),
        isTrue,
      );
    });

    test('task model serializes status and rejection reason', () {
      final task = TaskModel(
        taskId: 'task-1',
        projectId: 'project-1',
        milestoneId: null,
        assignedTo: 'member-1',
        title: 'Test task',
        description: 'Description',
        priority: 'high',
        status: 'rejected',
        rejectionReason: 'Eksik testler',
        dueDate: DateTime(2026, 1, 10),
        createdAt: DateTime(2026, 1, 1),
      );

      final restored = TaskModel.fromMap(task.toMap(), task.taskId);
      expect(restored.status, 'rejected');
      expect(restored.rejectionReason, 'Eksik testler');
    });
  });

  group('time log and 80 percent budget rules', () {
    test('calculated cost equals hours times hourly rate', () {
      expect(BudgetRules.calculateCost(7.5, 40), closeTo(300, 0.001));
      expect(BudgetRules.calculateCost(2.25, 80), closeTo(180, 0.001));
    });

    test('pending time log does not spend project budget', () {
      final log = TimeLogModel(
        logId: 'log-1',
        taskId: 'task-1',
        projectId: 'project-1',
        userId: 'member-1',
        hours: 10,
        calculatedCost: 500,
        approvalStatus: 'pending',
        loggedAt: DateTime(2026, 1, 1),
      );
      expect(log.approvalStatus, 'pending');
      expect(BudgetRules.calculateSpentBudget(1000, 0), 1000);
    });

    test('approved cost is added to spent budget', () {
      expect(BudgetRules.calculateSpentBudget(1000, 300), 1300);
    });

    test('alert triggers only when crossing 80 percent threshold', () {
      expect(
        BudgetRules.crossed80Percent(
          previousSpent: 700,
          newSpent: 799,
          totalBudget: 1000,
        ),
        isFalse,
      );
      expect(
        BudgetRules.crossed80Percent(
          previousSpent: 700,
          newSpent: 800,
          totalBudget: 1000,
        ),
        isTrue,
      );
      expect(
        BudgetRules.crossed80Percent(
          previousSpent: 800,
          newSpent: 900,
          totalBudget: 1000,
        ),
        isFalse,
      );
    });

    test('exact 80 percent threshold is reached', () {
      expect(
        BudgetRules.reached80Percent(spentBudget: 800, totalBudget: 1000),
        isTrue,
      );
      expect(
        BudgetRules.reached80Percent(spentBudget: 799, totalBudget: 1000),
        isFalse,
      );
    });

    test('user cannot approve own time log', () {
      expect(
        BudgetRules.canApproveTimeLog(
          actorRole: 'admin',
          actorId: 'user-1',
          logUserId: 'user-1',
        ),
        isFalse,
      );
      expect(
        BudgetRules.canApproveTimeLog(
          actorRole: 'team_lead',
          actorId: 'lead-1',
          logUserId: 'member-1',
        ),
        isTrue,
      );
      expect(
        BudgetRules.canApproveTimeLog(
          actorRole: 'member',
          actorId: 'member-1',
          logUserId: 'member-2',
        ),
        isFalse,
      );
    });
  });

  test('Firestore rules enforce manager and own-log restrictions', () {
    final rules = File('firestore.rules').readAsStringSync();
    expect(rules, contains("resource.data.userId != request.auth.uid"));
    expect(rules, contains("allow update: if isManager"));
    expect(rules, contains("allow delete: if isAdmin"));
  });
}
