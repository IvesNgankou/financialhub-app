import 'package:uuid/uuid.dart';
import '../../../models/expense_model.dart';
import '../../../models/expense_status.dart';

class ExpenseRepository {
  static final List<ExpenseModel> _expenses = [
    ExpenseModel(
      id: 'exp-1',
      employeeId: 'u-employee-1',
      employeeName: 'Sarah Nguemo',
      companyId: 'company-1',
      title: 'Campagne Facebook Ads',
      description: 'Boost de publications pour le lancement produit.',
      amount: 450,
      category: 'Marketing',
      date: DateTime.now().subtract(const Duration(days: 6)),
      status: ExpenseStatus.approved,
    ),
    ExpenseModel(
      id: 'exp-2',
      employeeId: 'u-employee-1',
      employeeName: 'Sarah Nguemo',
      companyId: 'company-1',
      title: 'Impression flyers',
      description: 'Flyers pour le salon professionnel.',
      amount: 120,
      category: 'Communication',
      date: DateTime.now().subtract(const Duration(days: 3)),
      status: ExpenseStatus.pending,
    ),
    ExpenseModel(
      id: 'exp-3',
      employeeId: 'u-employee-1',
      employeeName: 'Sarah Nguemo',
      companyId: 'company-1',
      title: 'Formation équipe RH',
      description: 'Séminaire externe sur le recrutement.',
      amount: 300,
      category: 'RH',
      date: DateTime.now().subtract(const Duration(days: 1)),
      status: ExpenseStatus.rejected,
      rejectionReason: 'Budget RH déjà consommé ce mois-ci.',
    ),
  ];

  final _uuid = const Uuid();

  Future<List<ExpenseModel>> getByCompany(String companyId) async {
    await Future.delayed(const Duration(milliseconds: 350));
    return _expenses.where((e) => e.companyId == companyId).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  Future<List<ExpenseModel>> getByEmployee(String employeeId) async {
    await Future.delayed(const Duration(milliseconds: 350));
    return _expenses.where((e) => e.employeeId == employeeId).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  Future<List<ExpenseModel>> getPendingByCompany(String companyId) async {
    final list = await getByCompany(companyId);
    return list.where((e) => e.status == ExpenseStatus.pending).toList();
  }

  Future<List<ExpenseModel>> getAll() async {
    await Future.delayed(const Duration(milliseconds: 350));
    return List.unmodifiable(_expenses);
  }

  Future<ExpenseModel?> getById(String id) async {
    await Future.delayed(const Duration(milliseconds: 150));
    try {
      return _expenses.firstWhere((e) => e.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<ExpenseModel> create(ExpenseModel expense) async {
    await Future.delayed(const Duration(milliseconds: 400));
    final withId = ExpenseModel(
      id: _uuid.v4(),
      employeeId: expense.employeeId,
      employeeName: expense.employeeName,
      companyId: expense.companyId,
      title: expense.title,
      description: expense.description,
      amount: expense.amount,
      category: expense.category,
      receiptUrl: expense.receiptUrl,
      date: expense.date,
      status: ExpenseStatus.pending,
    );
    _expenses.add(withId);
    return withId;
  }

  Future<ExpenseModel> updateStatus({
    required String id,
    required ExpenseStatus status,
    String? rejectionReason,
  }) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final index = _expenses.indexWhere((e) => e.id == id);
    if (index == -1) throw Exception('Dépense introuvable');
    final updated = _expenses[index]
        .copyWith(status: status, rejectionReason: rejectionReason);
    _expenses[index] = updated;
    return updated;
  }

  Future<ExpenseModel> update(ExpenseModel expense) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final index = _expenses.indexWhere((e) => e.id == expense.id);
    if (index == -1) throw Exception('Dépense introuvable');
    _expenses[index] = expense;
    return expense;
  }

  Future<void> delete(String id) async {
    await Future.delayed(const Duration(milliseconds: 250));
    _expenses.removeWhere((e) => e.id == id);
  }
}
