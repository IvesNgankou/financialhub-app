import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../models/employee_model.dart';
import '../controllers/employee_controller.dart';
import '../repositories/employee_repository.dart';

final employeeRepositoryProvider = Provider<EmployeeRepository>((ref) => EmployeeRepository());

final companyEmployeesProvider = FutureProvider.family<List<EmployeeModel>, String>((ref, companyId) {
  return ref.watch(employeeRepositoryProvider).getByCompany(companyId);
});

final employeeByIdProvider = FutureProvider.family<EmployeeModel?, String>((ref, id) {
  return ref.watch(employeeRepositoryProvider).getById(id);
});

final myEmployeeRecordProvider = FutureProvider.family<EmployeeModel?, String>((ref, userId) {
  return ref.watch(employeeRepositoryProvider).getByUserId(userId);
});

final employeeControllerProvider = StateNotifierProvider<EmployeeController, EmployeeActionState>((ref) {
  return EmployeeController(ref);
});