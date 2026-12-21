import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/category_model.dart';
import '../models/workspace_model.dart';
import '../providers/auth_provider.dart';
import '../providers/project_provider.dart';
import '../widgets/empty_state_widget.dart';
import '../widgets/loading_widget.dart';

class WorkspaceCategoryScreen extends StatelessWidget {
  const WorkspaceCategoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final projects = context.watch<ProjectProvider>();
    if (!auth.isAdmin) {
      return Scaffold(
        appBar: AppBar(title: const Text('Çalışma Alanları')),
        body: const Center(
          child: Text('Bu ekranı görüntülemek için admin yetkiniz gerekir.'),
        ),
      );
    }
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Çalışma Alanları ve Kategoriler'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Çalışma Alanları'),
              Tab(text: 'Kategoriler'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _WorkspaceTab(projects: projects, auth: auth),
            _CategoryTab(projects: projects),
          ],
        ),
      ),
    );
  }
}

class _WorkspaceTab extends StatelessWidget {
  const _WorkspaceTab({required this.projects, required this.auth});

  final ProjectProvider projects;
  final AuthProvider auth;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: projects.watchWorkspaces(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const LoadingWidget(message: 'Çalışma alanları yükleniyor...');
        }
        final workspaces = snapshot.data ?? [];
        if (workspaces.isEmpty) {
          return EmptyStateWidget(
            message: 'Çalışma alanı bulunmuyor.',
            icon: Icons.apartment_outlined,
            actionLabel: 'Yeni Ekle',
            onAction: () => _showCreate(context),
          );
        }
        return Scaffold(
          floatingActionButton: FloatingActionButton(
            onPressed: () => _showCreate(context),
            tooltip: 'Yeni çalışma alanı',
            child: const Icon(Icons.add),
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: workspaces
                .map(
                  (workspace) => Card(
                    child: ListTile(
                      leading: const Icon(Icons.apartment_outlined),
                      title: Text(workspace.name),
                      subtitle: Text(workspace.description),
                    ),
                  ),
                )
                .toList(),
          ),
        );
      },
    );
  }

  Future<void> _showCreate(BuildContext context) async {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController();
    final descriptionController = TextEditingController();
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => Padding(
        padding: EdgeInsets.fromLTRB(
          16,
          16,
          16,
          MediaQuery.viewInsetsOf(context).bottom + 16,
        ),
        child: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Çalışma alanı adı',
                ),
                validator: (value) =>
                    (value?.trim().isEmpty ?? true) ? 'Ad gerekli.' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: descriptionController,
                decoration: const InputDecoration(labelText: 'Açıklama'),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () async {
                  if (!formKey.currentState!.validate()) return;
                  final ref = FirebaseFirestore.instance
                      .collection('workspaces')
                      .doc();
                  final success = await projects.createWorkspace(
                    WorkspaceModel(
                      workspaceId: ref.id,
                      name: nameController.text.trim(),
                      description: descriptionController.text.trim(),
                      createdBy: auth.user?.uid ?? '',
                      createdAt: DateTime.now(),
                    ),
                  );
                  if (context.mounted) {
                    Navigator.of(context).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          success
                              ? 'Çalışma alanı oluşturuldu.'
                              : projects.errorMessage ??
                                    'Çalışma alanı oluşturulamadı.',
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
    );
  }
}

class _CategoryTab extends StatelessWidget {
  const _CategoryTab({required this.projects});

  final ProjectProvider projects;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: projects.watchCategories(null),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const LoadingWidget(message: 'Kategoriler yükleniyor...');
        }
        final categories = snapshot.data ?? [];
        if (categories.isEmpty) {
          return EmptyStateWidget(
            message: 'Kategori bulunmuyor.',
            icon: Icons.category_outlined,
            actionLabel: 'Yeni Ekle',
            onAction: () => _showCreate(context),
          );
        }
        return Scaffold(
          floatingActionButton: FloatingActionButton(
            onPressed: () => _showCreate(context),
            tooltip: 'Yeni kategori',
            child: const Icon(Icons.add),
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: categories
                .map(
                  (category) => Card(
                    child: ListTile(
                      leading: Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: _parseColor(category.colorCode),
                          shape: BoxShape.circle,
                        ),
                      ),
                      title: Text(category.name),
                    ),
                  ),
                )
                .toList(),
          ),
        );
      },
    );
  }

  Future<void> _showCreate(BuildContext context) async {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController();
    final colorController = TextEditingController(text: '#2563EB');
    String workspaceId = '';
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => StreamBuilder(
        stream: projects.watchWorkspaces(),
        builder: (sheetContext, workspaceSnapshot) {
          final workspaces = workspaceSnapshot.data ?? [];
          if (workspaceId.isEmpty && workspaces.isNotEmpty) {
            workspaceId = workspaces.first.workspaceId;
          }
          return StatefulBuilder(
            builder: (context, setSheetState) => Padding(
              padding: EdgeInsets.fromLTRB(
                16,
                16,
                16,
                MediaQuery.viewInsetsOf(context).bottom + 16,
              ),
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    DropdownButtonFormField<String>(
                      initialValue: workspaceId.isEmpty ? null : workspaceId,
                      decoration: const InputDecoration(
                        labelText: 'Çalışma alanı',
                      ),
                      items: workspaces
                          .map(
                            (workspace) => DropdownMenuItem(
                              value: workspace.workspaceId,
                              child: Text(workspace.name),
                            ),
                          )
                          .toList(),
                      onChanged: (value) =>
                          setSheetState(() => workspaceId = value ?? ''),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: nameController,
                      decoration: const InputDecoration(
                        labelText: 'Kategori adı',
                      ),
                      validator: (value) => (value?.trim().isEmpty ?? true)
                          ? 'Ad gerekli.'
                          : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: colorController,
                      decoration: const InputDecoration(
                        labelText: 'Renk kodu',
                        hintText: '#2563EB',
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () async {
                        if (!formKey.currentState!.validate()) return;
                        if (workspaceId.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Çalışma alanı seçilmelidir.'),
                            ),
                          );
                          return;
                        }
                        final ref = FirebaseFirestore.instance
                            .collection('categories')
                            .doc();
                        final success = await projects.createCategory(
                          CategoryModel(
                            categoryId: ref.id,
                            workspaceId: workspaceId,
                            name: nameController.text.trim(),
                            colorCode: colorController.text.trim(),
                          ),
                        );
                        if (context.mounted) {
                          Navigator.of(context).pop();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                success
                                    ? 'Kategori oluşturuldu.'
                                    : projects.errorMessage ??
                                          'Kategori oluşturulamadı.',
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
          );
        },
      ),
    );
  }

  Color _parseColor(String value) {
    final hex = value.replaceFirst('#', '');
    if (hex.length == 6) {
      return Color(int.parse('FF$hex', radix: 16));
    }
    return const Color(0xFF2563EB);
  }
}
