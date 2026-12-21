import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import 'users_roles_screen.dart';

class ProfileSettingsScreen extends StatefulWidget {
  const ProfileSettingsScreen({super.key});

  @override
  State<ProfileSettingsScreen> createState() => _ProfileSettingsScreenState();
}

class _ProfileSettingsScreenState extends State<ProfileSettingsScreen> {
  final _profileKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _subjectController = TextEditingController();
  final _messageController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _subjectController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;
    if (user != null && _nameController.text.isEmpty) {
      _nameController.text = user.fullName;
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: user == null
          ? const Center(child: Text('Kullanıcı oturumu bulunamadı.'))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Form(
                      key: _profileKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'Profil Bilgileri',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _nameController,
                            decoration: const InputDecoration(
                              labelText: 'Ad Soyad',
                            ),
                            validator: (value) =>
                                (value?.trim().isEmpty ?? true)
                                ? 'Ad soyad gerekli.'
                                : null,
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            initialValue: user.email,
                            enabled: false,
                            decoration: const InputDecoration(
                              labelText: 'E-posta',
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Rol: ${user.role}',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: () async {
                              if (!_profileKey.currentState!.validate()) return;
                              final success = await auth.updateProfile(
                                _nameController.text,
                              );
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    success
                                        ? 'Profil güncellendi.'
                                        : auth.errorMessage ??
                                              'Profil güncellenemedi.',
                                  ),
                                  backgroundColor: success
                                      ? Colors.green
                                      : null,
                                ),
                              );
                            },
                            child: const Text('Profili Güncelle'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                if (auth.isAdmin)
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.manage_accounts_outlined),
                      title: const Text('Kullanıcılar ve Roller'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const UsersRolesScreen(),
                        ),
                      ),
                    ),
                  ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Destek Talebi',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: _subjectController,
                          decoration: const InputDecoration(labelText: 'Konu'),
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: _messageController,
                          minLines: 3,
                          maxLines: 6,
                          decoration: const InputDecoration(labelText: 'Mesaj'),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () async {
                            if (_subjectController.text.trim().isEmpty ||
                                _messageController.text.trim().isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Konu ve mesaj alanları gerekli.',
                                  ),
                                ),
                              );
                              return;
                            }
                            final success = await auth.createSupportTicket(
                              subject: _subjectController.text,
                              message: _messageController.text,
                            );
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  success
                                      ? 'Destek talebi oluşturuldu.'
                                      : auth.errorMessage ??
                                            'Destek talebi oluşturulamadı.',
                                ),
                                backgroundColor: success ? Colors.green : null,
                              ),
                            );
                            if (success) {
                              _subjectController.clear();
                              _messageController.clear();
                            }
                          },
                          child: const Text('Destek Talebi Oluştur'),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: () async {
                    await auth.logout();
                  },
                  icon: const Icon(Icons.logout),
                  label: const Text('Güvenli Çıkış'),
                ),
              ],
            ),
    );
  }
}
