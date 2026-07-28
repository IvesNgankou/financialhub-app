import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../models/company_model.dart';
import '../controllers/company_controller.dart';
import '../repositories/company_repository.dart';

final companyRepositoryProvider =
    Provider<CompanyRepository>((ref) => CompanyRepository());

final allCompaniesProvider = FutureProvider<List<CompanyModel>>((ref) {
  return ref.watch(companyRepositoryProvider).getAll();
});

final companyByIdProvider =
    FutureProvider.family<CompanyModel?, String>((ref, id) {
  return ref.watch(companyRepositoryProvider).getById(id);
});

final companyControllerProvider =
    StateNotifierProvider<CompanyController, CompanyActionState>((ref) {
  return CompanyController(ref);
});
