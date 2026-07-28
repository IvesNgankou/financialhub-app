import 'package:flutter/material.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_card.dart';
import '../../../models/budget_model.dart';

class CategoryComparisonChart extends StatelessWidget {
  final List<BudgetModel> budgets;

  const CategoryComparisonChart({super.key, required this.budgets});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final maxAllocated = budgets.isEmpty
        ? 1.0
        : budgets.map((b) => b.allocatedAmount).reduce((a, b) => a > b ? a : b);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Vue d\'ensemble des budgets',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 20),
          for (final budget in budgets)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(budget.category,
                          style: const TextStyle(
                              fontWeight: FontWeight.w600, fontSize: 13)),
                      Text(
                        '${Formatters.currency(budget.spentAmount)} / ${Formatters.currency(budget.allocatedAmount)}',
                        style: TextStyle(color: scheme.outline, fontSize: 11.5),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  LayoutBuilder(builder: (context, constraints) {
                    final barColor = budget.isOverBudget
                        ? scheme.error
                        : (budget.isNearLimit
                            ? const Color(0xFFF59E0B)
                            : const Color(0xFF10B981));
                    final allocatedRatio =
                        (budget.allocatedAmount / maxAllocated)
                            .clamp(0, 1)
                            .toDouble();
                    final spentRatio =
                        budget.consumedPercentage.clamp(0, 1).toDouble();

                    return Stack(
                      children: [
                        Container(
                          height: 10,
                          width: constraints.maxWidth * allocatedRatio,
                          decoration: BoxDecoration(
                            color: scheme.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                        TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0, end: spentRatio),
                          duration: const Duration(milliseconds: 800),
                          curve: Curves.easeOutCubic,
                          builder: (context, value, child) {
                            return Container(
                              height: 10,
                              width:
                                  constraints.maxWidth * allocatedRatio * value,
                              decoration: BoxDecoration(
                                  color: barColor,
                                  borderRadius: BorderRadius.circular(6)),
                            );
                          },
                        ),
                      ],
                    );
                  }),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
