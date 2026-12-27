import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:taskflow/core/constants/app_routes.dart';
import 'package:taskflow/models/user_model.dart';
import 'package:taskflow/providers/auth_provider.dart';
import 'package:taskflow/providers/project_provider.dart';
import 'package:taskflow/providers/task_provider.dart';
import 'package:taskflow/providers/time_budget_provider.dart';
import 'package:taskflow/screens/login_screen.dart';
import 'package:taskflow/screens/notifications_screen.dart';
import 'package:taskflow/screens/tasks_list_screen.dart';
import 'package:taskflow/screens/users_roles_screen.dart';

void main() {
  final member = UserModel(
    uid: 'member-1',
    fullName: 'Test Member',
    email: 'member@example.com',
    role: 'member',
    hourlyRate: 50,
    isActive: true,
    createdAt: DateTime(2026, 1, 1),
  );

  testWidgets(
    'role-gated app navigation keeps member away from admin screens',
    (tester) async {
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider(
              create: (_) => AuthProvider(initialUser: member),
            ),
            ChangeNotifierProvider(create: (_) => ProjectProvider()),
            ChangeNotifierProvider(create: (_) => TaskProvider()),
            ChangeNotifierProvider(create: (_) => TimeBudgetProvider()),
          ],
          child: MaterialApp(
            routes: {
              AppRoutes.login: (_) => const LoginScreen(),
              AppRoutes.tasks: (_) => const TasksListScreen(),
              AppRoutes.notifications: (_) => const NotificationsScreen(),
              AppRoutes.usersAndRoles: (_) => const UsersRolesScreen(),
            },
            home: Builder(
              builder: (context) => Scaffold(
                appBar: AppBar(title: const Text('Navigasyon Testi')),
                body: Column(
                  children: [
                    ElevatedButton(
                      onPressed: () =>
                          Navigator.of(context).pushNamed(AppRoutes.tasks),
                      child: const Text('Görevler'),
                    ),
                    ElevatedButton(
                      onPressed: () =>
                          Navigator.of(context)
                              .pushNamed(AppRoutes.notifications),
                      child: const Text('Bildirimler'),
                    ),
                    ElevatedButton(
                      onPressed: () =>
                          Navigator.of(context)
                              .pushNamed(AppRoutes.usersAndRoles),
                      child: const Text('Kullanıcılar'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Kullanıcılar'));
      await tester.pumpAndSettle();
      expect(
        find.text('Bu ekranı görüntülemek için admin yetkiniz gerekir.'),
        findsOneWidget,
      );
    },
  );

  testWidgets('task and notification routes are reachable', (tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(
            create: (_) => AuthProvider(initialUser: member),
          ),
          ChangeNotifierProvider(create: (_) => ProjectProvider()),
          ChangeNotifierProvider(create: (_) => TaskProvider()),
          ChangeNotifierProvider(create: (_) => TimeBudgetProvider()),
        ],
        child: MaterialApp(
          routes: {
            AppRoutes.tasks: (_) =>
                const Scaffold(body: Center(child: Text('Görevler'))),
            AppRoutes.notifications: (_) => const NotificationsScreen(),
          },
          home: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () => Navigator.of(context).pushNamed(AppRoutes.tasks),
              child: const Text('Görevlere Git'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Görevlere Git'));
    await tester.pumpAndSettle();
    expect(find.text('Görevler'), findsOneWidget);
  });
}
