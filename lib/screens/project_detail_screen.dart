// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';

// import '../models/project_member_model.dart';
// import '../providers/auth_provider.dart';
// import '../providers/project_provider.dart';
// import '../widgets/empty_state_widget.dart';
// import '../widgets/error_state_widget.dart';
// import '../widgets/loading_widget.dart';
// import 'create_edit_project_screen.dart';
// import 'milestones_screen.dart';
// import 'tasks_list_screen.dart';
// import 'time_logs_screen.dart';
// import 'invoices_budget_screen.dart';

// class ProjectDetailScreen extends StatelessWidget {
//   const ProjectDetailScreen({super.key, required this.projectId});

//   final String projectId;

//   @override
//   Widget build(BuildContext context) {
//     final auth = context.watch<AuthProvider>();
//     final projects = context.watch<ProjectProvider>();
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Proje Detayı'),
//         actions: [
//           if (auth.canManageProjects)
//             StreamBuilder(
//               stream: projects.watchProject(projectId),
//               builder: (context, snapshot) {
//                 final project = snapshot.data;
//                 return PopupMenuButton<String>(
//                   onSelected: (value) async {
//                     if (value == 'edit' && project != null) {
//                       Navigator.of(context).push(
//                         MaterialPageRoute(
//                           builder: (_) =>
//                               CreateEditProjectScreen(project: project),
//                         ),
//                       );
//                     }
//                     if (value == 'delete' && auth.isAdmin && project != null) {
//                       final confirmed = await showDialog<bool>(
//                         context: context,
//                         builder: (_) => AlertDialog(
//                           title: const Text('Projeyi sil'),
//                           content: const Text(
//                             'Bu proje ve ilişkili verileri silmek istiyor musunuz?',
//                           ),
//                           actions: [
//                             TextButton(
//                               onPressed: () => Navigator.of(context).pop(false),
//                               child: const Text('Vazgeç'),
//                             ),
//                             ElevatedButton(
//                               onPressed: () => Navigator.of(context).pop(true),
//                               child: const Text('Sil'),
//                             ),
//                           ],
//                         ),
//                       );
//                       if (confirmed == true) {
//                         final success = await projects.deleteProject(projectId);
//                         if (context.mounted) {
//                           Navigator.of(context).pop();
//                           ScaffoldMessenger.of(context).showSnackBar(
//                             SnackBar(
//                               content: Text(
//                                 success
//                                     ? 'Proje silindi.'
//                                     : projects.errorMessage ??
//                                           'Proje silinemedi.',
//                               ),
//                             ),
//                           );
//                         }
//                       }
//                     }
//                   },
//                   itemBuilder: (_) => [
//                     const PopupMenuItem(value: 'edit', child: Text('Düzenle')),
//                     if (auth.isAdmin)
//                       const PopupMenuItem(value: 'delete', child: Text('Sil')),
//                   ],
//                 );
//               },
//             ),
//         ],
//       ),
//       body: StreamBuilder(
//         stream: projects.watchProject(projectId),
//         builder: (context, snapshot) {
//           if (snapshot.connectionState == ConnectionState.waiting) {
//             return const LoadingWidget(message: 'Proje yükleniyor...');
//           }
//           if (snapshot.hasError) {
//             return ErrorStateWidget(
//               message: 'Proje bilgileri yüklenemedi.',
//               onRetry: projects.refresh,
//             );
//           }
//           final project = snapshot.data;
//           if (project == null) {
//             return const EmptyStateWidget(
//               message: 'Proje bulunamadı.',
//               icon: Icons.folder_off_outlined,
//             );
//           }
//           final ratio = project.totalBudget <= 0
//               ? 0.0
//               : project.spentBudget / project.totalBudget;
//           return ListView(
//             padding: const EdgeInsets.all(16),
//             children: [
//               Text(
//                 project.title,
//                 style: Theme.of(context).textTheme.headlineSmall,
//               ),
//               const SizedBox(height: 8),
//               Text(project.description),
//               const SizedBox(height: 16),
//               Card(
//                 child: Padding(
//                   padding: const EdgeInsets.all(16),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         'Bütçe kullanımı',
//                         style: Theme.of(context).textTheme.titleMedium,
//                       ),
//                       const SizedBox(height: 8),
//                       LinearProgressIndicator(
//                         value: ratio.clamp(0.0, 1.0),
//                         minHeight: 10,
//                       ),
//                       const SizedBox(height: 8),
//                       Text(
//                         '${project.spentBudget.toStringAsFixed(0)} / ${project.totalBudget.toStringAsFixed(0)}',
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//               const SizedBox(height: 16),
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   Text(
//                     'Ekip üyeleri',
//                     style: Theme.of(context).textTheme.titleMedium,
//                   ),
//                   if (auth.canManageProjects)
//                     TextButton.icon(
//                       onPressed: () =>
//                           _showAddMember(context, project.projectId),
//                       icon: const Icon(Icons.person_add_outlined),
//                       label: const Text('Üye ekle'),
//                     ),
//                 ],
//               ),
//               StreamBuilder(
//                 stream: projects.watchProjectMembers(projectId),
//                 builder: (context, memberSnapshot) {
//                   if (memberSnapshot.connectionState ==
//                       ConnectionState.waiting) {
//                     return const LoadingWidget(message: 'Üyeler yükleniyor...');
//                   }
//                   final members = memberSnapshot.data ?? [];
//                   if (members.isEmpty) {
//                     return const EmptyStateWidget(
//                       message: 'Bu projeye ekip üyesi atanmadı.',
//                       icon: Icons.group_off_outlined,
//                     );
//                   }
//                   return Column(
//                     children: members
//                         .map(
//                           (member) => Card(
//                             child: ListTile(
//                               leading: const CircleAvatar(
//                                 child: Icon(Icons.person_outline),
//                               ),
//                               title: Text(member.userId),
//                               subtitle: Text(member.projectRole),
//                               trailing: auth.canManageProjects
//                                   ? IconButton(
//                                       tooltip: 'Üyeyi çıkar',
//                                       icon: const Icon(
//                                         Icons.remove_circle_outline,
//                                       ),
//                                       onPressed: () async {
//                                         final success = await projects
//                                             .removeProjectMember(
//                                               member.memberDocId,
//                                             );
//                                         if (context.mounted) {
//                                           ScaffoldMessenger.of(
//                                             context,
//                                           ).showSnackBar(
//                                             SnackBar(
//                                               content: Text(
//                                                 success
//                                                     ? 'Üye projeden çıkarıldı.'
//                                                     : projects.errorMessage ??
//                                                           'Üye çıkarılamadı.',
//                                               ),
//                                             ),
//                                           );
//                                         }
//                                       },
//                                     )
//                                   : null,
//                             ),
//                           ),
//                         )
//                         .toList(),
//                   );
//                 },
//               ),
//               const SizedBox(height: 16),
//               Card(
//                 child: ListTile(
//                   leading: const Icon(Icons.flag_outlined),
//                   title: const Text('Kilometre taşları'),
//                   trailing: const Icon(Icons.chevron_right),
//                   onTap: () => Navigator.of(context).push(
//                     MaterialPageRoute(
//                       builder: (_) => MilestonesScreen(projectId: projectId),
//                     ),
//                   ),
//                 ),
//               ),
//               const SizedBox(height: 8),
//               Card(
//                 child: ListTile(
//                   leading: const Icon(Icons.task_alt_outlined),
//                   title: const Text('Görevler'),
//                   trailing: const Icon(Icons.chevron_right),
//                   onTap: () => Navigator.of(context).push(
//                     MaterialPageRoute(
//                       builder: (_) =>
//                           TasksListScreen(projectId: project.projectId),
//                     ),
//                   ),
//                 ),
//               ),
//               const SizedBox(height: 8),
//               Card(
//                 child: ListTile(
//                   leading: const Icon(Icons.schedule_outlined),
//                   title: const Text('Çalışma süreleri'),
//                   trailing: const Icon(Icons.chevron_right),
//                   onTap: () => Navigator.of(context).push(
//                     MaterialPageRoute(
//                       builder: (_) =>
//                           TimeLogsScreen(projectId: project.projectId),
//                     ),
//                   ),
//                 ),
//               ),
//               if (auth.canManageProjects) ...[
//                 const SizedBox(height: 8),
//                 Card(
//                   child: ListTile(
//                     leading: const Icon(Icons.account_balance_wallet_outlined),
//                     title: const Text('Bütçe ve faturalar'),
//                     trailing: const Icon(Icons.chevron_right),
//                     onTap: () => Navigator.of(context).push(
//                       MaterialPageRoute(
//                         builder: (_) =>
//                             InvoicesBudgetScreen(projectId: project.projectId),
//                       ),
//                     ),
//                   ),
//                 ),
//               ],
//             ],
//           );
//         },
//       ),
//     );
//   }

//   Future<void> _showAddMember(BuildContext context, String projectId) async {
//     final auth = context.read<AuthProvider>();
//     final projects = context.read<ProjectProvider>();
//     await showModalBottomSheet(
//       context: context,
//       isScrollControlled: true,
//       builder: (_) => StreamBuilder(
//         stream: auth.watchUsers(),
//         builder: (context, snapshot) {
//           if (snapshot.connectionState == ConnectionState.waiting) {
//             return const SizedBox(height: 260, child: LoadingWidget());
//           }
//           final users = snapshot.data ?? [];
//           if (users.isEmpty) {
//             return const SizedBox(
//               height: 260,
//               child: EmptyStateWidget(message: 'Kullanıcı bulunamadı.'),
//             );
//           }
//           return SafeArea(
//             child: ListView(
//               shrinkWrap: true,
//               padding: const EdgeInsets.all(16),
//               children: users
//                   .where((user) => user.isActive)
//                   .map(
//                     (user) => ListTile(
//                       leading: const CircleAvatar(
//                         child: Icon(Icons.person_outline),
//                       ),
//                       title: Text(user.fullName),
//                       subtitle: Text(user.email),
//                       onTap: () async {
//                         final member = ProjectMemberModel(
//                           memberDocId: '${user.uid}_$projectId',
//                           projectId: projectId,
//                           userId: user.uid,
//                           projectRole: 'member',
//                           joinedAt: DateTime.now(),
//                         );
//                         final success = await projects.addProjectMember(member);
//                         if (context.mounted) {
//                           Navigator.of(context).pop();
//                           ScaffoldMessenger.of(context).showSnackBar(
//                             SnackBar(
//                               content: Text(
//                                 success
//                                     ? 'Üye projeye eklendi.'
//                                     : projects.errorMessage ??
//                                           'Üye eklenemedi.',
//                               ),
//                             ),
//                           );
//                         }
//                       },
//                     ),
//                   )
//                   .toList(),
//             ),
//           );
//         },
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/project_member_model.dart';
import '../providers/auth_provider.dart';
import '../providers/project_provider.dart';
import '../widgets/empty_state_widget.dart';
import '../widgets/error_state_widget.dart';
import '../widgets/loading_widget.dart';
import 'create_edit_project_screen.dart';
import 'milestones_screen.dart';
import 'tasks_list_screen.dart';
import 'time_logs_screen.dart';
import 'invoices_budget_screen.dart';

class ProjectDetailScreen extends StatelessWidget {
  const ProjectDetailScreen({super.key, required this.projectId});

  final String projectId;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final projects = context.watch<ProjectProvider>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Proje Detayı'),
        actions: [
          if (auth.canManageProjects)
            StreamBuilder(
              stream: projects.watchProject(projectId),
              builder: (context, snapshot) {
                final project = snapshot.data;
                return PopupMenuButton<String>(
                  onSelected: (value) async {
                    if (value == 'edit' && project != null) {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) =>
                              CreateEditProjectScreen(project: project),
                        ),
                      );
                    }
                    if (value == 'delete' && auth.isAdmin && project != null) {
                      final confirmed = await showDialog<bool>(
                        context: context,
                        builder: (_) => AlertDialog(
                          title: const Text('Projeyi sil'),
                          content: const Text(
                            'Bu proje ve ilişkili verileri silmek istiyor musunuz?',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.of(context).pop(false),
                              child: const Text('Vazgeç'),
                            ),
                            ElevatedButton(
                              onPressed: () => Navigator.of(context).pop(true),
                              child: const Text('Sil'),
                            ),
                          ],
                        ),
                      );
                      if (confirmed == true) {
                        final success = await projects.deleteProject(projectId);
                        if (context.mounted) {
                          Navigator.of(context).pop();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                success
                                    ? 'Proje silindi.'
                                    : projects.errorMessage ??
                                          'Proje silinemedi.',
                              ),
                            ),
                          );
                        }
                      }
                    }
                  },
                  itemBuilder: (_) => [
                    const PopupMenuItem(value: 'edit', child: Text('Düzenle')),
                    if (auth.isAdmin)
                      const PopupMenuItem(value: 'delete', child: Text('Sil')),
                  ],
                );
              },
            ),
        ],
      ),
      body: StreamBuilder(
        stream: projects.watchProject(projectId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingWidget(message: 'Proje yükleniyor...');
          }
          if (snapshot.hasError) {
            return ErrorStateWidget(
              message: 'Proje bilgileri yüklenemedi.',
              onRetry: projects.refresh,
            );
          }
          final project = snapshot.data;
          if (project == null) {
            return const EmptyStateWidget(
              message: 'Proje bulunamadı.',
              icon: Icons.folder_off_outlined,
            );
          }
          final ratio = project.totalBudget <= 0
              ? 0.0
              : project.spentBudget / project.totalBudget;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                project.title,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text(project.description),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Bütçe kullanımı',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      LinearProgressIndicator(
                        value: ratio.clamp(0.0, 1.0),
                        minHeight: 10,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${project.spentBudget.toStringAsFixed(0)} / ${project.totalBudget.toStringAsFixed(0)}',
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Ekip üyeleri',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  if (auth.canManageProjects)
                    TextButton.icon(
                      onPressed: () =>
                          _showAddMember(context, project.projectId),
                      icon: const Icon(Icons.person_add_outlined),
                      label: const Text('Üye ekle'),
                    ),
                ],
              ),
              StreamBuilder(
                stream: auth.watchUsers(),
                builder: (context, usersSnapshot) {
                  final usersMap = {
                    for (final u in (usersSnapshot.data ?? [])) u.uid: u,
                  };
                  return StreamBuilder(
                    stream: projects.watchProjectMembers(projectId),
                    builder: (context, memberSnapshot) {
                      if (memberSnapshot.connectionState ==
                          ConnectionState.waiting) {
                        return const LoadingWidget(
                          message: 'Üyeler yükleniyor...',
                        );
                      }
                      final members = memberSnapshot.data ?? [];
                      if (members.isEmpty) {
                        return const EmptyStateWidget(
                          message: 'Bu projeye ekip üyesi atanmadı.',
                          icon: Icons.group_off_outlined,
                        );
                      }
                      return Column(
                        children: members.map((member) {
                          final user = usersMap[member.userId];
                          final displayName =
                              user != null && user.fullName.isNotEmpty
                              ? user.fullName
                              : member.userId;
                          return Card(
                            child: ListTile(
                              leading: const CircleAvatar(
                                child: Icon(Icons.person_outline),
                              ),
                              title: Text(displayName),
                              subtitle: Text(
                                user != null
                                    ? '${user.email} • ${member.projectRole}'
                                    : member.projectRole,
                              ),
                              trailing: auth.canManageProjects
                                  ? IconButton(
                                      tooltip: 'Üyeyi çıkar',
                                      icon: const Icon(
                                        Icons.remove_circle_outline,
                                      ),
                                      onPressed: () async {
                                        final success = await projects
                                            .removeProjectMember(
                                              member.memberDocId,
                                            );
                                        if (context.mounted) {
                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                success
                                                    ? 'Üye projeden çıkarıldı.'
                                                    : projects.errorMessage ??
                                                          'Üye çıkarılamadı.',
                                              ),
                                            ),
                                          );
                                        }
                                      },
                                    )
                                  : null,
                            ),
                          );
                        }).toList(),
                      );
                    },
                  );
                },
              ),
              const SizedBox(height: 16),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.flag_outlined),
                  title: const Text('Kilometre taşları'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => MilestonesScreen(projectId: projectId),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.task_alt_outlined),
                  title: const Text('Görevler'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) =>
                          TasksListScreen(projectId: project.projectId),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.schedule_outlined),
                  title: const Text('Çalışma süreleri'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) =>
                          TimeLogsScreen(projectId: project.projectId),
                    ),
                  ),
                ),
              ),
              if (auth.canManageProjects) ...[
                const SizedBox(height: 8),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.account_balance_wallet_outlined),
                    title: const Text('Bütçe ve faturalar'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) =>
                            InvoicesBudgetScreen(projectId: project.projectId),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  Future<void> _showAddMember(BuildContext context, String projectId) async {
    final auth = context.read<AuthProvider>();
    final projects = context.read<ProjectProvider>();
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => StreamBuilder(
        stream: auth.watchUsers(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const SizedBox(height: 260, child: LoadingWidget());
          }
          final users = snapshot.data ?? [];
          if (users.isEmpty) {
            return const SizedBox(
              height: 260,
              child: EmptyStateWidget(message: 'Kullanıcı bulunamadı.'),
            );
          }
          return SafeArea(
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.all(16),
              children: users
                  .where((user) => user.isActive)
                  .map(
                    (user) => ListTile(
                      leading: const CircleAvatar(
                        child: Icon(Icons.person_outline),
                      ),
                      title: Text(user.fullName),
                      subtitle: Text(user.email),
                      onTap: () async {
                        final member = ProjectMemberModel(
                          memberDocId: '${user.uid}_$projectId',
                          projectId: projectId,
                          userId: user.uid,
                          projectRole: 'member',
                          joinedAt: DateTime.now(),
                        );
                        final success = await projects.addProjectMember(member);
                        if (context.mounted) {
                          Navigator.of(context).pop();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                success
                                    ? 'Üye projeye eklendi.'
                                    : projects.errorMessage ??
                                          'Üye eklenemedi.',
                              ),
                            ),
                          );
                        }
                      },
                    ),
                  )
                  .toList(),
            ),
          );
        },
      ),
    );
  }
}
