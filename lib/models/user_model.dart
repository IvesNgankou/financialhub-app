import 'user_role.dart';

class UserModel {
  final String id;
  final String fullName;
  final String email;
  final UserRole role;
  final String? companyId;
  final String? avatarUrl;
  final String? phone;
  final String? position;
  final bool mustChangePassword;
  final DateTime createdAt;

  const UserModel({
    required this.id,
    required this.fullName,
    required this.email,
    required this.role,
    this.companyId,
    this.avatarUrl,
    this.phone,
    this.position,
    this.mustChangePassword = false,
    required this.createdAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String,
      fullName: json['full_name'] as String,
      email: json['email'] as String,
      role: UserRole.fromString(json['role'] as String),
      companyId: json['company_id'] as String?,
      avatarUrl: json['avatar_url'] as String?,
      phone: json['phone'] as String?,
      position: json['position'] as String?,
      mustChangePassword: json['must_change_password'] as bool? ?? false,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'full_name': fullName,
        'email': email,
        'role': role.name,
        'company_id': companyId,
        'avatar_url': avatarUrl,
        'phone': phone,
        'position': position,
        'must_change_password': mustChangePassword,
        'created_at': createdAt.toIso8601String(),
      };

  UserModel copyWith({
    String? fullName,
    String? email,
    UserRole? role,
    String? companyId,
    String? avatarUrl,
    String? phone,
    String? position,
    bool? mustChangePassword,
  }) {
    return UserModel(
      id: id,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      role: role ?? this.role,
      companyId: companyId ?? this.companyId,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      phone: phone ?? this.phone,
      position: position ?? this.position,
      mustChangePassword: mustChangePassword ?? this.mustChangePassword,
      createdAt: createdAt,
    );
  }
}
