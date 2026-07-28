import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/expense_card.dart';
import '../../../core/widgets/fade_slide_in.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/skeleton.dart';
import '../../../models/expense_model.dart';
import '../../../models/expense_status.dart';
import '../../auth/providers/auth_provider.dart';
import '../../expenses/providers/expense_provider.dart';
import '../../expenses/screens/expense_detail_screen.dart';
import '../../expenses/screens/new_expense_screen.dart';
import '../providers/dashboard_provider.dart';
import '../widgets/dashboard_shell.dart';
import '../widgets/stat_card.dart';
import '../widgets/working_capital_chart.dart';

class EmployeeDashboardScreen extends ConsumerWidget {
  const EmployeeDashboardScreen({super.key});

  static const _navItems = [
    NavItem(
        icon: Icons.dashboard_outlined,
        selectedIcon: Icons.dashboard_rounded,
        label: 'Tableau de bord',
        route: '/employee/dashboard'),
    NavItem(
        icon: Icons.receipt_long_outlined,
        selectedIcon: Icons.receipt_long_rounded,
        label: 'Mes dépenses',
        route: '/employee/expenses'),
    NavItem(
        icon: Icons.notifications_none_rounded,
        selectedIcon: Icons.notifications_rounded,
        label: 'Notifications',
        route: '/notifications'),
  ];

  List<double> _dailyAmounts(
      List<ExpenseModel> expenses, ExpenseStatus status) {
    final now = DateTime.now();
    final buckets = List<double>.filled(7, 0);
    for (final e in expenses.where((e) => e.status == status)) {
      final diffDays = now.difference(e.date).inDays;
      if (diffDays >= 0 && diffDays < 7) buckets[6 - diffDays] += e.amount;
    }
    return buckets;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userId = ref.watch(authControllerProvider).user?.id ?? '';
    final statsAsync = ref.watch(employeeDashboardStatsProvider);
    final expensesAsync = ref.watch(myExpensesProvider(userId));

    return DashboardShell(
      title: 'Tableau de bord',
      subtitle: 'Suivez vos dépenses en temps réel',
      navItems: _navItems,
      currentRoute: '/employee/dashboard',
      floatingAction: FloatingActionButton(
          onPressed: () => showNewExpenseModal(context),
          child: const Icon(Icons.add_rounded)),
      body: statsAsync.when(
        loading: () => const DashboardSkeleton(statCount: 3),
        error: (e, st) => Center(child: Text('Erreur : $e')),
        data: (stats) {
          return LayoutBuilder(builder: (context, constraints) {
            final isWide = constraints.maxWidth > 1100;
            final main = _MainColumn(
                stats: stats,
                expensesAsync: expensesAsync,
                dailyAmounts: _dailyAmounts);
            final side = _SideColumn(expensesAsync: expensesAsync);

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

class _MainColumn extends StatelessWidget {
  final dynamic stats;
  // ⚠️ Correctif : typé explicitement (au lieu d'`AsyncValue` brut) pour que
  // `expenses` soit bien un `List<ExpenseModel>` et non `dynamic` — c'était
  // la cause du TypeError sur `.fold()`.
  final AsyncValue<List<ExpenseModel>> expensesAsync;
  final List<double> Function(List<ExpenseModel>, ExpenseStatus) dailyAmounts;

  const _MainColumn(
      {required this.stats,
      required this.expensesAsync,
      required this.dailyAmounts});

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width > 700;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FadeSlideIn(
          child: Container(
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
                gradient: AppColors.gradient(
                    const [AppColors.success, Color(0xFF059669)]),
                borderRadius: BorderRadius.circular(20)),
            child: Row(children: [
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Total déclaré',
                          style: TextStyle(
                              color: Color.fromARGB(255, 255, 254, 254),
                              fontSize: 18,
                              fontWeight: FontWeight.w500)),
                      const SizedBox(height: 8),
                      Text(Formatters.currency(stats.totalAmount),
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 30,
                              fontWeight: FontWeight.bold)),
                    ]),
              ),
              const Icon(Icons.account_balance_wallet_rounded,
                  color: Colors.white24, size: 56),
            ]),
          ),
        ),
        const SizedBox(height: 20),
        expensesAsync.when(
          loading: () => const SizedBox.shrink(),
          error: (e, st) => const SizedBox.shrink(),
          data: (expenses) => GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: isWide ? 3 : 2,
            mainAxisSpacing: 16,
            crossAxisSpacing: 16,
            childAspectRatio: 1.5,
            children: [
              StatCard(
                label: 'En attente',
                value: stats.pending,
                icon: Icons.schedule_rounded,
                color: AppColors.warning,
                footer: Formatters.currency(expenses
                    .where((e) => e.status == ExpenseStatus.pending)
                    .fold<double>(0, (s, e) => s + e.amount)),
              ),
              StatCard(
                label: 'Validées',
                value: stats.approved,
                icon: Icons.check_circle_rounded,
                color: AppColors.success,
                footer: Formatters.currency(expenses
                    .where((e) => e.status == ExpenseStatus.approved)
                    .fold<double>(0, (s, e) => s + e.amount)),
              ),
              StatCard(
                label: 'Rejetées',
                value: stats.rejected,
                icon: Icons.cancel_rounded,
                color: AppColors.danger,
                footer: Formatters.currency(expenses
                    .where((e) => e.status == ExpenseStatus.rejected)
                    .fold<double>(0, (s, e) => s + e.amount)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        expensesAsync.when(
          loading: () => const Skeleton(
              height: 260, borderRadius: BorderRadius.all(Radius.circular(16))),
          error: (e, st) => Text('Erreur : $e'),
          data: (expenses) => FadeSlideIn(
            delay: const Duration(milliseconds: 180),
            child: WorkingCapitalChart(
              title: 'Ma tendance (7 derniers jours)',
              xLabels: const ['-6j', '-5j', '-4j', '-3j', '-2j', '-1j', 'Auj.'],
              series: [
                ChartSeries(
                    label: 'Validées',
                    color: AppColors.success,
                    values: dailyAmounts(expenses, ExpenseStatus.approved)),
                ChartSeries(
                    label: 'En attente',
                    color: AppColors.warning,
                    values: dailyAmounts(expenses, ExpenseStatus.pending)),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _SideColumn extends StatelessWidget {
  final AsyncValue<List<ExpenseModel>> expensesAsync;
  const _SideColumn({required this.expensesAsync});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FadeSlideIn(
          child: PrimaryButton(
              label: 'Déclarer une nouvelle dépense',
              icon: Icons.add_rounded,
              width: double.infinity,
              onPressed: () => showNewExpenseModal(context)),
        ),
        const SizedBox(height: 20),
        const Text('Dépenses récentes',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        const SizedBox(height: 8),
        expensesAsync.when(
          loading: () => Column(
              children: List.generate(
                  3,
                  (_) => const Padding(
                      padding: EdgeInsets.only(bottom: 12),
                      child: ListCardSkeleton()))),
          error: (e, st) => Text('Erreur : $e'),
          data: (expenses) {
            if (expenses.isEmpty)
              return const EmptyState(
                  icon: Icons.receipt_long_outlined, title: 'Aucune dépense');
            final recent = expenses.take(4).toList();
            return Column(
              children: [
                for (var i = 0; i < recent.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: FadeSlideIn(
                        delay: Duration(milliseconds: 60 * i),
                        child: ExpenseCard(
                            expense: recent[i],
                            onTap: () => showExpenseDetailDrawer(
                                context, recent[i].id))),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}
