import 'dart:typed_data';
import 'package:uuid/uuid.dart';
import '../../../models/company_model.dart';

class CompanyRepository {
  static final List<CompanyModel> _companies = [
    CompanyModel(
      id: 'company-1',
      name: 'NovaTech SARL',
      identifier: 'ENT_Yaounde',
      location: 'Yaoundé, Cameroun',
      adminId: 'u-ceo-1',
      rccm: 'RC/YAO/2023/A/0912',
      niu: 'M012300912001X',
      legalForm: 'SARL',
      sector: 'Technologie',
      createdAt: DateTime(2024, 2, 1),
    ),
  ];

  final _uuid = const Uuid();

  Future<List<CompanyModel>> getAll() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return List.unmodifiable(_companies);
  }

  Future<CompanyModel?> getById(String id) async {
    await Future.delayed(const Duration(milliseconds: 150));
    try {
      return _companies.firstWhere((c) => c.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<CompanyModel> create({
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
    await Future.delayed(const Duration(milliseconds: 350));
    final company = CompanyModel(
      id: _uuid.v4(),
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
      createdAt: DateTime.now(),
    );
    _companies.add(company);
    return company;
  }

  Future<CompanyModel> update(CompanyModel company) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final index = _companies.indexWhere((c) => c.id == company.id);
    if (index == -1) throw Exception('Entreprise introuvable');
    _companies[index] = company;
    return company;
  }

  Future<void> delete(String id) async {
    await Future.delayed(const Duration(milliseconds: 250));
    _companies.removeWhere((c) => c.id == id);
  }
}
