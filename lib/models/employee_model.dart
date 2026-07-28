class EmployeeModel {
  final String id;
  final String userId;
  final String companyId;
  final String fullName;
  final String email;
  final String position;
  final DateTime joinedAt;

  const EmployeeModel({
    required this.id,
    required this.userId,
    required this.companyId,
    required this.fullName,
    required this.email,
    required this.position,
    required this.joinedAt,
  });

  factory EmployeeModel.fromJson(Map<String, dynamic> json) {
    return EmployeeModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      companyId: json['company_id'] as String,
      fullName: json['full_name'] as String,
      email: json['email'] as String,
      position: json['position'] as String,
      joinedAt: DateTime.parse(json['joined_at'] as String),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'user_id': userId,
        'company_id': companyId,
        'full_name': fullName,
        'email': email,
        'position': position,
        'joined_at': joinedAt.toIso8601String(),
      };

  EmployeeModel copyWith({String? fullName, String? position}) {
    return EmployeeModel(
      id: id,
      userId: userId,
      companyId: companyId,
      fullName: fullName ?? this.fullName,
      email: email,
      position: position ?? this.position,
      joinedAt: joinedAt,
    );
  }
}
