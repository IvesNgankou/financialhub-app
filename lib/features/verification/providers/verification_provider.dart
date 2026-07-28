import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../models/company_verification_request.dart';
import '../../auth/providers/auth_provider.dart';
import '../../company/providers/company_provider.dart';
import '../repositories/verification_repository.dart';

final verificationRepositoryProvider =
    Provider<VerificationRepository>((ref) => VerificationRepository());

final allVerificationRequestsProvider =
    FutureProvider<List<CompanyVerificationRequest>>((ref) {
  return ref.watch(verificationRepositoryProvider).getAll();
});

final verificationRequestByIdProvider =
    FutureProvider.family<CompanyVerificationRequest?, String>((ref, id) {
  return ref.watch(verificationRepositoryProvider).getById(id);
});

class VerificationActionState {
  final bool isLoading;
  final String? errorMessage;
  const VerificationActionState({this.isLoading = false, this.errorMessage});
}

class VerificationController extends StateNotifier<VerificationActionState> {
  final Ref ref;
  VerificationController(this.ref) : super(const VerificationActionState());

  Future<bool> create(CompanyVerificationRequest request) async {
    state = const VerificationActionState(isLoading: true);
    try {
      await ref.read(verificationRepositoryProvider).create(request);
      ref.invalidate(allVerificationRequestsProvider);
      state = const VerificationActionState();
      return true;
    } catch (e) {
      state = VerificationActionState(errorMessage: e.toString());
      return false;
    }
  }

  Future<void> advanceStep(String id) async {
    try {
      await ref.read(verificationRepositoryProvider).advanceStep(id);
      ref.invalidate(verificationRequestByIdProvider(id));
    } catch (e) {
      state = VerificationActionState(errorMessage: e.toString());
    }
  }

  /// Approuve le dossier : crée le compte CEO et son entreprise, puis marque
  /// la demande comme approuvée. Le CEO peut se connecter immédiatement.
  Future<bool> approve(String id) async {
    state = const VerificationActionState(isLoading: true);
    try {
      final request =
          await ref.read(verificationRepositoryProvider).getById(id);
      if (request == null) throw Exception('Dossier introuvable');

      await ref.read(authRepositoryProvider).createCeoAccountFromRequest(
            email: request.email,
            password: request.password,
            fullName: request.fullName,
            phone: request.phone,
            position: request.position,
            companyName: request.companyName,
            companyIdentifier: request.companyIdentifier,
            location: request.location,
            rccm: request.rccm,
            niu: request.niu,
            legalForm: request.legalForm,
            sector: request.sector,
          );

      await ref.read(verificationRepositoryProvider).markApproved(id);

      ref.invalidate(allVerificationRequestsProvider);
      ref.invalidate(verificationRequestByIdProvider(id));
      ref.invalidate(allCompaniesProvider);
      state = const VerificationActionState();
      return true;
    } catch (e) {
      state = VerificationActionState(errorMessage: e.toString());
      return false;
    }
  }

  Future<bool> reject(String id, String reason) async {
    state = const VerificationActionState(isLoading: true);
    try {
      await ref.read(verificationRepositoryProvider).reject(id, reason);
      ref.invalidate(allVerificationRequestsProvider);
      ref.invalidate(verificationRequestByIdProvider(id));
      state = const VerificationActionState();
      return true;
    } catch (e) {
      state = VerificationActionState(errorMessage: e.toString());
      return false;
    }
  }
}

final verificationControllerProvider =
    StateNotifierProvider<VerificationController, VerificationActionState>(
        (ref) {
  return VerificationController(ref);
});
