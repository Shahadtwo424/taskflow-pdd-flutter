import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/task_comment_model.dart';
import '../models/task_model.dart';
import '../providers/auth_provider.dart';
import '../providers/task_provider.dart';
import '../widgets/empty_state_widget.dart';
import '../widgets/error_state_widget.dart';
import '../widgets/loading_widget.dart';
import 'subtasks_screen.dart';
import 'time_logs_screen.dart';

class TaskDetailScreen extends StatelessWidget {
  const TaskDetailScreen({super.key, required this.taskId});

  final String taskId;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final provider = context.watch<TaskProvider>();
    final commentController = TextEditingController();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Görev Detayı'),
        actions: [
          IconButton(
            tooltip: 'Alt görevler',
            icon: const Icon(Icons.checklist_outlined),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => SubtasksScreen(taskId: taskId)),
            ),
          ),
        ],
      ),
      body: StreamBuilder(
        stream: provider.watchTask(taskId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingWidget(message: 'Görev yükleniyor...');
          }
          if (snapshot.hasError) {
            return ErrorStateWidget(
              message: 'Görev yüklenemedi.',
              onRetry: provider.refresh,
            );
          }
          final task = snapshot.data;
          if (task == null) {
            return const EmptyStateWidget(
              message: 'Görev bulunamadı.',
              icon: Icons.task_alt_outlined,
            );
          }
          final isAssignee = task.assignedTo == auth.user?.uid;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                task.title,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text(task.description),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: [
                  Chip(label: Text('Durum: ${task.status}')),
                  Chip(label: Text('Öncelik: ${task.priority}')),
                ],
              ),
              if (task.rejectionReason != null &&
                  task.rejectionReason!.isNotEmpty) ...[
                const SizedBox(height: 8),
                Card(
                  color: const Color(0xFFFEE2E2),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Text('Red sebebi: ${task.rejectionReason}'),
                  ),
                ),
              ],
              const SizedBox(height: 16),
              Text(
                'Ön koşul görevleri',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              StreamBuilder(
                stream: provider.watchDependencies(taskId),
                builder: (context, dependencySnapshot) {
                  final dependencies = dependencySnapshot.data ?? [];
                  if (dependencies.isEmpty) {
                    return const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8),
                      child: Text('Bu görevin ön koşulu bulunmuyor.'),
                    );
                  }
                  return Column(
                    children: dependencies
                        .map(
                          (dependency) => Card(
                            child: ListTile(
                              leading: const Icon(Icons.account_tree_outlined),
                              title: Text(dependency.dependsOnTaskId),
                              subtitle: StreamBuilder(
                                stream: provider.watchTask(
                                  dependency.dependsOnTaskId,
                                ),
                                builder: (context, prerequisiteSnapshot) {
                                  final prerequisite =
                                      prerequisiteSnapshot.data;
                                  return Text(
                                    prerequisite == null
                                        ? 'Durum yükleniyor'
                                        : '${prerequisite.title} • ${prerequisite.status}',
                                  );
                                },
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  );
                },
              ),
              const SizedBox(height: 16),
              if (isAssignee && task.status == 'pending')
                ElevatedButton(
                  onPressed: () async {
                    final success = await provider.setTaskStatus(
                      task: task,
                      status: 'in_progress',
                    );
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            success
                                ? 'Görev başladı.'
                                : provider.errorMessage ??
                                      'Görev başlatılamadı.',
                          ),
                        ),
                      );
                    }
                  },
                  child: const Text('İşlemeye Başla'),
                ),
              if (isAssignee && task.status == 'in_progress')
                ElevatedButton(
                  onPressed: () async {
                    final success = await provider.setTaskStatus(
                      task: task,
                      status: 'under_review',
                    );
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            success
                                ? 'Görev incelemeye gönderildi.'
                                : provider.errorMessage ??
                                      'Görev gönderilemedi.',
                          ),
                        ),
                      );
                    }
                  },
                  child: const Text('Tamamlandı - İncelemeye Gönder'),
                ),
              if (isAssignee && task.status == 'rejected') ...[
                const SizedBox(height: 8),
                OutlinedButton(
                  onPressed: () async {
                    final success = await provider.setTaskStatus(
                      task: task,
                      status: 'in_progress',
                    );
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            success
                                ? 'Reddedilen görev düzeltilmek üzere tekrar başlatıldı.'
                                : provider.errorMessage ??
                                      'Görev tekrar başlatılamadı.',
                          ),
                        ),
                      );
                    }
                  },
                  child: const Text('Görevi Düzenlemek İçin Tekrar Başlat'),
                ),
              ],
              if (auth.canManageProjects && task.status == 'under_review') ...[
                ElevatedButton(
                  onPressed: () async {
                    final success = await provider.setTaskStatus(
                      task: task,
                      status: 'approved',
                    );
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            success
                                ? 'Görev onaylandı.'
                                : provider.errorMessage ??
                                      'Görev onaylanamadı.',
                          ),
                        ),
                      );
                    }
                  },
                  child: const Text('Görevi Onayla'),
                ),
                const SizedBox(height: 8),
                OutlinedButton(
                  onPressed: () => _showRejectDialog(context, provider, task),
                  child: const Text('Görevi Reddet'),
                ),
              ],
              const SizedBox(height: 16),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.schedule_outlined),
                  title: const Text('Çalışma süreleri'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => TimeLogsScreen(taskId: taskId),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text('Yorumlar', style: Theme.of(context).textTheme.titleMedium),
              StreamBuilder(
                stream: provider.watchComments(taskId),
                builder: (context, commentSnapshot) {
                  final comments = commentSnapshot.data ?? [];
                  if (comments.isEmpty) {
                    return const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8),
                      child: Text('Henüz yorum bulunmuyor.'),
                    );
                  }
                  return Column(
                    children: comments
                        .map(
                          (comment) => Card(
                            child: ListTile(
                              leading: const Icon(Icons.comment_outlined),
                              title: Text(comment.content),
                              subtitle: Text(comment.userId),
                            ),
                          ),
                        )
                        .toList(),
                  );
                },
              ),
              const SizedBox(height: 8),
              TextField(
                controller: commentController,
                decoration: const InputDecoration(labelText: 'Yorum ekle'),
                minLines: 1,
                maxLines: 4,
              ),
              const SizedBox(height: 8),
              ElevatedButton(
                onPressed: () async {
                  final content = commentController.text.trim();
                  if (content.isEmpty) return;
                  final ref = FirebaseFirestore.instance
                      .collection('task_comments')
                      .doc();
                  final success = await provider.createComment(
                    TaskCommentModel(
                      commentId: ref.id,
                      taskId: taskId,
                      userId: auth.user!.uid,
                      content: content,
                      createdAt: DateTime.now(),
                    ),
                  );
                  if (success) commentController.clear();
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          success
                              ? 'Yorum eklendi.'
                              : provider.errorMessage ?? 'Yorum eklenemedi.',
                        ),
                      ),
                    );
                  }
                },
                child: const Text('Yorum Ekle'),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _showRejectDialog(
    BuildContext context,
    TaskProvider provider,
    TaskModel task,
  ) async {
    final controller = TextEditingController();
    String? errorText;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          title: const Text('Görevi Reddet'),
          content: TextField(
            controller: controller,
            onChanged: (_) {
              if (errorText != null) {
                setDialogState(() => errorText = null);
              }
            },
            decoration: InputDecoration(
              labelText: 'Red sebebi',
              errorText: errorText,
            ),
            minLines: 2,
            maxLines: 5,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Vazgeç'),
            ),
            ElevatedButton(
              onPressed: () {
                if (controller.text.trim().isEmpty) {
                  setDialogState(() {
                    errorText = 'Lütfen red sebebini giriniz.';
                  });
                  return;
                }
                Navigator.of(dialogContext).pop(true);
              },
              child: const Text('Reddet'),
            ),
          ],
        ),
      ),
    );
    if (confirmed == true) {
      final success = await provider.setTaskStatus(
        task: task,
        status: 'rejected',
        rejectionReason: controller.text,
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              success
                  ? 'Görev reddedildi.'
                  : provider.errorMessage ?? 'Görev reddedilemedi.',
            ),
          ),
        );
      }
    }
  }
}
