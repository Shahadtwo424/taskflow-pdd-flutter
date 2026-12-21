import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/project_model.dart';
import '../providers/auth_provider.dart';
import '../providers/project_provider.dart';
import '../widgets/loading_widget.dart';

class CreateEditProjectScreen extends StatefulWidget {
  const CreateEditProjectScreen({super.key, this.project});

  final ProjectModel? project;

  @override
  State<CreateEditProjectScreen> createState() =>
      _CreateEditProjectScreenState();
}

class _CreateEditProjectScreenState extends State<CreateEditProjectScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _budgetController = TextEditingController();
  String _workspaceId = '';
  String _categoryId = '';
  String _leadId = '';
  String _status = 'active';
  DateTime _deadline = DateTime.now().add(const Duration(days: 30));

  @override
  void initState() {
    super.initState();
    final project = widget.project;
    if (project != null) {
      _titleController.text = project.title;
      _descriptionController.text = project.description;
      _budgetController.text = project.totalBudget.toStringAsFixed(0);
      _workspaceId = project.workspaceId;
      _categoryId = project.categoryId;
      _leadId = project.leadId;
      _status = project.status;
      _deadline = project.deadline;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _budgetController.dispose();
    super.dispose();
  }

  Future<void> _pickDeadline() async {
    final value = await showDatePicker(
      context: context,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 3650)),
      initialDate: _deadline,
    );
    if (value != null) setState(() => _deadline = value);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_workspaceId.isEmpty || _categoryId.isEmpty || _leadId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Çalışma alanı, kategori ve proje lideri seçilmelidir.',
          ),
        ),
      );
      return;
    }
    final budget = double.tryParse(_budgetController.text.trim()) ?? 0;
    if (budget <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Toplam bütçe pozitif olmalıdır.')),
      );
      return;
    }
    final provider = context.read<ProjectProvider>();
    final existing = widget.project;
    final value = ProjectModel(
      projectId: existing?.projectId ?? '',
      workspaceId: _workspaceId,
      categoryId: _categoryId,
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      leadId: _leadId,
      totalBudget: budget,
      spentBudget: existing?.spentBudget ?? 0,
      status: _status,
      deadline: _deadline,
      createdAt: existing?.createdAt ?? DateTime.now(),
    );
    final success = existing == null
        ? await provider.createProject(value)
        : await provider.updateProject(value);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Proje kaydedildi.'
              : provider.errorMessage ?? 'Proje kaydedilemedi.',
        ),
        backgroundColor: success ? Colors.green : null,
      ),
    );
    if (success) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final projectProvider = context.watch<ProjectProvider>();
    final auth = context.watch<AuthProvider>();
    if (!auth.canManageProjects) {
      return Scaffold(
        appBar: AppBar(title: const Text('Proje')),
        body: const Center(
          child: Text('Bu işlemi gerçekleştirmek için yetkiniz yok.'),
        ),
      );
    }
    if (projectProvider.isLoading) {
      return const Scaffold(body: LoadingWidget());
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.project == null ? 'Yeni Proje' : 'Projeyi Düzenle'),
      ),
      body: StreamBuilder(
        stream: projectProvider.watchWorkspaces(),
        builder: (context, workspaceSnapshot) {
          if (workspaceSnapshot.connectionState == ConnectionState.waiting) {
            return const LoadingWidget(
              message: 'Çalışma alanları yükleniyor...',
            );
          }
          final workspaces = workspaceSnapshot.data ?? [];
          if (workspaces.isNotEmpty && _workspaceId.isEmpty) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) {
                setState(() => _workspaceId = workspaces.first.workspaceId);
              }
            });
          }
          return StreamBuilder(
            stream: projectProvider.watchCategories(_workspaceId),
            builder: (context, categorySnapshot) {
              final categories = categorySnapshot.data ?? [];
              if (categories.isNotEmpty && _categoryId.isEmpty) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (mounted) {
                    setState(() => _categoryId = categories.first.categoryId);
                  }
                });
              }
              return StreamBuilder(
                stream: auth.watchUsers(),
                builder: (context, userSnapshot) {
                  final users = userSnapshot.data ?? [];
                  final leaders = users
                      .where(
                        (user) =>
                            user.role == 'admin' || user.role == 'team_lead',
                      )
                      .toList();
                  if (leaders.isNotEmpty && _leadId.isEmpty) {
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (mounted) setState(() => _leadId = leaders.first.uid);
                    });
                  }
                  return Form(
                    key: _formKey,
                    child: ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        TextFormField(
                          controller: _titleController,
                          decoration: const InputDecoration(
                            labelText: 'Proje başlığı',
                          ),
                          validator: (value) => (value?.trim().isEmpty ?? true)
                              ? 'Proje başlığı gerekli.'
                              : null,
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _descriptionController,
                          minLines: 3,
                          maxLines: 5,
                          decoration: const InputDecoration(
                            labelText: 'Açıklama',
                          ),
                          validator: (value) => (value?.trim().isEmpty ?? true)
                              ? 'Açıklama gerekli.'
                              : null,
                        ),
                        const SizedBox(height: 16),
                        DropdownButtonFormField<String>(
                          initialValue: _workspaceId.isEmpty
                              ? null
                              : _workspaceId,
                          decoration: const InputDecoration(
                            labelText: 'Çalışma alanı',
                          ),
                          items: workspaces
                              .map(
                                (item) => DropdownMenuItem(
                                  value: item.workspaceId,
                                  child: Text(item.name),
                                ),
                              )
                              .toList(),
                          onChanged: (value) => setState(() {
                            _workspaceId = value ?? '';
                            _categoryId = '';
                          }),
                        ),
                        const SizedBox(height: 16),
                        DropdownButtonFormField<String>(
                          initialValue: _categoryId.isEmpty
                              ? null
                              : _categoryId,
                          decoration: const InputDecoration(
                            labelText: 'Kategori',
                          ),
                          items: categories
                              .map(
                                (item) => DropdownMenuItem(
                                  value: item.categoryId,
                                  child: Text(item.name),
                                ),
                              )
                              .toList(),
                          onChanged: (value) =>
                              setState(() => _categoryId = value ?? ''),
                        ),
                        const SizedBox(height: 16),
                        DropdownButtonFormField<String>(
                          initialValue: _leadId.isEmpty ? null : _leadId,
                          decoration: const InputDecoration(
                            labelText: 'Proje lideri',
                          ),
                          items: leaders
                              .map(
                                (item) => DropdownMenuItem(
                                  value: item.uid,
                                  child: Text(item.fullName),
                                ),
                              )
                              .toList(),
                          onChanged: (value) =>
                              setState(() => _leadId = value ?? ''),
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _budgetController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: const InputDecoration(
                            labelText: 'Toplam bütçe',
                          ),
                          validator: (value) {
                            final budget =
                                double.tryParse(value?.trim() ?? '') ?? 0;
                            return budget <= 0
                                ? 'Pozitif bir bütçe girin.'
                                : null;
                          },
                        ),
                        const SizedBox(height: 16),
                        DropdownButtonFormField<String>(
                          initialValue: _status,
                          decoration: const InputDecoration(labelText: 'Durum'),
                          items: const [
                            DropdownMenuItem(
                              value: 'active',
                              child: Text('Aktif'),
                            ),
                            DropdownMenuItem(
                              value: 'completed',
                              child: Text('Tamamlandı'),
                            ),
                            DropdownMenuItem(
                              value: 'on_hold',
                              child: Text('Beklemede'),
                            ),
                          ],
                          onChanged: (value) =>
                              setState(() => _status = value ?? 'active'),
                        ),
                        const SizedBox(height: 16),
                        OutlinedButton.icon(
                          onPressed: _pickDeadline,
                          icon: const Icon(Icons.calendar_today),
                          label: Text(
                            'Teslim tarihi: ${_deadline.day}.${_deadline.month}.${_deadline.year}',
                          ),
                        ),
                        const SizedBox(height: 24),
                        ElevatedButton(
                          onPressed: _submit,
                          child: Text(
                            widget.project == null
                                ? 'Projeyi Oluştur'
                                : 'Değişiklikleri Kaydet',
                          ),
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
