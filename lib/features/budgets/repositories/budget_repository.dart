import 'package:uuid/uuid.dart';
import '../../../models/budget_model.dart';

class BudgetRepository {
  static final List<BudgetModel> _budgets = [
    BudgetModel(
      id: 'budget-marketing',
      companyId: 'company-1',
      category: 'Marketing',
      allocatedAmount: 5000,
      createdAt: DateTime(2026, 1, 1),
    ),
    BudgetModel(
      id: 'budget-communication',
      companyId: 'company-1',
      category: 'Communication',
      allocatedAmount: 3000,
      createdAt: DateTime(2026, 1, 1),
    ),
    BudgetModel(
      id: 'budget-rh',
      companyId: 'company-1',
      category: 'RH',
      allocatedAmount: 2000,
      createdAt: DateTime(2026, 1, 1),
    ),
  ];

  final _uuid = const Uuid();

  Future<List<BudgetModel>> getByCompany(String companyId) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _budgets.where((b) => b.companyId == companyId).toList();
  }

  Future<BudgetModel?> getById(String id) async {
    await Future.delayed(const Duration(milliseconds: 150));
    try {
      return _budgets.firstWhere((b) => b.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<BudgetModel> create({
    required String companyId,
    required String category,
    required double allocatedAmount,
  }) async {
    await Future.delayed(const Duration(milliseconds: 350));
    final budget = BudgetModel(
      id: _uuid.v4(),
      companyId: companyId,
      category: category,
      allocatedAmount: allocatedAmount,
      createdAt: DateTime.now(),
    );
    _budgets.add(budget);
    return budget;
  }

  Future<BudgetModel> update(BudgetModel budget) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final index = _budgets.indexWhere((b) => b.id == budget.id);
    if (index == -1) throw Exception('Budget introuvable');
    _budgets[index] = budget;
    return budget;
  }

  Future<void> delete(String id) async {
    await Future.delayed(const Duration(milliseconds: 250));
    _budgets.removeWhere((b) => b.id == id);
  }
}
