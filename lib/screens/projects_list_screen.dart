import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/project_provider.dart';
import '../widgets/empty_state_widget.dart';
import '../widgets/error_state_widget.dart';
import '../widgets/loading_widget.dart';
import 'create_edit_project_screen.dart';
import 'project_detail_screen.dart';

class ProjectsListScreen extends StatelessWidget {
  const ProjectsListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final provider = context.watch<ProjectProvider>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Projeler'),
        actions: [
          if (auth.canManageProjects)
            IconButton(
              tooltip: 'Yeni proje',
              icon: const Icon(Icons.add),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const CreateEditProjectScreen(),
                ),
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: TextField(
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                labelText: 'Projelerde ara',
              ),
              onChanged: provider.setSearchQuery,
            ),
          ),
          SizedBox(
            height: 56,
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              scrollDirection: Axis.horizontal,
              children: [
                for (final item in const [
                  ('all', 'Tümü'),
                  ('active', 'Aktif'),
                  ('completed', 'Tamamlanan'),
                  ('on_hold', 'Beklemede'),
                ])
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: ChoiceChip(
                      label: Text(item.$2),
                      selected: provider.statusFilter == item.$1,
                      onSelected: (_) => provider.setStatusFilter(item.$1),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: StreamBuilder(
              stream: provider.watchProjects(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const LoadingWidget(message: 'Projeler yükleniyor...');
                }
                if (snapshot.hasError) {
                  return ErrorStateWidget(
                    message: 'Projeler yüklenemedi.',
                    onRetry: () =>
                        provider.setSearchQuery(provider.searchQuery),
                  );
                }
                final projects = provider.filterProjects(snapshot.data ?? []);
                if (projects.isEmpty) {
                  return EmptyStateWidget(
                    message: 'Gösterilecek proje bulunmuyor.',
                    icon: Icons.folder_off_outlined,
                    actionLabel: auth.canManageProjects ? 'Yeni Proje' : null,
                    onAction: auth.canManageProjects
                        ? () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const CreateEditProjectScreen(),
                            ),
                          )
                        : null,
                  );
                }
                return RefreshIndicator(
                  onRefresh: () async {},
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: projects.length,
                    itemBuilder: (context, index) {
                      final project = projects[index];
                      final ratio = project.totalBudget <= 0
                          ? 0.0
                          : project.spentBudget / project.totalBudget;
                      return Card(
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(16),
                          title: Text(project.title),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 4),
                              Text(project.description),
                              const SizedBox(height: 8),
                              LinearProgressIndicator(
                                value: ratio.clamp(0.0, 1.0),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${project.status} • ${project.spentBudget.toStringAsFixed(0)} / ${project.totalBudget.toStringAsFixed(0)}',
                              ),
                            ],
                          ),
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => ProjectDetailScreen(
                                projectId: project.projectId,
                              ),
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
}
