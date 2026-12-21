import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/milestone_model.dart';
import '../providers/auth_provider.dart';
import '../providers/project_provider.dart';
import '../widgets/empty_state_widget.dart';
import '../widgets/error_state_widget.dart';
import '../widgets/loading_widget.dart';

class MilestonesScreen extends StatelessWidget {
  const MilestonesScreen({super.key, required this.projectId});

  final String projectId;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final projects = context.watch<ProjectProvider>();
    if (!auth.canManageProjects) {
      return Scaffold(
        appBar: AppBar(title: const Text('Kilometre Taşları')),
        body: const Center(
          child: Text('Bu ekranı görüntülemek için yetkiniz yok.'),
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kilometre Taşları'),
        actions: [
          IconButton(
            tooltip: 'Yeni kilometre taşı',
            icon: const Icon(Icons.add),
            onPressed: () => _showEditor(context, projects),
          ),
        ],
      ),
      body: StreamBuilder(
        stream: projects.watchMilestones(projectId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingWidget(
              message: 'Kilometre taşları yükleniyor...',
            );
          }
          if (snapshot.hasError) {
            return ErrorStateWidget(
              message: 'Kilometre taşları yüklenemedi.',
              onRetry: projects.refresh,
            );
          }
          final milestones = snapshot.data ?? [];
          if (milestones.isEmpty) {
            return EmptyStateWidget(
              message: 'Kilometre taşı bulunmuyor.',
              icon: Icons.flag_outlined,
              actionLabel: 'Yeni Ekle',
              onAction: () => _showEditor(context, projects),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: milestones.length,
            itemBuilder: (context, index) {
              final milestone = milestones[index];
              return Card(
                child: ListTile(
                  leading: Icon(
                    milestone.status == 'completed'
                        ? Icons.check_circle
                        : Icons.radio_button_unchecked,
                    color: milestone.status == 'completed'
                        ? const Color(0xFF16A34A)
                        : const Color(0xFF64748B),
                  ),
                  title: Text(milestone.title),
                  subtitle: Text(
                    '${milestone.dueDate.day}.${milestone.dueDate.month}.${milestone.dueDate.year}',
                  ),
                  trailing: PopupMenuButton<String>(
                    onSelected: (value) async {
                      if (value == 'toggle') {
                        await projects.updateMilestone(
                          MilestoneModel(
                            milestoneId: milestone.milestoneId,
                            projectId: milestone.projectId,
                            title: milestone.title,
                            dueDate: milestone.dueDate,
                            status: milestone.status == 'completed'
                                ? 'pending'
                                : 'completed',
                          ),
                        );
                      }
                      if (value == 'delete') {
                        await projects.deleteMilestone(milestone.milestoneId);
                      }
                    },
                    itemBuilder: (_) => [
                      PopupMenuItem(
                        value: 'toggle',
                        child: Text(
                          milestone.status == 'completed'
                              ? 'Bekleyen olarak işaretle'
                              : 'Tamamlandı olarak işaretle',
                        ),
                      ),
                      const PopupMenuItem(value: 'delete', child: Text('Sil')),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _showEditor(
    BuildContext context,
    ProjectProvider projects,
  ) async {
    final formKey = GlobalKey<FormState>();
    final titleController = TextEditingController();
    var dueDate = DateTime.now().add(const Duration(days: 30));
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => StatefulBuilder(
        builder: (sheetContext, setSheetState) => Padding(
          padding: EdgeInsets.fromLTRB(
            16,
            16,
            16,
            MediaQuery.viewInsetsOf(sheetContext).bottom + 16,
          ),
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: titleController,
                  decoration: const InputDecoration(
                    labelText: 'Kilometre taşı adı',
                  ),
                  validator: (value) => (value?.trim().isEmpty ?? true)
                      ? 'Başlık gerekli.'
                      : null,
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () async {
                    final value = await showDatePicker(
                      context: sheetContext,
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 3650)),
                      initialDate: dueDate,
                    );
                    if (value != null) {
                      setSheetState(() => dueDate = value);
                    }
                  },
                  icon: const Icon(Icons.calendar_today),
                  label: Text(
                    'Teslim tarihi: ${dueDate.day}.${dueDate.month}.${dueDate.year}',
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () async {
                    if (!formKey.currentState!.validate()) return;
                    final ref = FirebaseFirestore.instance
                        .collection('milestones')
                        .doc();
                    final success = await projects.createMilestone(
                      MilestoneModel(
                        milestoneId: ref.id,
                        projectId: projectId,
                        title: titleController.text.trim(),
                        dueDate: dueDate,
                        status: 'pending',
                      ),
                    );
                    if (sheetContext.mounted) {
                      Navigator.of(sheetContext).pop();
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            success
                                ? 'Kilometre taşı oluşturuldu.'
                                : projects.errorMessage ??
                                      'Kilometre taşı oluşturulamadı.',
                          ),
                        ),
                      );
                    }
                  },
                  child: const Text('Kaydet'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
