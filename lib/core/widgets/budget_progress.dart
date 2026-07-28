import 'package:flutter/material.dart';
import '../../models/budget_model.dart';
import '../utils/formatters.dart';

class BudgetProgress extends StatelessWidget {
  final BudgetModel budget;
  final VoidCallback? onTap;

  const BudgetProgress({super.key, required this.budget, this.onTap});

  Color _barColor(BuildContext context) {
    if (budget.isOverBudget) return Theme.of(context).colorScheme.error;
    if (budget.isNearLimit) return const Color(0xFFF59E0B);
    return const Color(0xFF10B981);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = _barColor(context);
    return Material(
      color: scheme.surface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: scheme.outlineVariant.withOpacity(0.5)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(budget.category,
                      style: const TextStyle(
                          fontWeight: FontWeight.w700, fontSize: 15)),
                  if (budget.isOverBudget)
                    Icon(Icons.error_rounded, color: color, size: 18)
                  else if (budget.isNearLimit)
                    Icon(Icons.warning_amber_rounded, color: color, size: 18),
                ],
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: budget.consumedPercentage.clamp(0, 1).toDouble(),
                  minHeight: 8,
                  backgroundColor: scheme.surfaceContainerHighest,
                  color: color,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${Formatters.currency(budget.spentAmount)} / ${Formatters.currency(budget.allocatedAmount)}',
                    style: TextStyle(color: scheme.outline, fontSize: 12.5),
                  ),
                  Text(
                    Formatters.percentage(budget.consumedPercentage),
                    style: TextStyle(
                        color: color,
                        fontWeight: FontWeight.bold,
                        fontSize: 12.5),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
