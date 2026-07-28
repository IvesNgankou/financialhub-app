import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../models/company_model.dart';
import '../providers/company_provider.dart';
import 'dart:typed_data';

class CompanyActionState {
  final bool isLoading;
  final String? errorMessage;
  const CompanyActionState({this.isLoading = false, this.errorMessage});
}

class CompanyController extends StateNotifier<CompanyActionState> {
  final Ref ref;
  CompanyController(this.ref) : super(const CompanyActionState());

  Future<bool> createCompany({
    required String name,
    required String identifier,
    required String location,
    required String adminId,
    String? rccm,
    String? niu,
    String? legalForm,
    String? sector,
    Uint8List? cniFrontBytes,
    Uint8List? cniBackBytes,
    Uint8List? ownerPhotoBytes,
  }) async {
    state = const CompanyActionState(isLoading: true);
    try {
      await ref.read(companyRepositoryProvider).create(
            name: name,
            identifier: identifier,
            location: location,
            adminId: adminId,
            rccm: rccm,
            niu: niu,
            legalForm: legalForm,
            sector: sector,
            cniFrontBytes: cniFrontBytes,
            cniBackBytes: cniBackBytes,
            ownerPhotoBytes: ownerPhotoBytes,
          );
      ref.invalidate(allCompaniesProvider);
      state = const CompanyActionState();
      return true;
    } catch (e) {
      state = CompanyActionState(errorMessage: e.toString());
      return false;
    }
  }

  Future<bool> updateCompany(CompanyModel company) async {
    state = const CompanyActionState(isLoading: true);
    try {
      await ref.read(companyRepositoryProvider).update(company);
      ref.invalidate(allCompaniesProvider);
      ref.invalidate(companyByIdProvider(company.id));
      state = const CompanyActionState();
      return true;
    } catch (e) {
      state = CompanyActionState(errorMessage: e.toString());
      return false;
    }
  }

  Future<bool> deleteCompany(String id) async {
    state = const CompanyActionState(isLoading: true);
    try {
      await ref.read(companyRepositoryProvider).delete(id);
      ref.invalidate(allCompaniesProvider);
      state = const CompanyActionState();
      return true;
    } catch (e) {
      state = CompanyActionState(errorMessage: e.toString());
      return false;
    }
  }
}
