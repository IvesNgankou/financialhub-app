import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/colors.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/expense_card.dart';
import '../../../core/widgets/fade_slide_in.dart';
import '../../../core/widgets/loading_widget.dart';
import '../../budgets/providers/budget_provider.dart';
import '../../budgets/screens/budget_detail_screen.dart';
import '../../expenses/providers/expense_provider.dart';
import '../../expenses/screens/expense_detail_screen.dart';
import '../providers/dashboard_provider.dart';
import '../widgets/dashboard_shell.dart';
import '../widgets/stat_card.dart';
import '../widgets/wallet_card.dart';
import '../widgets/working_capital_chart.dart';
import '../../auth/providers/auth_provider.dart';
import '../../../core/widgets/skeleton.dart';
import 'package:go_router/go_router.dart';

class CeoDashboardScreen extends ConsumerWidget {
  const CeoDashboardScreen({super.key});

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
    final statsAsync = ref.watch(ceoDashboardStatsProvider);

    return DashboardShell(
      title: 'Tableau de bord',
      subtitle: 'Vue d\'ensemble de votre entreprise',
      navItems: _navItems,
      currentRoute: '/ceo/dashboard',
      body: statsAsync.when(
        loading: () => const DashboardSkeleton(statCount: 4),
        error: (e, st) => Center(child: Text('Erreur : $e')),
        data: (stats) {
          return LayoutBuilder(builder: (context, constraints) {
            final isWide = constraints.maxWidth > 1100;
            final main = _MainColumn(companyId: companyId, stats: stats);
            final side = _SideColumn(companyId: companyId);

            if (isWide) {
              return SingleChildScrollView(
                padding: const EdgeInsets.all(28),
                child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 7, child: main),
                      const SizedBox(width: 24),
                      Expanded(flex: 3, child: side),
                    ]),
              );
            }
            return SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child:
                    Column(children: [main, const SizedBox(height: 24), side]));
          });
        },
      ),
    );
  }
}

class _MainColumn extends ConsumerWidget {
  final String companyId;
  final dynamic stats;
  const _MainColumn({required this.companyId, required this.stats});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isWide = MediaQuery.of(context).size.width > 700;
    final expensesAsync = ref.watch(companyExpensesProvider(companyId));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FadeSlideIn(child: _HeroBanner(pending: stats.pending)),
        const SizedBox(height: 20),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: isWide ? 4 : 2,
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
          childAspectRatio: 1.25,
          children: [
            FadeSlideIn(
                child: StatCard(
                    label: 'Dépenses totales',
                    value: stats.totalExpenses,
                    icon: Icons.receipt_long_rounded,
                    color: AppColors.primary)),
            FadeSlideIn(
                delay: const Duration(milliseconds: 60),
                child: StatCard(
                    label: 'En attente',
                    value: stats.pending,
                    icon: Icons.schedule_rounded,
                    color: AppColors.warning)),
            FadeSlideIn(
                delay: const Duration(milliseconds: 120),
                child: StatCard(
                    label: 'Employés',
                    value: stats.employeesCount,
                    icon: Icons.people_alt_rounded,
                    color: AppColors.info)),
            FadeSlideIn(
                delay: const Duration(milliseconds: 180),
                child: StatCard(
                    label: 'Budgets actifs',
                    value: stats.budgetsCount,
                    icon: Icons.pie_chart_rounded,
                    color: AppColors.success)),
          ],
        ),
        const SizedBox(height: 20),
        FadeSlideIn(
          delay: const Duration(milliseconds: 220),
          child: WorkingCapitalChart(
            title: 'Activité de la semaine',
            xLabels: const ['Lun', 'Mar', 'Mer', 'Jeu', 'Ven', 'Sam', 'Dim'],
            series: const [
              ChartSeries(
                  label: 'Validées',
                  color: AppColors.success,
                  values: [2, 4, 3, 5, 6, 3, 1]),
              ChartSeries(
                  label: 'Rejetées',
                  color: AppColors.danger,
                  values: [0, 1, 0, 2, 1, 0, 0]),
            ],
          ),
        ),
        const SizedBox(height: 20),
        const Text('Dépenses récentes',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        const SizedBox(height: 8),
        expensesAsync.when(
          loading: () => const LoadingWidget(),
          error: (e, st) => Text('Erreur : $e'),
          data: (expenses) {
            final recent = expenses.take(4).toList();
            if (recent.isEmpty)
              return const EmptyState(
                  icon: Icons.receipt_long_outlined,
                  title: 'Aucune dépense pour le moment');
            return Column(
              children: [
                for (var i = 0; i < recent.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: FadeSlideIn(
                      delay: Duration(milliseconds: 40 * i),
                      child: ExpenseCard(
                          expense: recent[i],
                          onTap: () =>
                              showExpenseDetailDrawer(context, recent[i].id)),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _SideColumn extends ConsumerWidget {
  final String companyId;
  const _SideColumn({required this.companyId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final budgetsAsync = ref.watch(companyBudgetsProvider(companyId));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Budgets',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        const SizedBox(height: 8),
        budgetsAsync.when(
          loading: () => const LoadingWidget(),
          error: (e, st) => Text('Erreur : $e'),
          data: (budgets) {
            if (budgets.isEmpty)
              return const EmptyState(
                  icon: Icons.pie_chart_outline_rounded,
                  title: 'Aucun budget créé');
            return Column(
              children: [
                for (var i = 0; i < budgets.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: FadeSlideIn(
                      delay: Duration(milliseconds: 60 * i),
                      child: WalletCard(
                          budget: budgets[i],
                          onTap: () =>
                              showBudgetDetailDrawer(context, budgets[i].id)),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _HeroBanner extends StatelessWidget {
  final int pending;
  const _HeroBanner({required this.pending});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
          gradient: AppColors.gradient(AppColors.heroGradient),
          borderRadius: BorderRadius.circular(20)),
      child: Row(children: [
        Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Gérez vos dépenses\nen un clin d\'œil',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    height: 1.25)),
            const SizedBox(height: 10),
            Text(
                pending > 0
                    ? '$pending demande(s) attendent votre validation.'
                    : 'Aucune demande en attente pour le moment.',
                style: TextStyle(
                    color: Colors.white.withOpacity(0.9), fontSize: 13.5)),
            const SizedBox(height: 18),
            FilledButton(
              style: FilledButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: AppColors.primaryDark),
              onPressed: () => context.push('/ceo/expenses/pending'),
              child: const Text('Voir les demandes'),
            ),
          ]),
        ),
        const Icon(Icons.trending_up_rounded, color: Colors.white24, size: 64),
      ]),
    );
  }
}
