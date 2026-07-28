import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/colors.dart';
import '../../../core/utils/app_toast.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/avatar.dart';
import '../../../core/widgets/confirmation_dialog.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/fade_slide_in.dart';
import '../../../core/widgets/loading_widget.dart';
import '../../../core/widgets/ranking_bar_chart.dart';
import '../../../models/expense_status.dart';
import '../../auth/providers/auth_provider.dart';
import '../../dashboard/widgets/dashboard_shell.dart';
import '../../expenses/providers/expense_provider.dart';
import '../providers/employee_provider.dart';
import 'employee_form_screen.dart';
import '../../dashboard/widgets/stat_card.dart';
import '../../../core/widgets/skeleton.dart';

class EmployeesScreen extends ConsumerWidget {
  const EmployeesScreen({super.key});

  static const _navItems = [
    NavItem(
        icon: Icons.dashboard_outlined,
        selectedIcon: Icons.dashboard_rounded,
        label: 'Tableau de bord',
        route: '/ceo/dashboard'),
    NavItem(
        icon: Icons.people_outline_rounded,
        selectedIcon: Icons.people_rounded,
        label: 'Employés',
        route: '/ceo/employees'),
    NavItem(
        icon: Icons.pie_chart_outline_rounded,
        selectedIcon: Icons.pie_chart_rounded,
        label: 'Budgets',
        route: '/ceo/budgets'),
    NavItem(
        icon: Icons.receipt_long_outlined,
        selectedIcon: Icons.receipt_long_rounded,
        label: 'Dépenses à valider',
        route: '/ceo/expenses/pending'),
    NavItem(
        icon: Icons.notifications_none_rounded,
        selectedIcon: Icons.notifications_rounded,
        label: 'Notifications',
        route: '/notifications'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final companyId = ref.watch(authControllerProvider).user?.companyId ?? '';
    final employeesAsync = ref.watch(companyEmployeesProvider(companyId));
    final expensesAsync = ref.watch(companyExpensesProvider(companyId));

    return DashboardShell(
      title: 'Employés',
      subtitle: 'Gérez les membres de votre entreprise',
      navItems: _navItems,
      currentRoute: '/ceo/employees',
      floatingAction: FloatingActionButton.extended(
        onPressed: () => showEmployeeFormModal(context),
        icon: const Icon(Icons.person_add_alt_1_rounded),
        label: const Text('Ajouter un employé'),
      ),
      body: employeesAsync.when(
        loading: () => const ListPageSkeleton(statCount: 2, itemCount: 4),
        error: (e, st) => Center(child: Text('Erreur : $e')),
        data: (employees) {
          if (employees.isEmpty) {
            return const EmptyState(
                icon: Icons.people_outline_rounded,
                title: 'Aucun employé pour le moment');
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                expensesAsync.when(
                  loading: () => const SizedBox.shrink(),
                  error: (e, st) => const SizedBox.shrink(),
                  data: (expenses) {
                    final byEmployee = <String, double>{};
                    for (final e in expenses
                        .where((e) => e.status == ExpenseStatus.approved)) {
                      byEmployee[e.employeeName] =
                          (byEmployee[e.employeeName] ?? 0) + e.amount;
                    }
                    final ranking = byEmployee.entries
                        .map((e) => RankingEntry(label: e.key, value: e.value))
                        .toList()
                      ..sort((a, b) => b.value.compareTo(a.value));
                    FadeSlideIn(
                      child: GridView.count(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisCount:
                            MediaQuery.of(context).size.width > 700 ? 3 : 2,
                        mainAxisSpacing: 16,
                        crossAxisSpacing: 16,
                        childAspectRatio: 1.3,
                        children: [
                          StatCard(
                              label: 'Total employés',
                              value: employees.length,
                              icon: Icons.people_alt_rounded,
                              color: AppColors.primary),
                          StatCard(
                              label: 'Postes uniques',
                              value: employees
                                  .map((e) => e.position)
                                  .toSet()
                                  .length,
                              icon: Icons.work_outline_rounded,
                              color: AppColors.info),
                        ],
                      ),
                    );
                    const SizedBox(height: 24);
                    return FadeSlideIn(
                      child: RankingBarChart(
                        title: 'Dépenses validées par employé',
                        entries: ranking,
                        color: AppColors.primary,
                      ),
                    );
                  },
                ),
                const SizedBox(height: 24),
                const Text('Tous les employés',
                    style:
                        TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 12),
                for (var i = 0; i < employees.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: FadeSlideIn(
                      delay: Duration(milliseconds: 50 * i),
                      child: AppCard(
                        onTap: () => showEmployeeFormModal(context,
                            employeeId: employees[i].id),
                        child: Row(
                          children: [
                            Avatar(fullName: employees[i].fullName, radius: 22),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(employees[i].fullName,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 15.5)),
                                  const SizedBox(height: 4),
                                  Text(
                                      '${employees[i].position} · ${employees[i].email}',
                                      style: TextStyle(
                                          color: Theme.of(context)
                                              .colorScheme
                                              .outline,
                                          fontSize: 12.5)),
                                ],
                              ),
                            ),
                            IconButton(
                              tooltip: 'Supprimer',
                              icon: Icon(Icons.delete_outline_rounded,
                                  color: Theme.of(context).colorScheme.error),
                              onPressed: () async {
                                final confirmed = await ConfirmationDialog.show(
                                  context,
                                  title: 'Retirer cet employé',
                                  message:
                                      '${employees[i].fullName} perdra l\'accès à l\'espace de votre entreprise. Cette action est irréversible.',
                                  confirmLabel: 'Supprimer',
                                  isDestructive: true,
                                );
                                if (confirmed) {
                                  final success = await ref
                                      .read(employeeControllerProvider.notifier)
                                      .deleteEmployee(employees[i]);
                                  if (!context.mounted) return;
                                  if (success) {
                                    AppToast.success(
                                        context,
                                        'Employé supprimé',
                                        '${employees[i].fullName} a été retiré de l\'entreprise.');
                                  } else {
                                    AppToast.error(
                                        context,
                                        'Suppression impossible',
                                        ref
                                            .read(employeeControllerProvider)
                                            .errorMessage);
                                  }
                                }
                              },
                            ),
                            const Icon(Icons.chevron_right_rounded),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
