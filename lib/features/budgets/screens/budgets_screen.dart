import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/budget_progress.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/fade_slide_in.dart';
import '../../../core/widgets/loading_widget.dart';
import '../../dashboard/widgets/stat_card.dart';
import '../../auth/providers/auth_provider.dart';
import '../../dashboard/widgets/dashboard_shell.dart';
import '../providers/budget_provider.dart';
import '../widgets/category_comparison_chart.dart';
import 'budget_detail_screen.dart';
import 'budget_form_screen.dart';

class BudgetsScreen extends ConsumerWidget {
  const BudgetsScreen({super.key});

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
    final budgetsAsync = ref.watch(companyBudgetsProvider(companyId));

    return DashboardShell(
      title: 'Budgets',
      subtitle: 'Suivi des enveloppes par catégorie',
      navItems: _navItems,
      currentRoute: '/ceo/budgets',
      floatingAction: FloatingActionButton.extended(
        onPressed: () => showNewBudgetModal(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Nouveau budget'),
      ),
      body: budgetsAsync.when(
        loading: () => const LoadingWidget(),
        error: (e, st) => Center(child: Text('Erreur : $e')),
        data: (budgets) {
          if (budgets.isEmpty) {
            return const EmptyState(
                icon: Icons.pie_chart_outline_rounded,
                title: 'Aucun budget créé',
                subtitle:
                    'Créez un budget par catégorie pour commencer le suivi.');
          }
          final totalAllocated =
              budgets.fold<double>(0, (sum, b) => sum + b.allocatedAmount);
          final totalSpent =
              budgets.fold<double>(0, (sum, b) => sum + b.spentAmount);
          final alertsCount =
              budgets.where((b) => b.isNearLimit || b.isOverBudget).length;
          final isWide = MediaQuery.of(context).size.width > 900;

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
                              MediaQuery.of(context).size.width > 900 ? 3 : 1,
                          mainAxisSpacing: 16,
                          crossAxisSpacing: 16,
                          childAspectRatio: 1.9,
                          children: [
                            StatCard(
                                label: 'Total alloué',
                                value: 0,
                                valueText: Formatters.currency(totalAllocated),
                                icon: Icons.account_balance_wallet_rounded,
                                color: AppColors.primary),
                            StatCard(
                                label: 'Total consommé',
                                value: 0,
                                valueText: Formatters.currency(totalSpent),
                                icon: Icons.trending_down_rounded,
                                color: AppColors.info),
                            StatCard(
                                label: 'Budget(s) en alerte',
                                value: alertsCount,
                                icon: Icons.warning_amber_rounded,
                                color: alertsCount > 0
                                    ? AppColors.warning
                                    : AppColors.success),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                FadeSlideIn(
                    delay: const Duration(milliseconds: 80),
                    child: CategoryComparisonChart(budgets: budgets)),
                const SizedBox(height: 24),
                const Text('Détail par catégorie',
                    style:
                        TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 14),
                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: isWide ? 3 : 1,
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 16,
                  childAspectRatio: 1.6,
                  children: [
                    for (var i = 0; i < budgets.length; i++)
                      FadeSlideIn(
                        delay: Duration(milliseconds: 60 * i),
                        child: BudgetProgress(
                            budget: budgets[i],
                            onTap: () =>
                                showBudgetDetailDrawer(context, budgets[i].id)),
                      ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
