import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/user_model.dart';
import '../providers/auth_provider.dart';
import '../widgets/empty_state_widget.dart';
import '../widgets/error_state_widget.dart';
import '../widgets/loading_widget.dart';

class UsersRolesScreen extends StatelessWidget {
  const UsersRolesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    if (!auth.isAdmin) {
      return Scaffold(
        appBar: AppBar(title: const Text('Kullanıcılar ve Roller')),
        body: const Center(
          child: Text('Bu ekranı görüntülemek için admin yetkiniz gerekir.'),
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Kullanıcılar ve Roller')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                labelText: 'Ad veya e-posta ara',
              ),
              onChanged: auth.setUserSearch,
            ),
          ),
          Expanded(
            child: StreamBuilder(
              stream: auth.watchUsers(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const LoadingWidget(
                    message: 'Kullanıcılar yükleniyor...',
                  );
                }
                if (snapshot.hasError) {
                  return ErrorStateWidget(
                    message: 'Kullanıcılar yüklenemedi.',
                    onRetry: () => auth.setUserSearch(auth.userSearch),
                  );
                }
                final users = auth.filterUsers(snapshot.data ?? []);
                if (users.isEmpty) {
                  return const EmptyStateWidget(
                    message: 'Kullanıcı bulunamadı.',
                    icon: Icons.person_off_outlined,
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  itemCount: users.length,
                  itemBuilder: (context, index) {
                    final user = users[index];
                    return Card(
                      child: ListTile(
                        leading: CircleAvatar(
                          child: Text(
                            user.fullName.isEmpty
                                ? '?'
                                : user.fullName[0].toUpperCase(),
                          ),
                        ),
                        title: Text(user.fullName),
                        subtitle: Text(
                          '${user.email}\n${user.role} • ${user.isActive ? 'Aktif' : 'Pasif'}',
                        ),
                        isThreeLine: true,
                        trailing: const Icon(Icons.edit_outlined),
                        onTap: () => _showEditor(context, auth, user),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showEditor(
    BuildContext context,
    AuthProvider auth,
    UserModel user,
  ) async {
    var role = user.role;
    var isActive = user.isActive;
    final rateController = TextEditingController(
      text: user.hourlyRate.toStringAsFixed(2),
    );
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => StatefulBuilder(
        builder: (sheetContext, setSheetState) => Padding(
          padding: EdgeInsets.fromLTRB(
            16,
            16,
            16,
            MediaQuery.viewInsetsOf(sheetContext).bottom + 16,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                user.fullName,
                style: Theme.of(sheetContext).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: role,
                decoration: const InputDecoration(labelText: 'Rol'),
                items: const [
                  DropdownMenuItem(value: 'admin', child: Text('Admin')),
                  DropdownMenuItem(
                    value: 'team_lead',
                    child: Text('Takım Lideri'),
                  ),
                  DropdownMenuItem(value: 'member', child: Text('Üye')),
                ],
                onChanged: (value) => setSheetState(() => role = value ?? role),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: rateController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(labelText: 'Saatlik ücret'),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Hesap aktif'),
                value: isActive,
                onChanged: (value) => setSheetState(() => isActive = value),
              ),
              const SizedBox(height: 8),
              ElevatedButton(
                onPressed: () async {
                  final rate =
                      double.tryParse(rateController.text.trim()) ?? -1;
                  if (rate < 0) {
                    ScaffoldMessenger.of(sheetContext).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Saatlik ücret sıfır veya pozitif olmalıdır.',
                        ),
                      ),
                    );
                    return;
                  }
                  final success = await auth.updateUserByAdmin(
                    user,
                    role: role,
                    hourlyRate: rate,
                    isActive: isActive,
                  );
                  if (sheetContext.mounted) {
                    Navigator.of(sheetContext).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          success
                              ? 'Kullanıcı güncellendi.'
                              : auth.errorMessage ??
                                    'Kullanıcı güncellenemedi.',
                        ),
                        backgroundColor: success ? Colors.green : null,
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
