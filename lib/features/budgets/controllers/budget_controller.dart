import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../models/budget_model.dart';
import '../providers/budget_provider.dart';

class BudgetActionState {
  final bool isLoading;
  final String? errorMessage;
  const BudgetActionState({this.isLoading = false, this.errorMessage});
}

class BudgetController extends StateNotifier<BudgetActionState> {
  final Ref ref;
  BudgetController(this.ref) : super(const BudgetActionState());

  Future<bool> createBudget({
    required String companyId,
    required String category,
    required double allocatedAmount,
  }) async {
    state = const BudgetActionState(isLoading: true);
    try {
      await ref.read(budgetRepositoryProvider).create(
            companyId: companyId,
            category: category,
            allocatedAmount: allocatedAmount,
          );
      ref.invalidate(companyBudgetsProvider(companyId));
      state = const BudgetActionState();
      return true;
    } catch (e) {
      state = BudgetActionState(errorMessage: e.toString());
      return false;
    }
  }

  Future<bool> updateBudget(BudgetModel budget) async {
    state = const BudgetActionState(isLoading: true);
    try {
      await ref.read(budgetRepositoryProvider).update(budget);
      ref.invalidate(companyBudgetsProvider(budget.companyId));
      state = const BudgetActionState();
      return true;
    } catch (e) {
      state = BudgetActionState(errorMessage: e.toString());
      return false;
    }
  }

  Future<bool> deleteBudget(BudgetModel budget) async {
    state = const BudgetActionState(isLoading: true);
    try {
      await ref.read(budgetRepositoryProvider).delete(budget.id);
      ref.invalidate(companyBudgetsProvider(budget.companyId));
      state = const BudgetActionState();
      return true;
    } catch (e) {
      state = BudgetActionState(errorMessage: e.toString());
      return false;
    }
  }
}
