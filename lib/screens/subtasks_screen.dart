import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/subtask_model.dart';
import '../providers/auth_provider.dart';
import '../providers/task_provider.dart';
import '../widgets/empty_state_widget.dart';
import '../widgets/loading_widget.dart';

class SubtasksScreen extends StatelessWidget {
  const SubtasksScreen({super.key, required this.taskId});

  final String taskId;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final tasks = context.watch<TaskProvider>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Alt Görevler'),
        actions: [
          if (auth.canManageProjects)
            IconButton(
              tooltip: 'Alt görev ekle',
              icon: const Icon(Icons.add),
              onPressed: () => _showCreateDialog(context, tasks),
            ),
        ],
      ),
      body: StreamBuilder(
        stream: tasks.watchSubtasks(taskId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingWidget(message: 'Alt görevler yükleniyor...');
          }
          final subtasks = snapshot.data ?? [];
          if (subtasks.isEmpty) {
            return EmptyStateWidget(
              message: 'Bu göreve ait alt görev bulunmuyor.',
              icon: Icons.checklist_outlined,
              actionLabel: auth.canManageProjects ? 'Alt Görev Ekle' : null,
              onAction: auth.canManageProjects
                  ? () => _showCreateDialog(context, tasks)
                  : null,
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: subtasks.length,
            itemBuilder: (context, index) {
              final subtask = subtasks[index];
              return Card(
                child: CheckboxListTile(
                  value: subtask.isCompleted,
                  title: Text(subtask.title),
                  onChanged: auth.canManageProjects
                      ? (value) => tasks.updateSubtask(
                          SubtaskModel(
                            subtaskId: subtask.subtaskId,
                            taskId: subtask.taskId,
                            title: subtask.title,
                            isCompleted: value ?? false,
                            createdAt: subtask.createdAt,
                          ),
                        )
                      : null,
                  secondary: auth.canManageProjects
                      ? IconButton(
                          tooltip: 'Sil',
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () =>
                              tasks.deleteSubtask(subtask.subtaskId),
                        )
                      : null,
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _showCreateDialog(
    BuildContext context,
    TaskProvider tasks,
  ) async {
    final controller = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Alt Görev Ekle'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(labelText: 'Başlık'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Vazgeç'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Ekle'),
          ),
        ],
      ),
    );
    if (confirmed == true && controller.text.trim().isNotEmpty) {
      final ref = FirebaseFirestore.instance.collection('subtasks').doc();
      await tasks.createSubtask(
        SubtaskModel(
          subtaskId: ref.id,
          taskId: taskId,
          title: controller.text.trim(),
          isCompleted: false,
          createdAt: DateTime.now(),
        ),
      );
    }
  }
}
