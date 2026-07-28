import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../budgets/providers/budget_provider.dart';
import '../../company/providers/company_provider.dart';
import '../../employees/providers/employee_provider.dart';
import '../../expenses/providers/expense_provider.dart';
import '../../../models/expense_status.dart';
import '../../auth/providers/auth_provider.dart';

class CeoDashboardStats {
  final int totalExpenses;
  final int pending;
  final int approved;
  final int rejected;
  final int employeesCount;
  final int budgetsCount;
  final double totalBudget;
  final double totalSpent;

  const CeoDashboardStats({
    required this.totalExpenses,
    required this.pending,
    required this.approved,
    required this.rejected,
    required this.employeesCount,
    required this.budgetsCount,
    required this.totalBudget,
    required this.totalSpent,
  });
}

final ceoDashboardStatsProvider =
    FutureProvider<CeoDashboardStats>((ref) async {
  final user = ref.watch(authControllerProvider).user;
  final companyId = user?.companyId ?? '';

  final expenses = await ref.watch(companyExpensesProvider(companyId).future);
  final budgets = await ref.watch(companyBudgetsProvider(companyId).future);
  final employees = await ref.watch(companyEmployeesProvider(companyId).future);

  return CeoDashboardStats(
    totalExpenses: expenses.length,
    pending: expenses.where((e) => e.status == ExpenseStatus.pending).length,
    approved: expenses.where((e) => e.status == ExpenseStatus.approved).length,
    rejected: expenses.where((e) => e.status == ExpenseStatus.rejected).length,
    employeesCount: employees.length,
    budgetsCount: budgets.length,
    totalBudget: budgets.fold(0.0, (sum, b) => sum + b.allocatedAmount),
    totalSpent: budgets.fold(0.0, (sum, b) => sum + b.spentAmount),
  );
});

class EmployeeDashboardStats {
  final int totalExpenses;
  final int pending;
  final int approved;
  final int rejected;
  final double totalAmount;

  const EmployeeDashboardStats({
    required this.totalExpenses,
    required this.pending,
    required this.approved,
    required this.rejected,
    required this.totalAmount,
  });
}

final employeeDashboardStatsProvider =
    FutureProvider<EmployeeDashboardStats>((ref) async {
  final user = ref.watch(authControllerProvider).user;
  final expenses = await ref.watch(myExpensesProvider(user?.id ?? '').future);

  return EmployeeDashboardStats(
    totalExpenses: expenses.length,
    pending: expenses.where((e) => e.status == ExpenseStatus.pending).length,
    approved: expenses.where((e) => e.status == ExpenseStatus.approved).length,
    rejected: expenses.where((e) => e.status == ExpenseStatus.rejected).length,
    totalAmount: expenses.fold(0.0, (sum, e) => sum + e.amount),
  );
});

class SuperAdminDashboardStats {
  final int companiesCount;
  final int usersCount;
  final int totalExpenses;

  const SuperAdminDashboardStats({
    required this.companiesCount,
    required this.usersCount,
    required this.totalExpenses,
  });
}

final superAdminDashboardStatsProvider =
    FutureProvider<SuperAdminDashboardStats>((ref) async {
  final companies = await ref.watch(allCompaniesProvider.future);
  final expenses = await ref.watch(allExpensesProvider.future);

  return SuperAdminDashboardStats(
    companiesCount: companies.length,
    usersCount: companies.length * 4, // approximation démo
    totalExpenses: expenses.length,
  );
});
