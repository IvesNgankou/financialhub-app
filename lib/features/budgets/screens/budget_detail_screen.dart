import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_drawer.dart';
import '../../../core/widgets/confirmation_dialog.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/expense_card.dart';
import '../../../core/widgets/loading_widget.dart';
import '../../../core/widgets/secondary_button.dart';
import '../../../core/widgets/sparkline.dart';
import '../../auth/providers/auth_provider.dart';
import '../../expenses/providers/expense_provider.dart';
import '../../expenses/screens/expense_detail_screen.dart';
import '../providers/budget_provider.dart';

Future<void> showBudgetDetailDrawer(BuildContext context, String budgetId) {
  return showAppDrawer(context,
      width: 520, builder: (context) => BudgetDetailPanel(budgetId: budgetId));
}

class BudgetDetailPanel extends ConsumerWidget {
  final String budgetId;
  const BudgetDetailPanel({super.key, required this.budgetId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final budgetAsync = ref.watch(budgetByIdProvider(budgetId));
    final companyId = ref.watch(authControllerProvider).user?.companyId ?? '';

    return Column(
      children: [
        const AppDrawerHeader(
            icon: Icons.pie_chart_rounded, title: 'Détail du budget'),
        Expanded(
          child: budgetAsync.when(
            loading: () => const LoadingWidget(),
            error: (e, st) => Center(child: Text('Erreur : $e')),
            data: (budget) {
              if (budget == null)
                return const Center(child: Text('Budget introuvable.'));
              final expensesAsync =
                  ref.watch(companyExpensesProvider(companyId));

              return SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(budget.category,
                        style: const TextStyle(
                            fontSize: 24, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        _Metric(
                            label: 'Alloué',
                            value: Formatters.currency(budget.allocatedAmount)),
                        _Metric(
                            label: 'Consommé',
                            value: Formatters.currency(budget.spentAmount)),
                        _Metric(
                            label: 'Restant',
                            value: Formatters.currency(budget.remainingAmount)),
                      ],
                    ),
                    const SizedBox(height: 16),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(
                            begin: 0,
                            end: budget.consumedPercentage
                                .clamp(0, 1)
                                .toDouble()),
                        duration: const Duration(milliseconds: 800),
                        builder: (context, value, child) =>
                            LinearProgressIndicator(
                          value: value,
                          minHeight: 12,
                          backgroundColor: Theme.of(context)
                              .colorScheme
                              .surfaceContainerHighest,
                          color: budget.isOverBudget
                              ? Theme.of(context).colorScheme.error
                              : (budget.isNearLimit
                                  ? AppColors.warning
                                  : AppColors.success),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(Formatters.percentage(budget.consumedPercentage),
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 20),
                    Text('Tendance de consommation',
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            color: Theme.of(context).colorScheme.onSurface)),
                    const SizedBox(height: 8),
                    Sparkline(
                      values: [
                        budget.spentAmount * 0.2,
                        budget.spentAmount * 0.4,
                        budget.spentAmount * 0.55,
                        budget.spentAmount * 0.7,
                        budget.spentAmount * 0.85,
                        budget.spentAmount,
                      ],
                      color: budget.isOverBudget
                          ? Theme.of(context).colorScheme.error
                          : (budget.isNearLimit
                              ? AppColors.warning
                              : AppColors.success),
                      height: 60,
                    ),
                    if (budget.isOverBudget)
                      Padding(
                        padding: const EdgeInsets.only(top: 14),
                        child: _AlertBanner(
                            color: Theme.of(context).colorScheme.error,
                            icon: Icons.error_rounded,
                            text:
                                'Ce budget est dépassé ! Une révision est recommandée.'),
                      )
                    else if (budget.isNearLimit)
                      const Padding(
                        padding: EdgeInsets.only(top: 14),
                        child: _AlertBanner(
                            color: AppColors.warning,
                            icon: Icons.warning_amber_rounded,
                            text: 'Ce budget approche de sa limite (80%+).'),
                      ),
                    const SizedBox(height: 16),
                    SecondaryButton(
                      label: 'Supprimer ce budget',
                      icon: Icons.delete_outline_rounded,
                      width: double.infinity,
                      onPressed: () async {
                        final confirmed = await ConfirmationDialog.show(
                          context,
                          title: 'Supprimer le budget',
                          message: 'Cette action est irréversible.',
                          confirmLabel: 'Supprimer',
                          isDestructive: true,
                        );
                        if (confirmed) {
                          await ref
                              .read(budgetControllerProvider.notifier)
                              .deleteBudget(budget);
                          if (context.mounted) Navigator.of(context).pop();
                        }
                      },
                    ),
                    const SizedBox(height: 28),
                    Text('Dépenses de cette catégorie',
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    expensesAsync.when(
                      loading: () => const LoadingWidget(),
                      error: (e, st) => Text('Erreur : $e'),
                      data: (expenses) {
                        final filtered = expenses
                            .where((e) => e.category == budget.category)
                            .toList();
                        if (filtered.isEmpty) {
                          return const EmptyState(
                              icon: Icons.receipt_long_outlined,
                              title: 'Aucune dépense pour cette catégorie');
                        }
                        return Column(
                          children: [
                            for (final expense in filtered)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: ExpenseCard(
                                    expense: expense,
                                    onTap: () => showExpenseDetailDrawer(
                                        context, expense.id)),
                              ),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _Metric extends StatelessWidget {
  final String label;
  final String value;
  const _Metric({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: TextStyle(
                  color: Theme.of(context).colorScheme.outline, fontSize: 12)),
          const SizedBox(height: 4),
          Text(value,
              style:
                  const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        ],
      ),
    );
  }
}

class _AlertBanner extends StatelessWidget {
  final Color color;
  final IconData icon;
  final String text;
  const _AlertBanner(
      {required this.color, required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12)),
      child: Row(children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(width: 10),
        Expanded(
            child: Text(text,
                style: TextStyle(
                    color: color, fontWeight: FontWeight.w600, fontSize: 13))),
      ]),
    );
  }
}
