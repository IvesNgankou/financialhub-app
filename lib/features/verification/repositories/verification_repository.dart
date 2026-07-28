import 'package:uuid/uuid.dart';
import '../../../models/company_verification_request.dart';

class VerificationRepository {
  static final List<CompanyVerificationRequest> _requests = [
    CompanyVerificationRequest(
      id: 'req-1',
      email: 'contact@atlantique-import.cm',
      password: 'demo1234',
      fullName: 'Marc Belinga',
      phone: '+237 677 12 34 56',
      position: 'Directeur Général',
      companyName: 'Atlantique Import SARL',
      companyIdentifier: 'ENT_Douala',
      location: 'Douala, Cameroun',
      rccm: 'RC/DLA/2023/B/4821',
      niu: 'M012398765001X',
      legalForm: 'SARL',
      sector: 'Commerce',
      createdAt: DateTime.now().subtract(const Duration(days: 2)),
    ),
    CompanyVerificationRequest(
      id: 'req-2',
      email: 'admin@greentech.cm',
      password: 'demo1234',
      fullName: 'Aïcha Moussa',
      phone: '+237 690 22 33 44',
      position: 'Fondatrice',
      companyName: 'GreenTech Solutions',
      companyIdentifier: 'ENT_Yaounde2',
      location: 'Yaoundé, Cameroun',
      rccm: 'RC/YAO/2024/A/1122',
      niu: 'M012311122002X',
      legalForm: 'SARL Unipersonnelle',
      sector: 'Technologie',
      createdAt: DateTime.now().subtract(const Duration(hours: 8)),
    ),
  ];

  final _uuid = const Uuid();

  Future<List<CompanyVerificationRequest>> getAll() async {
    await Future.delayed(const Duration(milliseconds: 300));
    final list = List<CompanyVerificationRequest>.from(_requests);
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  Future<CompanyVerificationRequest?> getById(String id) async {
    await Future.delayed(const Duration(milliseconds: 150));
    try {
      return _requests.firstWhere((r) => r.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<CompanyVerificationRequest> create(
      CompanyVerificationRequest request) async {
    await Future.delayed(const Duration(milliseconds: 400));
    final withId = CompanyVerificationRequest(
      id: _uuid.v4(),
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
      cniFrontBytes: request.cniFrontBytes,
      cniBackBytes: request.cniBackBytes,
      ownerPhotoBytes: request.ownerPhotoBytes,
      createdAt: DateTime.now(),
    );
    _requests.add(withId);
    return withId;
  }

  Future<CompanyVerificationRequest> advanceStep(String id) async {
    await Future.delayed(const Duration(milliseconds: 200));
    final index = _requests.indexWhere((r) => r.id == id);
    if (index == -1) throw Exception('Dossier introuvable');
    final current = _requests[index];
    final updated = current.copyWith(
        validatedSteps: (current.validatedSteps + 1).clamp(0, 4));
    _requests[index] = updated;
    return updated;
  }

  /// Marque le dossier comme approuvé. La création du compte CEO + de
  /// l'entreprise se fait séparément, dans `VerificationController.approve`.
  Future<CompanyVerificationRequest> markApproved(String id) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final index = _requests.indexWhere((r) => r.id == id);
    if (index == -1) throw Exception('Dossier introuvable');
    final updated = _requests[index]
        .copyWith(status: VerificationStatus.approved, validatedSteps: 4);
    _requests[index] = updated;
    return updated;
  }

  Future<CompanyVerificationRequest> reject(String id, String reason) async {
    await Future.delayed(const Duration(milliseconds: 400));
    final index = _requests.indexWhere((r) => r.id == id);
    if (index == -1) throw Exception('Dossier introuvable');
    final updated = _requests[index]
        .copyWith(status: VerificationStatus.rejected, rejectionReason: reason);
    _requests[index] = updated;
    return updated;
  }
}
