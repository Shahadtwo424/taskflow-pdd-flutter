import 'package:flutter/material.dart';

import 'dashboard_screen.dart';
import 'profile_settings_screen.dart';
import 'projects_list_screen.dart';
import 'notifications_screen.dart';
import 'tasks_list_screen.dart';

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
      const TasksListScreen(),
      const NotificationsScreen(),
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
