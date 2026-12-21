import 'package:flutter/material.dart';

import 'dashboard_screen.dart';
import 'profile_settings_screen.dart';
import 'projects_list_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final screens = <Widget>[
      const DashboardScreen(),
      const ProjectsListScreen(),
      const _TaskFlowEmptyScreen(
        title: 'Görevlerim',
        message: 'Görev modülü henüz aktif değildir.',
        icon: Icons.task_alt_outlined,
      ),
      const _TaskFlowEmptyScreen(
        title: 'Bildirimler',
        message: 'Henüz bildirim bulunmuyor.',
        icon: Icons.notifications_none_outlined,
      ),
      const ProfileSettingsScreen(),
    ];
    return Scaffold(
      body: IndexedStack(index: _index, children: screens),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (value) => setState(() => _index = value),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Ana Sayfa',
          ),
          NavigationDestination(
            icon: Icon(Icons.folder_outlined),
            selectedIcon: Icon(Icons.folder),
            label: 'Projeler',
          ),
          NavigationDestination(
            icon: Icon(Icons.task_alt_outlined),
            label: 'Görevlerim',
          ),
          NavigationDestination(
            icon: Icon(Icons.notifications_outlined),
            label: 'Bildirimler',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}

class _TaskFlowEmptyScreen extends StatelessWidget {
  const _TaskFlowEmptyScreen({
    required this.title,
    required this.message,
    required this.icon,
  });

  final String title;
  final String message;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56),
            const SizedBox(height: 16),
            Text(message),
          ],
        ),
      ),
    );
  }
}
