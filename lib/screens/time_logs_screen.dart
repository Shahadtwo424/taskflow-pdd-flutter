import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/project_provider.dart';
import '../providers/task_provider.dart';
import '../providers/time_budget_provider.dart';
import '../widgets/empty_state_widget.dart';
import '../widgets/loading_widget.dart';

class TimeLogsScreen extends StatelessWidget {
  const TimeLogsScreen({super.key, this.projectId, this.taskId});

  final String? projectId;
  final String? taskId;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final budget = context.watch<TimeBudgetProvider>();
    final tasks = context.watch<TaskProvider>();
    final projects = context.watch<ProjectProvider>();
    final ownUserId = auth.isMember ? auth.user?.uid : null;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Çalışma Süreleri'),
        actions: [
          IconButton(
            tooltip: 'Saat ekle',
            icon: const Icon(Icons.add),
            onPressed: () =>
                _showCreateDialog(context, budget, tasks, projects),
          ),
        ],
      ),
      body: StreamBuilder(
        stream: budget.watchTimeLogs(
          projectId: projectId,
          taskId: taskId,
          userId: ownUserId,
        ),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingWidget(
              message: 'Çalışma süreleri yükleniyor...',
            );
          }
          final logs = snapshot.data ?? [];
          if (logs.isEmpty) {
            return EmptyStateWidget(
              message: 'Çalışma süresi kaydı bulunmuyor.',
              icon: Icons.schedule_outlined,
              actionLabel: 'Saat Ekle',
              onAction: () =>
                  _showCreateDialog(context, budget, tasks, projects),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: logs.length,
            itemBuilder: (context, index) {
              final log = logs[index];
              final canApprove =
                  auth.canManageProjects &&
                  log.userId != auth.user?.uid &&
                  log.approvalStatus == 'pending';
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${log.hours.toStringAsFixed(2)} saat'),
                      const SizedBox(height: 4),
                      Text(
                        'Maliyet: ${log.calculatedCost.toStringAsFixed(2)} • ${log.approvalStatus}',
                      ),
                      if (canApprove) ...[
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton(
                                onPressed: budget.isLoading
                                    ? null
                                    : () async {
                                        final success = await budget
                                            .approveTimeLog(
                                              log: log,
                                              actorRole: auth.user!.role,
                                            );
                                        if (context.mounted) {
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                                SnackBar(
                                                  content: Text(
                                                    success
                                                        ? 'Çalışma süresi onaylandı.'
                                                        : budget.errorMessage ??
                                                              'Onaylanamadı.',
                                                  ),
                                                ),
                                              );
                                        }
                                      },
                                child: const Text('Onayla'),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: OutlinedButton(
                                onPressed: budget.isLoading
                                    ? null
                                    : () async {
                                        final success = await budget
                                            .rejectTimeLog(log);
                                        if (context.mounted) {
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                                SnackBar(
                                                  content: Text(
                                                    success
                                                        ? 'Çalışma süresi reddedildi.'
                                                        : budget.errorMessage ??
                                                              'Reddedilemedi.',
                                                  ),
                                                ),
                                              );
                                        }
                                      },
                                child: const Text('Reddet'),
                              ),
                            ),
                          ],
                        ),
                      ],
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

  Future<void> _showCreateDialog(
    BuildContext context,
    TimeBudgetProvider budget,
    TaskProvider tasks,
    ProjectProvider projects,
  ) async {
    final formKey = GlobalKey<FormState>();
    final hoursController = TextEditingController();
    String? selectedProjectId = projectId;
    String? selectedTaskId = taskId;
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
                StreamBuilder(
                  stream: projects.watchProjects(),
                  builder: (context, snapshot) {
                    final projectItems = snapshot.data ?? [];
                    return DropdownButtonFormField<String>(
                      initialValue: selectedProjectId,
                      decoration: const InputDecoration(labelText: 'Proje'),
                      items: projectItems
                          .map(
                            (item) => DropdownMenuItem(
                              value: item.projectId,
                              child: Text(item.title),
                            ),
                          )
                          .toList(),
                      onChanged: (value) => setSheetState(() {
                        selectedProjectId = value;
                        selectedTaskId = null;
                      }),
                      validator: (value) =>
                          value == null ? 'Proje seçin.' : null,
                    );
                  },
                ),
                const SizedBox(height: 12),
                if (selectedProjectId != null)
                  StreamBuilder(
                    stream: tasks.watchTasks(projectId: selectedProjectId),
                    builder: (context, snapshot) {
                      final taskItems = snapshot.data ?? [];
                      return DropdownButtonFormField<String>(
                        initialValue: selectedTaskId,
                        decoration: const InputDecoration(labelText: 'Görev'),
                        items: taskItems
                            .map(
                              (item) => DropdownMenuItem(
                                value: item.taskId,
                                child: Text(item.title),
                              ),
                            )
                            .toList(),
                        onChanged: (value) =>
                            setSheetState(() => selectedTaskId = value),
                        validator: (value) =>
                            value == null ? 'Görev seçin.' : null,
                      );
                    },
                  ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: hoursController,
                  decoration: const InputDecoration(labelText: 'Çalışma saati'),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  validator: (value) {
                    final hours = double.tryParse(value ?? '');
                    if (hours == null || hours <= 0) {
                      return 'Pozitif saat değeri girin.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () async {
                    if (!formKey.currentState!.validate()) return;
                    final success = await budget.createTimeLog(
                      taskId: selectedTaskId!,
                      projectId: selectedProjectId!,
                      hours: double.parse(hoursController.text.trim()),
                    );
                    if (sheetContext.mounted) {
                      Navigator.of(sheetContext).pop();
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            success
                                ? 'Çalışma süresi kaydedildi.'
                                : budget.errorMessage ??
                                      'Çalışma süresi kaydedilemedi.',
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
