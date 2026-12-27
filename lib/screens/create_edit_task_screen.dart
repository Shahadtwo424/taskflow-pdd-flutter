import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/task_model.dart';
import '../providers/auth_provider.dart';
import '../providers/project_provider.dart';
import '../providers/task_provider.dart';
import '../widgets/loading_widget.dart';

class CreateEditTaskScreen extends StatefulWidget {
  const CreateEditTaskScreen({super.key, this.projectId, this.task});

  final String? projectId;
  final TaskModel? task;

  @override
  State<CreateEditTaskScreen> createState() => _CreateEditTaskScreenState();
}

class _CreateEditTaskScreenState extends State<CreateEditTaskScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  String? _projectId;
  String? _milestoneId;
  String? _assignedTo;
  String? _dependsOnTaskId;
  String _priority = 'medium';
  DateTime _dueDate = DateTime.now().add(const Duration(days: 7));

  @override
  void initState() {
    super.initState();
    _projectId = widget.projectId ?? widget.task?.projectId;
    _milestoneId = widget.task?.milestoneId;
    _assignedTo = widget.task?.assignedTo;
    _priority = widget.task?.priority ?? 'medium';
    _dueDate =
        widget.task?.dueDate ?? DateTime.now().add(const Duration(days: 7));
    _titleController.text = widget.task?.title ?? '';
    _descriptionController.text = widget.task?.description ?? '';
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    if (!auth.canManageProjects) {
      return Scaffold(
        appBar: AppBar(title: const Text('Görev Oluştur')),
        body: const Center(
          child: Text('Bu ekranı kullanmak için yetkiniz yok.'),
        ),
      );
    }
    final projects = context.watch<ProjectProvider>();
    final tasks = context.watch<TaskProvider>();
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.task == null ? 'Yeni Görev' : 'Görevi Düzenle'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(labelText: 'Görev adı'),
              validator: (value) =>
                  (value?.trim().isEmpty ?? true) ? 'Görev adı gerekli.' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _descriptionController,
              decoration: const InputDecoration(labelText: 'Açıklama'),
              minLines: 3,
              maxLines: 6,
              validator: (value) =>
                  (value?.trim().isEmpty ?? true) ? 'Açıklama gerekli.' : null,
            ),
            const SizedBox(height: 12),
            StreamBuilder(
              stream: projects.watchProjects(),
              builder: (context, snapshot) {
                final items = snapshot.data ?? [];
                return DropdownButtonFormField<String>(
                  initialValue:
                      _projectId != null &&
                          items.any((item) => item.projectId == _projectId)
                      ? _projectId
                      : null,
                  decoration: const InputDecoration(labelText: 'Proje'),
                  items: items
                      .map(
                        (item) => DropdownMenuItem(
                          value: item.projectId,
                          child: Text(item.title),
                        ),
                      )
                      .toList(),
                  onChanged: (value) => setState(() {
                    _projectId = value;
                    _milestoneId = null;
                  }),
                  validator: (value) =>
                      value == null ? 'Proje seçilmelidir.' : null,
                );
              },
            ),
            const SizedBox(height: 12),
            if (_projectId != null)
              StreamBuilder(
                stream: projects.watchMilestones(_projectId!),
                builder: (context, snapshot) {
                  final milestones = snapshot.data ?? [];
                  return DropdownButtonFormField<String>(
                    initialValue:
                        _milestoneId != null &&
                            milestones.any(
                              (item) => item.milestoneId == _milestoneId,
                            )
                        ? _milestoneId
                        : null,
                    decoration: const InputDecoration(
                      labelText: 'Kilometre taşı',
                    ),
                    items: [
                      const DropdownMenuItem<String>(
                        value: null,
                        child: Text('Kilometre taşı yok'),
                      ),
                      ...milestones.map(
                        (item) => DropdownMenuItem(
                          value: item.milestoneId,
                          child: Text(item.title),
                        ),
                      ),
                    ],
                    onChanged: (value) => setState(() => _milestoneId = value),
                  );
                },
              ),
            const SizedBox(height: 12),
            StreamBuilder(
              stream: auth.watchUsers(),
              builder: (context, snapshot) {
                final users = (snapshot.data ?? []).where(
                  (user) => user.isActive,
                );
                return DropdownButtonFormField<String>(
                  initialValue:
                      _assignedTo != null &&
                          users.any((item) => item.uid == _assignedTo)
                      ? _assignedTo
                      : null,
                  decoration: const InputDecoration(labelText: 'Atanan üye'),
                  items: users
                      .map(
                        (item) => DropdownMenuItem(
                          value: item.uid,
                          child: Text(item.fullName),
                        ),
                      )
                      .toList(),
                  onChanged: (value) => setState(() => _assignedTo = value),
                  validator: (value) =>
                      value == null ? 'Görevli üye seçilmelidir.' : null,
                );
              },
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _priority,
              decoration: const InputDecoration(labelText: 'Öncelik'),
              items: const [
                DropdownMenuItem(value: 'low', child: Text('Düşük')),
                DropdownMenuItem(value: 'medium', child: Text('Orta')),
                DropdownMenuItem(value: 'high', child: Text('Yüksek')),
              ],
              onChanged: (value) =>
                  setState(() => _priority = value ?? 'medium'),
            ),
            const SizedBox(height: 12),
            if (_projectId != null)
              StreamBuilder(
                stream: tasks.watchTasks(projectId: _projectId),
                builder: (context, snapshot) {
                  final candidates = (snapshot.data ?? [])
                      .where((item) => item.taskId != widget.task?.taskId)
                      .toList();
                  return DropdownButtonFormField<String>(
                    initialValue: _dependsOnTaskId,
                    decoration: const InputDecoration(
                      labelText: 'Ön koşul görevi',
                    ),
                    items: [
                      const DropdownMenuItem<String>(
                        value: null,
                        child: Text('Ön koşul yok'),
                      ),
                      ...candidates.map(
                        (item) => DropdownMenuItem(
                          value: item.taskId,
                          child: Text(item.title),
                        ),
                      ),
                    ],
                    onChanged: (value) =>
                        setState(() => _dependsOnTaskId = value),
                  );
                },
              ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () async {
                final selected = await showDatePicker(
                  context: context,
                  initialDate: _dueDate,
                  firstDate: DateTime.now(),
                  lastDate: DateTime.now().add(const Duration(days: 3650)),
                );
                if (selected != null) {
                  setState(() => _dueDate = selected);
                }
              },
              icon: const Icon(Icons.calendar_today),
              label: Text(
                'Teslim: ${_dueDate.day}.${_dueDate.month}.${_dueDate.year}',
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: tasks.isLoading ? null : () => _save(context),
              child: tasks.isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: LoadingWidget(message: ''),
                    )
                  : Text(widget.task == null ? 'Görevi Oluştur' : 'Kaydet'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _save(BuildContext context) async {
    if (!_formKey.currentState!.validate()) return;
    final tasks = context.read<TaskProvider>();
    final ref = FirebaseFirestore.instance.collection('tasks').doc();
    final task = TaskModel(
      taskId: widget.task?.taskId ?? ref.id,
      projectId: _projectId!,
      milestoneId: _milestoneId,
      assignedTo: _assignedTo!,
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      priority: _priority,
      status: widget.task?.status ?? 'pending',
      rejectionReason: widget.task?.rejectionReason,
      dueDate: _dueDate,
      createdAt: widget.task?.createdAt ?? DateTime.now(),
    );
    final success = widget.task == null
        ? await tasks.createTask(task, dependsOnTaskId: _dependsOnTaskId)
        : await tasks.updateTask(task);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Görev kaydedildi.'
              : tasks.errorMessage ?? 'Görev kaydedilemedi.',
        ),
      ),
    );
    if (success) Navigator.of(context).pop();
  }
}
