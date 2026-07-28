import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../models/employee_model.dart';
import '../../../models/notification_model.dart';
import '../../company/providers/company_provider.dart';
import '../../notifications/providers/notification_provider.dart';
import '../providers/employee_provider.dart';

class EmployeeActionState {
  final bool isLoading;
  final String? errorMessage;
  const EmployeeActionState({this.isLoading = false, this.errorMessage});
}

class EmployeeController extends StateNotifier<EmployeeActionState> {
  final Ref ref;
  EmployeeController(this.ref) : super(const EmployeeActionState());

  Future<bool> createEmployee({
    required String companyId,
    required String fullName,
    required String email,
    required String position,
  }) async {
    state = const EmployeeActionState(isLoading: true);
    try {
      await ref.read(employeeRepositoryProvider).create(
            companyId: companyId,
            fullName: fullName,
            email: email,
            position: position,
          );
      ref.invalidate(companyEmployeesProvider(companyId));
      state = const EmployeeActionState();
      return true;
    } catch (e) {
      state = EmployeeActionState(errorMessage: e.toString());
      return false;
    }
  }

  /// Utilisé par le CEO pour modifier un de ses employés (aucune notification).
  Future<bool> updateEmployee(EmployeeModel employee) async {
    state = const EmployeeActionState(isLoading: true);
    try {
      await ref.read(employeeRepositoryProvider).update(employee);
      ref.invalidate(companyEmployeesProvider(employee.companyId));
      state = const EmployeeActionState();
      return true;
    } catch (e) {
      state = EmployeeActionState(errorMessage: e.toString());
      return false;
    }
  }

  /// Utilisé par l'employé lui-même depuis son Profil : met à jour sa fiche
  /// ET notifie le CEO de l'entreprise (équivalent du trigger SQL Supabase).
  Future<bool> updateOwnInfo(EmployeeModel employee) async {
    state = const EmployeeActionState(isLoading: true);
    try {
      await ref.read(employeeRepositoryProvider).update(employee);

      final company =
          await ref.read(companyRepositoryProvider).getById(employee.companyId);
      if (company != null) {
        await ref.read(notificationRepositoryProvider).send(
              userId: company.adminId,
              type: NotificationType.employeeProfileUpdated,
              title: 'Informations employé mises à jour',
              message: '${employee.fullName} a modifié ses informations : '
                  'nom = ${employee.fullName}, email = ${employee.email}, poste = ${employee.position}.',
              relatedId: employee.id,
            );
      }

      ref.invalidate(companyEmployeesProvider(employee.companyId));
      ref.invalidate(myEmployeeRecordProvider(employee.userId));
      state = const EmployeeActionState();
      return true;
    } catch (e) {
      state = EmployeeActionState(errorMessage: e.toString());
      return false;
    }
  }

  Future<bool> deleteEmployee(EmployeeModel employee) async {
    state = const EmployeeActionState(isLoading: true);
    try {
      await ref.read(employeeRepositoryProvider).delete(employee.id);
      ref.invalidate(companyEmployeesProvider(employee.companyId));
      state = const EmployeeActionState();
      return true;
    } catch (e) {
      state = EmployeeActionState(errorMessage: e.toString());
      return false;
    }
  }
}
