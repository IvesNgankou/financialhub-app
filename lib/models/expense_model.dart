import 'expense_status.dart';

class ExpenseModel {
  final String id;
  final String employeeId;
  final String employeeName;
  final String companyId;
  final String title;
  final String description;
  final double amount;
  final String category; // correspond à BudgetModel.category
  final String? receiptUrl; // justificatif, plus tard
  final DateTime date;
  final ExpenseStatus status;
  final String? rejectionReason;

  const ExpenseModel({
    required this.id,
    required this.employeeId,
    required this.employeeName,
    required this.companyId,
    required this.title,
    required this.description,
    required this.amount,
    required this.category,
    this.receiptUrl,
    required this.date,
    this.status = ExpenseStatus.pending,
    this.rejectionReason,
  });

  factory ExpenseModel.fromJson(Map<String, dynamic> json) {
    return ExpenseModel(
      id: json['id'] as String,
      employeeId: json['employee_id'] as String,
      employeeName: json['employee_name'] as String,
      companyId: json['company_id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      amount: (json['amount'] as num).toDouble(),
      category: json['category'] as String,
      receiptUrl: json['receipt_url'] as String?,
      date: DateTime.parse(json['date'] as String),
      status: ExpenseStatus.fromString(json['status'] as String),
      rejectionReason: json['rejection_reason'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'employee_id': employeeId,
        'employee_name': employeeName,
        'company_id': companyId,
        'title': title,
        'description': description,
        'amount': amount,
        'category': category,
        'receipt_url': receiptUrl,
        'date': date.toIso8601String(),
        'status': status.name,
        'rejection_reason': rejectionReason,
      };

  ExpenseModel copyWith({
    String? title,
    String? description,
    double? amount,
    String? category,
    DateTime? date,
    ExpenseStatus? status,
    String? rejectionReason,
  }) {
    return ExpenseModel(
      id: id,
      employeeId: employeeId,
      employeeName: employeeName,
      companyId: companyId,
      title: title ?? this.title,
      description: description ?? this.description,
      amount: amount ?? this.amount,
      category: category ?? this.category,
      receiptUrl: receiptUrl,
      date: date ?? this.date,
      status: status ?? this.status,
      rejectionReason: rejectionReason ?? this.rejectionReason,
    );
  }
}
