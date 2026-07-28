import 'package:flutter/material.dart';

enum ExpenseStatus {
  pending,
  approved,
  rejected;

  String get label {
    switch (this) {
      case ExpenseStatus.pending:
        return 'En attente';
      case ExpenseStatus.approved:
        return 'Validée';
      case ExpenseStatus.rejected:
        return 'Rejetée';
    }
  }

  Color get color {
    switch (this) {
      case ExpenseStatus.pending:
        return const Color(0xFFF59E0B);
      case ExpenseStatus.approved:
        return const Color(0xFF10B981);
      case ExpenseStatus.rejected:
        return const Color(0xFFEF4444);
    }
  }

  static ExpenseStatus fromString(String value) {
    return ExpenseStatus.values.firstWhere(
      (s) => s.name == value,
      orElse: () => ExpenseStatus.pending,
    );
  }
}
