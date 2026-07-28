import 'package:uuid/uuid.dart';
import '../../../models/employee_model.dart';

class EmployeeRepository {
  static final List<EmployeeModel> _employees = [
    EmployeeModel(
      id: 'employee-1',
      userId: 'u-employee-1',
      companyId: 'company-1',
      fullName: 'Sarah Nguemo',
      email: 'employe@financialhub.com',
      position: 'Chargée de communication',
      joinedAt: DateTime(2024, 3, 5),
    ),
  ];

  final _uuid = const Uuid();

  Future<List<EmployeeModel>> getByCompany(String companyId) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _employees.where((e) => e.companyId == companyId).toList();
  }

  Future<EmployeeModel?> getById(String id) async {
    await Future.delayed(const Duration(milliseconds: 150));
    try {
      return _employees.firstWhere((e) => e.id == id);
    } catch (_) {
      return null;
    }
  }

  /// Retrouve la fiche employé correspondant à un utilisateur connecté
  /// (utilisé par le Profil pour permettre à un employé de modifier ses infos).
  Future<EmployeeModel?> getByUserId(String userId) async {
    await Future.delayed(const Duration(milliseconds: 150));
    try {
      return _employees.firstWhere((e) => e.userId == userId);
    } catch (_) {
      return null;
    }
  }

  Future<EmployeeModel> create({
    required String companyId,
    required String fullName,
    required String email,
    required String position,
  }) async {
    await Future.delayed(const Duration(milliseconds: 350));
    final employee = EmployeeModel(
      id: _uuid.v4(),
      userId: _uuid.v4(),
      companyId: companyId,
      fullName: fullName,
      email: email,
      position: position,
      joinedAt: DateTime.now(),
    );
    _employees.add(employee);
    return employee;
  }

  Future<EmployeeModel> update(EmployeeModel employee) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final index = _employees.indexWhere((e) => e.id == employee.id);
    if (index == -1) throw Exception('Employé introuvable');
    _employees[index] = employee;
    return employee;
  }

  Future<void> delete(String id) async {
    await Future.delayed(const Duration(milliseconds: 250));
    _employees.removeWhere((e) => e.id == id);
  }
}