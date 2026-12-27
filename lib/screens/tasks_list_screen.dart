import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/task_provider.dart';
import '../widgets/empty_state_widget.dart';
import '../widgets/error_state_widget.dart';
import '../widgets/loading_widget.dart';
import 'create_edit_task_screen.dart';
import 'task_detail_screen.dart';

class TasksListScreen extends StatelessWidget {
  const TasksListScreen({super.key, this.projectId});

  final String? projectId;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final tasks = context.watch<TaskProvider>();
    final assignedTo = auth.isMember ? auth.user?.uid : null;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Görevler'),
        actions: [
          if (auth.canManageProjects)
            IconButton(
              tooltip: 'Yeni görev',
              icon: const Icon(Icons.add),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => CreateEditTaskScreen(projectId: projectId),
                ),
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          SizedBox(
            height: 56,
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              scrollDirection: Axis.horizontal,
              children: [
                for (final item in const [
                  ('all', 'Tümü'),
                  ('pending', 'Bekleyen'),
                  ('in_progress', 'Devam Eden'),
                  ('under_review', 'İncelemede'),
                  ('approved', 'Onaylanan'),
                  ('rejected', 'Reddedilen'),
                ])
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: ChoiceChip(
                      label: Text(item.$2),
                      selected: tasks.statusFilter == item.$1,
                      onSelected: (_) => tasks.setStatusFilter(item.$1),
                    ),
                  ),
              ],
            ),
          ),
          SizedBox(
            height: 56,
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              scrollDirection: Axis.horizontal,
              children: [
                for (final item in const [
                  ('all', 'Tüm Öncelikler'),
                  ('low', 'Düşük'),
                  ('medium', 'Orta'),
                  ('high', 'Yüksek'),
                ])
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: ChoiceChip(
                      label: Text(item.$2),
                      selected: tasks.priorityFilter == item.$1,
                      onSelected: (_) => tasks.setPriorityFilter(item.$1),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: StreamBuilder(
              stream: tasks.watchTasks(
                projectId: projectId,
                assignedTo: assignedTo,
              ),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const LoadingWidget(message: 'Görevler yükleniyor...');
                }
                if (snapshot.hasError) {
                  return ErrorStateWidget(
                    message: 'Görevler yüklenemedi.',
                    onRetry: tasks.refresh,
                  );
                }
                final items = tasks.filterTasks(snapshot.data ?? []);
                if (items.isEmpty) {
                  return EmptyStateWidget(
                    message: 'Gösterilecek görev bulunmuyor.',
                    icon: Icons.task_alt_outlined,
                    actionLabel: auth.canManageProjects ? 'Yeni Görev' : null,
                    onAction: auth.canManageProjects
                        ? () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) =>
                                  CreateEditTaskScreen(projectId: projectId),
                            ),
                          )
                        : null,
                  );
                }
                return RefreshIndicator(
                  onRefresh: () async => tasks.refresh(),
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      final task = items[index];
                      return Card(
                        child: ListTile(
                          leading: _StatusIcon(status: task.status),
                          title: Text(task.title),
                          subtitle: Text(
                            '${_statusLabel(task.status)} • ${_priorityLabel(task.priority)}',
                          ),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) =>
                                  TaskDetailScreen(taskId: task.taskId),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  String _statusLabel(String status) => switch (status) {
    'pending' => 'Bekleyen',
    'in_progress' => 'Devam ediyor',
    'under_review' => 'İncelemede',
    'approved' => 'Onaylandı',
    'rejected' => 'Reddedildi',
    _ => status,
  };

  String _priorityLabel(String priority) => switch (priority) {
    'low' => 'Düşük',
    'medium' => 'Orta',
    'high' => 'Yüksek',
    _ => priority,
  };
}

class _StatusIcon extends StatelessWidget {
  const _StatusIcon({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      'in_progress' => const Color(0xFF2563EB),
      'under_review' => const Color(0xFFD97706),
      'approved' => const Color(0xFF16A34A),
      'rejected' => const Color(0xFFDC2626),
      _ => const Color(0xFF64748B),
    };
    return Icon(Icons.circle, color: color, size: 16);
  }
}
