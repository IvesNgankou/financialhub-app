import 'package:flutter/material.dart';
import '../../../app/colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../models/budget_model.dart';

class WalletCard extends StatelessWidget {
  final BudgetModel budget;
  final VoidCallback? onTap;

  const WalletCard({super.key, required this.budget, this.onTap});

  @override
  Widget build(BuildContext context) {
    final isAlert = budget.isOverBudget || budget.isNearLimit;
    final gradientColors = isAlert
        ? [AppColors.danger.withOpacity(0.9), AppColors.walletGradientDark.last]
        : AppColors.walletGradientDark;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: AppColors.gradient(gradientColors),
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.18), blurRadius: 16, offset: const Offset(0, 8)),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(budget.category,
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
                Icon(Icons.pie_chart_rounded, color: Colors.white.withOpacity(0.5), size: 18),
              ],
            ),
            const SizedBox(height: 22),
            Row(
              children: List.generate(
                14,
                (i) => Container(
                  margin: const EdgeInsets.only(right: 3),
                  width: 3,
                  height: 3,
                  decoration: BoxDecoration(color: Colors.white.withOpacity(0.35), shape: BoxShape.circle),
                ),
              ),
            ),
            const SizedBox(height: 22),
            Text(Formatters.currency(budget.remainingAmount),
                style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 2),
            Text('restant sur ${Formatters.currency(budget.allocatedAmount)}',
                style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 11.5)),
          ],
        ),
      ),
    );
  }
}