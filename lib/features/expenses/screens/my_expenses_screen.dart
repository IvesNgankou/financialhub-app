import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/colors.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/expense_card.dart';
import '../../../core/widgets/fade_slide_in.dart';
import '../../../core/widgets/skeleton.dart';
import '../../../core/widgets/search_field.dart';
import '../../../models/expense_model.dart';
import '../../../models/expense_status.dart';
import '../../auth/providers/auth_provider.dart';
import '../../dashboard/widgets/dashboard_shell.dart';
import '../../dashboard/widgets/stat_card.dart';
import '../../dashboard/widgets/working_capital_chart.dart';
import '../providers/expense_provider.dart';
import 'expense_detail_screen.dart';
import 'new_expense_screen.dart';
import '../../../core/utils/formatters.dart';

class MyExpensesScreen extends ConsumerStatefulWidget {
  const MyExpensesScreen({super.key});

  @override
  ConsumerState<MyExpensesScreen> createState() => _MyExpensesScreenState();
}

class _MyExpensesScreenState extends ConsumerState<MyExpensesScreen> {
  String _query = '';
  String _filter = 'Toutes';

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

  List<double> _weeklyTotals(List<ExpenseModel> expenses,
      {bool Function(ExpenseModel)? filter}) {
    final now = DateTime.now();
    final buckets = List<double>.filled(4, 0);
    for (final e in expenses) {
      if (filter != null && !filter(e)) continue;
      final diffDays = now.difference(e.date).inDays;
      final weekIndex = (diffDays / 7).floor();
      if (weekIndex >= 0 && weekIndex < 4) buckets[3 - weekIndex] += e.amount;
    }
    return buckets;
  }

  Map<String, List<ExpenseModel>> _groupByDate(List<ExpenseModel> expenses) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final weekAgo = today.subtract(const Duration(days: 7));

