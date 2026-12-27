import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/theme/app_theme.dart';
import 'firebase_options.dart';
import 'providers/auth_provider.dart';
import 'providers/project_provider.dart';
import 'providers/task_provider.dart';
import 'providers/time_budget_provider.dart';
import 'screens/app_shell.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/projects_list_screen.dart';
import 'screens/project_detail_screen.dart';
import 'screens/create_edit_project_screen.dart';
import 'screens/milestones_screen.dart';
import 'screens/tasks_list_screen.dart';
import 'screens/task_detail_screen.dart';
import 'screens/create_edit_task_screen.dart';
import 'screens/subtasks_screen.dart';
import 'screens/time_logs_screen.dart';
import 'screens/invoices_budget_screen.dart';
import 'screens/notifications_screen.dart';
import 'screens/profile_settings_screen.dart';
import 'screens/users_roles_screen.dart';
import 'screens/workspace_category_screen.dart';
import 'core/constants/app_routes.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => ProjectProvider()),
        ChangeNotifierProvider(create: (_) => TaskProvider()),
        ChangeNotifierProvider(create: (_) => TimeBudgetProvider()),
      ],
      child: const TaskFlowApp(),
    ),
  );
}

class TaskFlowApp extends StatelessWidget {
  const TaskFlowApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TaskFlow',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const AuthGate(),
      onGenerateRoute: (settings) {
        final arguments = settings.arguments;
        Widget page;
        switch (settings.name) {
          case AppRoutes.login:
            page = const LoginScreen();
            break;
          case AppRoutes.register:
            page = const RegisterScreen();
            break;
          case AppRoutes.dashboard:
            page = const DashboardScreen();
            break;
          case AppRoutes.projects:
            page = const ProjectsListScreen();
            break;
          case AppRoutes.projectDetail:
            page = ProjectDetailScreen(
              projectId: arguments is String ? arguments : '',
            );
            break;
          case AppRoutes.createProject:
            page = const CreateEditProjectScreen();
            break;
          case AppRoutes.milestones:
            page = MilestonesScreen(
              projectId: arguments is String ? arguments : '',
            );
            break;
          case AppRoutes.tasks:
            page = TasksListScreen(
              projectId: arguments is String ? arguments : null,
            );
            break;
          case AppRoutes.taskDetail:
            page = TaskDetailScreen(
              taskId: arguments is String ? arguments : '',
            );
            break;
          case AppRoutes.createTask:
            page = CreateEditTaskScreen(
              projectId: arguments is String ? arguments : null,
            );
            break;
          case '/tasks/subtasks':
            page = SubtasksScreen(taskId: arguments is String ? arguments : '');
            break;
          case AppRoutes.timeLogs:
            page = TimeLogsScreen(
              taskId: arguments is String ? arguments : null,
            );
            break;
          case AppRoutes.invoices:
            page = InvoicesBudgetScreen(
              projectId: arguments is String ? arguments : '',
            );
            break;
          case AppRoutes.notifications:
            page = const NotificationsScreen();
            break;
          case AppRoutes.profile:
            page = const ProfileSettingsScreen();
            break;
          case AppRoutes.usersAndRoles:
            page = const UsersRolesScreen();
            break;
          case '/workspace-category':
            page = const WorkspaceCategoryScreen();
            break;
          default:
            page = const AppShell();
        }
        return MaterialPageRoute<void>(
          builder: (_) => page,
          settings: settings,
        );
      },
    );
  }
}

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await context.read<AuthProvider>().initialize();
      if (mounted) setState(() => _initialized = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_initialized) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final auth = context.watch<AuthProvider>();
    return auth.isAuthenticated ? const AppShell() : const LoginScreen();
  }
}
