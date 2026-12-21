import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/project_provider.dart';
import '../widgets/empty_state_widget.dart';
import '../widgets/error_state_widget.dart';
import '../widgets/loading_widget.dart';
import 'project_detail_screen.dart';
import 'users_roles_screen.dart';
import 'workspace_category_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final projects = context.watch<ProjectProvider>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ana Sayfa'),
        actions: [
          if (auth.isAdmin)
            IconButton(
              tooltip: 'Kullanıcılar ve Roller',
              icon: const Icon(Icons.manage_accounts_outlined),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const UsersRolesScreen()),
              ),
            ),
          if (auth.isAdmin)
            IconButton(
              tooltip: 'Çalışma Alanları',
              icon: const Icon(Icons.apartment_outlined),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const WorkspaceCategoryScreen(),
                ),
              ),
            ),
        ],
      ),
      body: StreamBuilder(
        stream: projects.watchProjects(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingWidget(message: 'Projeler yükleniyor...');
          }
          if (snapshot.hasError) {
            return ErrorStateWidget(
              message: 'Projeler yüklenemedi.',
              onRetry: () => context.read<ProjectProvider>().refresh(),
            );
          }
          var items = snapshot.data ?? [];
          if (auth.isMember) {
            items = items
                .where((project) => project.leadId == auth.user?.uid)
                .toList();
          }
          final active = items.where((item) => item.status == 'active').length;
          final completed = items
              .where((item) => item.status == 'completed')
              .length;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                'Merhaba, ${auth.user?.fullName ?? ''}',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _StatCard(
                      title: 'Aktif Proje',
                      value: '$active',
                      color: const Color(0xFF2563EB),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _StatCard(
                      title: 'Tamamlanan',
                      value: '$completed',
                      color: const Color(0xFF16A34A),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Text(
                'Aktif projeler',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              if (items.isEmpty)
                const EmptyStateWidget(
                  message: 'Aktif veya atanan proje bulunmuyor.',
                  icon: Icons.folder_off_outlined,
                )
              else
                ...items
                    .where((item) => item.status == 'active')
                    .map(
                      (project) => Card(
                        child: ListTile(
                          title: Text(project.title),
                          subtitle: Text(project.description),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => ProjectDetailScreen(
                                projectId: project.projectId,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
            ],
          );
        },
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.title,
    required this.value,
    required this.color,
  });

  final String title;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title),
            const SizedBox(height: 8),
            Text(
              value,
              style: Theme.of(context).textTheme.headlineMedium
                  ?.copyWith(color: color, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}