    final groups = <String, List<ExpenseModel>>{
      "Aujourd'hui": [],
      'Hier': [],
      'Cette semaine': [],
      'Plus ancien': []
    };
    for (final e in expenses) {
      final d = DateTime(e.date.year, e.date.month, e.date.day);
      if (d == today) {
        groups["Aujourd'hui"]!.add(e);
      } else if (d == yesterday) {
        groups['Hier']!.add(e);
      } else if (d.isAfter(weekAgo)) {
        groups['Cette semaine']!.add(e);
      } else {
        groups['Plus ancien']!.add(e);
      }
    }
    groups.removeWhere((key, value) => value.isEmpty);
    return groups;
  }

  @override
  Widget build(BuildContext context) {
    final userId = ref.watch(authControllerProvider).user?.id ?? '';
    final expensesAsync = ref.watch(myExpensesProvider(userId));
    final scheme = Theme.of(context).colorScheme;

    return DashboardShell(
      title: 'Mes dépenses',
      subtitle: 'Historique de vos déclarations',
      navItems: _navItems,
      currentRoute: '/employee/expenses',
      floatingAction: FloatingActionButton(
        onPressed: () => showNewExpenseModal(context),
        child: const Icon(Icons.add_rounded),
      ),
      body: expensesAsync.when(
        loading: () => const ListPageSkeleton(statCount: 3, itemCount: 5),
        error: (e, st) => Center(child: Text('Erreur : $e')),
        data: (expenses) {
          final pending =
              expenses.where((e) => e.status == ExpenseStatus.pending).length;
          final approved =
              expenses.where((e) => e.status == ExpenseStatus.approved).length;
          final rejected =
              expenses.where((e) => e.status == ExpenseStatus.rejected).length;
          final isWide = MediaQuery.of(context).size.width > 700;

          var filtered = expenses.where((e) {
            final matchesQuery = _query.isEmpty ||
                e.title.toLowerCase().contains(_query.toLowerCase());
            final matchesFilter =
                _filter == 'Toutes' || e.status.label == _filter;
            return matchesQuery && matchesFilter;
          }).toList();
          final grouped = _groupByDate(filtered);

          return SingleChildScrollView(
            padding: const EdgeInsets.all(28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Statistiques
                FadeSlideIn(
                  child: GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: isWide ? 3 : 2,
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                    childAspectRatio: 2.2,
                    children: [
                      StatCard(
                        label: 'En attente',
                        value: pending,
                        icon: Icons.schedule_rounded,
                        color: AppColors.warning,
                        footer: Formatters.currency(expenses
                            .where((e) => e.status == ExpenseStatus.pending)
                            .fold<double>(0, (s, e) => s + e.amount)),
                      ),
                      StatCard(
                        label: 'Validées',
                        value: approved,
                        icon: Icons.check_circle_rounded,
                        color: AppColors.success,
                        footer: Formatters.currency(expenses
                            .where((e) => e.status == ExpenseStatus.approved)
                            .fold<double>(0, (s, e) => s + e.amount)),
                      ),
                      StatCard(
                        label: 'Rejetées',
                        value: rejected,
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

                // Graphique
                if (expenses.isNotEmpty)
                  FadeSlideIn(
                    delay: const Duration(milliseconds: 100),
                    child: WorkingCapitalChart(
                      title: 'Tendance sur 4 semaines',
                      xLabels: const ['S-3', 'S-2', 'S-1', 'Cette semaine'],
                      series: [
                        ChartSeries(
                            label: 'Validées',
                            color: AppColors.success,
                            values: _weeklyTotals(expenses,
                                filter: (e) =>
                                    e.status == ExpenseStatus.approved)),
                        ChartSeries(
                            label: 'En attente',
                            color: AppColors.warning,
                            values: _weeklyTotals(expenses,
                                filter: (e) =>
                                    e.status == ExpenseStatus.pending)),
                      ],
                    ),
                  ),
                const SizedBox(height: 24),

                // Barre de recherche et filtres - Section moderne
                FadeSlideIn(
                  delay: const Duration(milliseconds: 150),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: scheme.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: scheme.outline.withOpacity(0.08),
                        width: 1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.02),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: SearchField(
                            hintText: 'Rechercher une dépense...',
                            onChanged: (v) => setState(() => _query = v),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          decoration: BoxDecoration(
                            color:
                                scheme.surfaceContainerHighest.withOpacity(0.3),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: DropdownButton<String>(
                            value: _filter,
                            underline: const SizedBox(),
                            icon: Icon(
                              Icons.filter_list_rounded,
                              size: 20,
                              color: scheme.outline,
                            ),
                            style: TextStyle(
                              color: scheme.onSurface,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                            items: const [
                              'Toutes',
                              'En attente',
                              'Validée',
                              'Rejetée'
                            ]
                                .map(
                                  (f) => DropdownMenuItem(
                                    value: f,
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8),
                                      child: Text(f),
                                    ),
                                  ),
                                )
                                .toList(),
                            onChanged: (v) =>
                                setState(() => _filter = v ?? 'Toutes'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // En-tête du tableau avec compteur
                FadeSlideIn(
                  delay: const Duration(milliseconds: 180),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.receipt_long_rounded,
                            size: 20,
                            color: scheme.primary,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Toutes les dépenses',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: scheme.onSurface,
                              letterSpacing: -0.3,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: scheme.primary.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '${filtered.length}',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: scheme.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Liste des dépenses avec design moderne
                if (filtered.isEmpty)
                  Container(
                    height: 300,
                    decoration: BoxDecoration(
                      color: scheme.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: scheme.outline.withOpacity(0.08),
                        width: 1,
                      ),
                    ),
                    child: const Center(
                      child: EmptyState(
                        icon: Icons.receipt_long_outlined,
                        title: 'Aucune dépense trouvée',
                        subtitle:
                            'Créez votre première dépense avec le bouton "+"',
                      ),
                    ),
                  )
                else
                  Container(
                    height: 420,
                    decoration: BoxDecoration(
                      color: scheme.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: scheme.outline.withOpacity(0.08),
                        width: 1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.02),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(
                          parent: AlwaysScrollableScrollPhysics(),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            for (final entry in grouped.entries) ...[
                              // En-tête de section
                              Padding(
                                padding: const EdgeInsets.only(
                                  bottom: 12,
                                  top: 8,
                                  left: 4,
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 3,
                                      height: 16,
                                      decoration: BoxDecoration(
                                        color: scheme.primary,
                                        borderRadius: BorderRadius.circular(2),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Text(
                                      entry.key,
                                      style: TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 14,
                                        color: scheme.onSurfaceVariant,
                                        letterSpacing: 0.2,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: scheme.surfaceContainerHighest,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Text(
                                        '${entry.value.length}',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w500,
                                          color: scheme.outline,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              // Cartes de dépenses
                              ...entry.value.asMap().entries.map((entryMap) {
                                final index = entryMap.key;
                                final expense = entryMap.value;
                                return FadeSlideIn(
                                  delay: Duration(milliseconds: 30 * index),
                                  child: Padding(
                                    padding: const EdgeInsets.only(bottom: 8),
                                    child: ExpenseCard(
                                      expense: expense,
                                      onTap: () => showExpenseDetailDrawer(
                                        context,
                                        expense.id,
                                      ),
                                    ),
                                  ),
                                );
                              }),
                              const SizedBox(height: 4),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                const SizedBox(height: 20),
              ],
            ),
          );
        },
      ),
    );
  }
}
