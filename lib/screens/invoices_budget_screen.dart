import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/project_provider.dart';
import '../providers/time_budget_provider.dart';
import '../widgets/empty_state_widget.dart';
import '../widgets/loading_widget.dart';

class InvoicesBudgetScreen extends StatelessWidget {
  const InvoicesBudgetScreen({super.key, required this.projectId});

  final String projectId;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    if (!auth.canManageProjects) {
      return Scaffold(
        appBar: AppBar(title: const Text('Bütçe ve Faturalar')),
        body: const Center(
          child: Text('Bu ekranı görüntülemek için yetkiniz yok.'),
        ),
      );
    }
    final projects = context.watch<ProjectProvider>();
    final budget = context.watch<TimeBudgetProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Bütçe ve Faturalar')),
      body: StreamBuilder(
        stream: projects.watchProject(projectId),
        builder: (context, projectSnapshot) {
          if (projectSnapshot.connectionState == ConnectionState.waiting) {
            return const LoadingWidget(message: 'Bütçe yükleniyor...');
          }
          final project = projectSnapshot.data;
          if (project == null) {
            return const EmptyStateWidget(
              message: 'Proje bulunamadı.',
              icon: Icons.folder_off_outlined,
            );
          }
          final ratio = project.totalBudget <= 0
              ? 0.0
              : project.spentBudget / project.totalBudget;
          final remaining = project.totalBudget - project.spentBudget;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                project.title,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Toplam bütçe',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text(project.totalBudget.toStringAsFixed(2)),
                      const SizedBox(height: 8),
                      LinearProgressIndicator(
                        value: ratio.clamp(0.0, 1.0),
                        minHeight: 10,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Harcanan: ${project.spentBudget.toStringAsFixed(2)}',
                      ),
                      Text('Kalan: ${remaining.toStringAsFixed(2)}'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text('Faturalar', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              StreamBuilder(
                stream: budget.watchInvoices(projectId),
                builder: (context, invoiceSnapshot) {
                  if (invoiceSnapshot.connectionState ==
                      ConnectionState.waiting) {
                    return const LoadingWidget(
                      message: 'Faturalar yükleniyor...',
                    );
                  }
                  final invoices = invoiceSnapshot.data ?? [];
                  if (invoices.isEmpty) {
                    return const EmptyStateWidget(
                      message: 'Bu proje için fatura bulunmuyor.',
                      icon: Icons.receipt_long_outlined,
                    );
                  }
                  return Column(
                    children: invoices
                        .map(
                          (invoice) => Card(
                            child: ListTile(
                              title: Text(invoice.amount.toStringAsFixed(2)),
                              subtitle: Text(invoice.status),
                              trailing: DropdownButton<String>(
                                value: invoice.status,
                                items: const [
                                  DropdownMenuItem(
                                    value: 'draft',
                                    child: Text('Taslak'),
                                  ),
                                  DropdownMenuItem(
                                    value: 'issued',
                                    child: Text('Kesildi'),
                                  ),
                                  DropdownMenuItem(
                                    value: 'paid',
                                    child: Text('Ödendi'),
                                  ),
                                ],
                                onChanged: budget.isLoading
                                    ? null
                                    : (status) async {
                                        if (status == null) return;
                                        final success = await budget
                                            .updateInvoiceStatus(
                                              invoice: invoice,
                                              status: status,
                                            );
                                        if (context.mounted) {
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                                SnackBar(
                                                  content: Text(
                                                    success
                                                        ? 'Fatura durumu güncellendi.'
                                                        : budget.errorMessage ?? 'Güncelleme yapılamadı.',
                                                  ),
                                                ),
                                              );
                                        }
                                      },
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }
}
