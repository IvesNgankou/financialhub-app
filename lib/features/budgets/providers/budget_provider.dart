import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../models/budget_model.dart';
import '../../../models/expense_status.dart';
import '../../expenses/providers/expense_provider.dart';
import '../controllers/budget_controller.dart';
import '../repositories/budget_repository.dart';

final budgetRepositoryProvider =
    Provider<BudgetRepository>((ref) => BudgetRepository());

final companyBudgetsProvider =
    FutureProvider.family<List<BudgetModel>, String>((ref, companyId) async {
  final budgets =
      await ref.watch(budgetRepositoryProvider).getByCompany(companyId);
  final expenses = await ref.watch(companyExpensesProvider(companyId).future);

  return budgets.map((budget) {
    final spent = expenses
        .where((e) =>
            e.category == budget.category && e.status == ExpenseStatus.approved)
        .fold<double>(0, (sum, e) => sum + e.amount);
    return budget.copyWith(spentAmount: spent);
  }).toList();
});

final budgetByIdProvider =
    FutureProvider.family<BudgetModel?, String>((ref, id) async {
  final budget = await ref.watch(budgetRepositoryProvider).getById(id);
  if (budget == null) return null;
  final expenses =
      await ref.watch(companyExpensesProvider(budget.companyId).future);
  final spent = expenses
      .where((e) =>
          e.category == budget.category && e.status == ExpenseStatus.approved)
      .fold<double>(0, (sum, e) => sum + e.amount);
  return budget.copyWith(spentAmount: spent);
});

final budgetControllerProvider =
    StateNotifierProvider<BudgetController, BudgetActionState>((ref) {
  return BudgetController(ref);
});
