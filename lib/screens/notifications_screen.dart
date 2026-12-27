import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/time_budget_provider.dart';
import '../widgets/empty_state_widget.dart';
import '../widgets/loading_widget.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final budget = context.watch<TimeBudgetProvider>();
    final uid = auth.user?.uid;
    if (uid == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Bildirimler')),
        body: const Center(child: Text('Oturum bulunamadı.')),
      );
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Bildirimler')),
      body: StreamBuilder(
        stream: budget.watchNotifications(uid),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingWidget(message: 'Bildirimler yükleniyor...');
          }
          final notifications = snapshot.data ?? [];
          if (notifications.isEmpty) {
            return const EmptyStateWidget(
              message: 'Yeni bildiriminiz bulunmuyor.',
              icon: Icons.notifications_none_outlined,
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: notifications.length,
            itemBuilder: (context, index) {
              final notification = notifications[index];
              return Card(
                color: notification.isRead ? null : const Color(0xFFE0F2FE),
                child: ListTile(
                  leading: Icon(
                    notification.type == 'budget_alert'
                        ? Icons.warning_amber_outlined
                        : Icons.notifications_outlined,
                  ),
                  title: Text(notification.title),
                  subtitle: Text(notification.message),
                  trailing: notification.isRead
                      ? null
                      : TextButton(
                          onPressed: () => budget.markNotificationRead(
                            notification.notificationId,
                          ),
                          child: const Text('Okundu'),
                        ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
