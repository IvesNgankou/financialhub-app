import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/providers/auth_provider.dart';
import '../../budgets/providers/budget_provider.dart';
import '../../employees/providers/employee_provider.dart';
import '../../expenses/providers/expense_provider.dart';
import '../../../models/user_role.dart';

enum SearchResultType { employee, budget, expense }

class SearchResult {
  final String title;
  final String subtitle;
  final String category;
  final SearchResultType type;
  final String id;

  const SearchResult(
      {required this.title,
      required this.subtitle,
      required this.category,
      required this.type,
      required this.id});
}

final searchQueryProvider = StateProvider<String>((ref) => '');

final globalSearchResultsProvider =
    FutureProvider<List<SearchResult>>((ref) async {
  final query = ref.watch(searchQueryProvider).trim().toLowerCase();
  if (query.length < 2) return [];

  final user = ref.watch(authControllerProvider).user;
  if (user == null) return [];

  final results = <SearchResult>[];

  // Le Super Admin n'a plus rien à rechercher côté entreprises : il n'a pas
  // accès à leurs données internes, et ne peut plus les modifier.

  if (user.role == UserRole.admin) {
    final companyId = user.companyId ?? '';
    final employees =
        await ref.watch(companyEmployeesProvider(companyId).future);
    results.addAll(
        employees.where((e) => e.fullName.toLowerCase().contains(query)).map(
              (e) => SearchResult(
                  title: e.fullName,
                  subtitle: e.position,
                  category: 'Employés',
                  type: SearchResultType.employee,
                  id: e.id),
            ));

    final budgets = await ref.watch(companyBudgetsProvider(companyId).future);
    results.addAll(
        budgets.where((b) => b.category.toLowerCase().contains(query)).map(
              (b) => SearchResult(
                  title: b.category,
                  subtitle: 'Budget',
                  category: 'Budgets',
                  type: SearchResultType.budget,
                  id: b.id),
            ));

    final expenses = await ref.watch(companyExpensesProvider(companyId).future);
    results.addAll(
        expenses.where((e) => e.title.toLowerCase().contains(query)).map(
              (e) => SearchResult(
                  title: e.title,
                  subtitle: e.employeeName,
                  category: 'Dépenses',
                  type: SearchResultType.expense,
                  id: e.id),
            ));
  }

  if (user.role == UserRole.employee) {
    final expenses = await ref.watch(myExpensesProvider(user.id).future);
    results.addAll(
        expenses.where((e) => e.title.toLowerCase().contains(query)).map(
              (e) => SearchResult(
                  title: e.title,
                  subtitle: e.category,
                  category: 'Dépenses',
                  type: SearchResultType.expense,
                  id: e.id),
            ));
  }

  return results.take(8).toList();
});
