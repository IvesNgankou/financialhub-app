import 'dart:typed_data';

class CompanyModel {
  final String id;
  final String name;
  final String identifier;
  final String? location;
  final String adminId;
  final String? logoUrl;
  final String? rccm;
  final String? niu;
  final String? legalForm;
  final String? sector;
  final Uint8List? cniFrontBytes;
  final Uint8List? cniBackBytes;
  final Uint8List? ownerPhotoBytes;
  final DateTime createdAt;

  const CompanyModel({
    required this.id,
    required this.name,
    required this.identifier,
    this.location,
    required this.adminId,
    this.logoUrl,
    this.rccm,
    this.niu,
    this.legalForm,
    this.sector,
    this.cniFrontBytes,
    this.cniBackBytes,
    this.ownerPhotoBytes,
    required this.createdAt,
  });

  factory CompanyModel.fromJson(Map<String, dynamic> json) {
    return CompanyModel(
      id: json['id'] as String,
      name: json['name'] as String,
      identifier: json['identifier'] as String? ?? '',
      location: json['location'] as String?,
      adminId: json['admin_id'] as String,
      logoUrl: json['logo_url'] as String?,
      rccm: json['rccm'] as String?,
      niu: json['niu'] as String?,
      legalForm: json['legal_form'] as String?,
      sector: json['sector'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'identifier': identifier,
        'location': location,
        'admin_id': adminId,
        'logo_url': logoUrl,
        'rccm': rccm,
        'niu': niu,
        'legal_form': legalForm,
        'sector': sector,
        'created_at': createdAt.toIso8601String(),
      };

  CompanyModel copyWith(
      {String? name,
      String? location,
      String? logoUrl,
      String? rccm,
      String? niu,
      String? legalForm,
      String? sector}) {
    return CompanyModel(
      id: id,
      name: name ?? this.name,
      identifier: identifier,
      location: location ?? this.location,
      adminId: adminId,
      logoUrl: logoUrl ?? this.logoUrl,
      rccm: rccm ?? this.rccm,
      niu: niu ?? this.niu,
      legalForm: legalForm ?? this.legalForm,
      sector: sector ?? this.sector,
      cniFrontBytes: cniFrontBytes,
      cniBackBytes: cniBackBytes,
      ownerPhotoBytes: ownerPhotoBytes,
      createdAt: createdAt,
    );
  }
}
