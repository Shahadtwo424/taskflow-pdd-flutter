import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:taskflow/models/user_model.dart';
import 'package:taskflow/providers/auth_provider.dart';
import 'package:taskflow/screens/invoices_budget_screen.dart';
import 'package:taskflow/screens/users_roles_screen.dart';

void main() {
  UserModel user(String role) => UserModel(
    uid: '$role-user',
    fullName: role,
    email: '$role@example.com',
    role: role,
    hourlyRate: 50,
    isActive: true,
    createdAt: DateTime(2026, 1, 1),
  );

  testWidgets('member cannot access Users & Roles screen', (tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => AuthProvider(initialUser: user('member')),
        child: const MaterialApp(home: UsersRolesScreen()),
      ),
    );

    expect(
      find.text('Bu ekranı görüntülemek için admin yetkiniz gerekir.'),
      findsOneWidget,
    );
  });

  testWidgets('member cannot access invoice and budget screen', (tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => AuthProvider(initialUser: user('member')),
        child: const MaterialApp(
          home: InvoicesBudgetScreen(projectId: 'project-1'),
        ),
      ),
    );

    expect(
      find.text('Bu ekranı görüntülemek için yetkiniz yok.'),
      findsOneWidget,
    );
  });
}
