import 'dart:typed_data';

enum VerificationStatus { pending, approved, rejected }

class CompanyVerificationRequest {
  final String id;
  final String email;
  final String password;
  final String fullName;
  final String phone;
  final String position;
  final String companyName;
  final String companyIdentifier;
  final String location;
  final String rccm;
  final String niu;
  final String legalForm;
  final String sector;
  final Uint8List? cniFrontBytes;
  final Uint8List? cniBackBytes;
  final Uint8List? ownerPhotoBytes;
  final VerificationStatus status;
  final int validatedSteps;
  final String? rejectionReason;
  final DateTime createdAt;

  const CompanyVerificationRequest({
    required this.id,
    required this.email,
    required this.password,
    required this.fullName,
    required this.phone,
    required this.position,
    required this.companyName,
    required this.companyIdentifier,
    required this.location,
    required this.rccm,
    required this.niu,
    required this.legalForm,
    required this.sector,
    this.cniFrontBytes,
    this.cniBackBytes,
    this.ownerPhotoBytes,
    this.status = VerificationStatus.pending,
    this.validatedSteps = 0,
    this.rejectionReason,
    required this.createdAt,
  });

  CompanyVerificationRequest copyWith(
      {VerificationStatus? status,
      int? validatedSteps,
      String? rejectionReason}) {
    return CompanyVerificationRequest(
      id: id,
      email: email,
      password: password,
      fullName: fullName,
      phone: phone,
      position: position,
      companyName: companyName,
      companyIdentifier: companyIdentifier,
      location: location,
      rccm: rccm,
      niu: niu,
      legalForm: legalForm,
      sector: sector,
      cniFrontBytes: cniFrontBytes,
      cniBackBytes: cniBackBytes,
      ownerPhotoBytes: ownerPhotoBytes,
      status: status ?? this.status,
      validatedSteps: validatedSteps ?? this.validatedSteps,
      rejectionReason: rejectionReason ?? this.rejectionReason,
      createdAt: createdAt,
    );
  }
}
