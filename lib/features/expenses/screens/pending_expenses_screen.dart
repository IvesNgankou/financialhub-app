import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/expense_card.dart';
import '../../../core/widgets/fade_slide_in.dart';
import '../../dashboard/widgets/stat_card.dart';
import '../../auth/providers/auth_provider.dart';
import '../../dashboard/widgets/dashboard_shell.dart';
import '../../dashboard/widgets/status_donut_chart.dart';
import '../providers/expense_provider.dart';
import 'expense_detail_screen.dart';
import '../../../core/widgets/skeleton.dart';

class PendingExpensesScreen extends ConsumerWidget {
  const PendingExpensesScreen({super.key});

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
    final pendingAsync = ref.watch(pendingExpensesProvider(companyId));

    return DashboardShell(
      title: 'Dépenses à valider',
      subtitle: 'Approuvez ou rejetez les demandes de vos employés',
      navItems: _navItems,
      currentRoute: '/ceo/expenses/pending',
      body: pendingAsync.when(
        loading: () => const ListPageSkeleton(statCount: 2, itemCount: 4),
        error: (e, st) => Center(child: Text('Erreur : $e')),
        data: (expenses) {
          if (expenses.isEmpty) {
            return const EmptyState(
                icon: Icons.task_alt_rounded,
                title: 'Aucune demande en attente',
                subtitle: 'Toutes les dépenses ont été traitées.');
          }

          final totalAmount =
              expenses.fold<double>(0, (sum, e) => sum + e.amount);
          final byCategory = <String, double>{};
          for (final e in expenses) {
            byCategory[e.category] = (byCategory[e.category] ?? 0) + e.amount;
          }
          final donutColors = [
            AppColors.primary,
            AppColors.info,
            AppColors.success,
            AppColors.warning,
            AppColors.danger
          ];
          final segments = [
            for (var i = 0; i < byCategory.length; i++)
              DonutSegment(
                  label: byCategory.keys.elementAt(i),
                  value: byCategory.values.elementAt(i),
                  color: donutColors[i % donutColors.length]),
          ];

          return SingleChildScrollView(
            padding: const EdgeInsets.all(28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FadeSlideIn(
                  child: Wrap(
                    spacing: 14,
                    runSpacing: 14,
                    children: [
                      FadeSlideIn(
                        child: GridView.count(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          crossAxisCount:
                              MediaQuery.of(context).size.width > 700 ? 2 : 1,
                          mainAxisSpacing: 16,
                          crossAxisSpacing: 16,
                          childAspectRatio: 2,
                          children: [
                            StatCard(
                                label: 'Demande(s) en attente',
                                value: expenses.length,
                                icon: Icons.pending_actions_rounded,
                                color: const Color.fromARGB(255, 237, 175, 68)),
                            StatCard(
                                label: 'Montant total',
                                value: 0,
                                valueText: Formatters.currency(totalAmount),
                                icon: Icons.payments_rounded,
                                color: AppColors.primary),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                if (segments.isNotEmpty)
                  FadeSlideIn(
                      delay: const Duration(milliseconds: 80),
                      child: StatusDonutChart(
                          title: 'Répartition par catégorie',
                          segments: segments)),
                const SizedBox(height: 24),
                const Text('Demandes',
                    style:
                        TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 12),
                for (var i = 0; i < expenses.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: FadeSlideIn(
                      delay: Duration(milliseconds: 40 * i),
                      child: ExpenseCard(
                          expense: expenses[i],
                          onTap: () =>
                              showExpenseDetailDrawer(context, expenses[i].id)),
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
