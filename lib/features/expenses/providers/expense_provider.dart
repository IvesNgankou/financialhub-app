import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../models/expense_model.dart';
import '../controllers/expense_controller.dart';
import '../repositories/expense_repository.dart';

final expenseRepositoryProvider =
    Provider<ExpenseRepository>((ref) => ExpenseRepository());

final companyExpensesProvider =
    FutureProvider.family<List<ExpenseModel>, String>((ref, companyId) {
  return ref.watch(expenseRepositoryProvider).getByCompany(companyId);
});

final myExpensesProvider =
    FutureProvider.family<List<ExpenseModel>, String>((ref, employeeId) {
  return ref.watch(expenseRepositoryProvider).getByEmployee(employeeId);
});

final pendingExpensesProvider =
    FutureProvider.family<List<ExpenseModel>, String>((ref, companyId) {
  return ref.watch(expenseRepositoryProvider).getPendingByCompany(companyId);
});

final allExpensesProvider = FutureProvider<List<ExpenseModel>>((ref) {
  return ref.watch(expenseRepositoryProvider).getAll();
});

final expenseByIdProvider =
    FutureProvider.family<ExpenseModel?, String>((ref, id) {
  return ref.watch(expenseRepositoryProvider).getById(id);
});

final expenseControllerProvider =
    StateNotifierProvider<ExpenseController, ExpenseActionState>((ref) {
  return ExpenseController(ref);
});
