class BudgetModel {
  final String id;
  final String companyId;
  final String category;
  final double allocatedAmount;
  final double spentAmount;
  final DateTime createdAt;

  const BudgetModel({
    required this.id,
    required this.companyId,
    required this.category,
    required this.allocatedAmount,
    this.spentAmount = 0,
    required this.createdAt,
  });

  double get remainingAmount => allocatedAmount - spentAmount;

  double get consumedPercentage =>
      allocatedAmount <= 0 ? 0 : (spentAmount / allocatedAmount).clamp(0, 2);

  bool get isNearLimit => consumedPercentage >= 0.8 && consumedPercentage < 1.0;

  bool get isOverBudget => consumedPercentage >= 1.0;

  factory BudgetModel.fromJson(Map<String, dynamic> json) {
    return BudgetModel(
      id: json['id'] as String,
      companyId: json['company_id'] as String,
      category: json['category'] as String,
      allocatedAmount: (json['allocated_amount'] as num).toDouble(),
      spentAmount: (json['spent_amount'] as num?)?.toDouble() ?? 0,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'company_id': companyId,
        'category': category,
        'allocated_amount': allocatedAmount,
        'spent_amount': spentAmount,
        'created_at': createdAt.toIso8601String(),
      };

  BudgetModel copyWith({
    String? category,
    double? allocatedAmount,
    double? spentAmount,
  }) {
    return BudgetModel(
      id: id,
      companyId: companyId,
      category: category ?? this.category,
      allocatedAmount: allocatedAmount ?? this.allocatedAmount,
      spentAmount: spentAmount ?? this.spentAmount,
      createdAt: createdAt,
    );
  }
}
