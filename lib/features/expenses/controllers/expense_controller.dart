import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../models/expense_model.dart';
import '../../../models/expense_status.dart';
import '../../../models/notification_model.dart';
import '../../company/providers/company_provider.dart';
import '../../notifications/providers/notification_provider.dart';
import '../providers/expense_provider.dart';

class ExpenseActionState {
  final bool isLoading;
  final String? errorMessage;
  const ExpenseActionState({this.isLoading = false, this.errorMessage});
}

class ExpenseController extends StateNotifier<ExpenseActionState> {
  final Ref ref;

  ExpenseController(this.ref) : super(const ExpenseActionState());

  Future<bool> createExpense({
    required String employeeId,
    required String employeeName,
    required String companyId,
    required String title,
    required String description,
    required double amount,
    required String category,
    required DateTime date,
    String? receiptUrl,
  }) async {
    state = const ExpenseActionState(isLoading: true);
    try {
      final repo = ref.read(expenseRepositoryProvider);
      final created = await repo.create(ExpenseModel(
        id: const Uuid().v4(),
        employeeId: employeeId,
        employeeName: employeeName,
        companyId: companyId,
        title: title,
        description: description,
        amount: amount,
        category: category,
        date: date,
        receiptUrl: receiptUrl,
      ));

      _invalidateAll(
          companyId: companyId, employeeId: employeeId, expenseId: created.id);
      state = const ExpenseActionState();

      // La notification ne doit jamais faire échouer la création de la dépense.
      unawaited(_notifySafely(() async {
        final company = await ref.read(companyByIdProvider(companyId).future);
        if (company != null) {
          await ref.read(notificationRepositoryProvider).send(
                userId: company.adminId,
                type: NotificationType.expenseCreated,
                title: 'Nouvelle dépense à valider',
                message:
                    '$employeeName a soumis "${created.title}" pour ${created.amount.toStringAsFixed(0)} €.',
                relatedId: created.id,
              );
        }
      }));

      return true;
    } catch (e) {
      state = ExpenseActionState(errorMessage: e.toString());
      return false;
    }
  }

  Future<bool> approveExpense(ExpenseModel expense) async {
    state = const ExpenseActionState(isLoading: true);
    try {
      final repo = ref.read(expenseRepositoryProvider);
      await repo.updateStatus(id: expense.id, status: ExpenseStatus.approved);
      _invalidateAll(
          companyId: expense.companyId,
          employeeId: expense.employeeId,
          expenseId: expense.id);
      state = const ExpenseActionState();

      unawaited(
          _notifySafely(() => ref.read(notificationRepositoryProvider).send(
                userId: expense.employeeId,
                type: NotificationType.expenseApproved,
                title: 'Dépense validée',
                message: 'Votre dépense "${expense.title}" a été validée.',
                relatedId: expense.id,
              )));

      return true;
    } catch (e) {
      state = ExpenseActionState(errorMessage: e.toString());
      return false;
    }
  }

  Future<bool> rejectExpense(ExpenseModel expense,
      {required String reason}) async {
    state = const ExpenseActionState(isLoading: true);
    try {
      final repo = ref.read(expenseRepositoryProvider);
      await repo.updateStatus(
          id: expense.id,
          status: ExpenseStatus.rejected,
          rejectionReason: reason);
      _invalidateAll(
          companyId: expense.companyId,
          employeeId: expense.employeeId,
          expenseId: expense.id);
      state = const ExpenseActionState();

      unawaited(
          _notifySafely(() => ref.read(notificationRepositoryProvider).send(
                userId: expense.employeeId,
                type: NotificationType.expenseRejected,
                title: 'Dépense rejetée',
                message:
                    'Votre dépense "${expense.title}" a été rejetée : $reason',
                relatedId: expense.id,
              )));

      return true;
    } catch (e) {
      state = ExpenseActionState(errorMessage: e.toString());
      return false;
    }
  }

  Future<bool> deleteExpense(ExpenseModel expense) async {
    if (expense.status != ExpenseStatus.pending) {
      state = const ExpenseActionState(
          errorMessage: 'Seule une dépense en attente peut être supprimée.');
      return false;
    }
    state = const ExpenseActionState(isLoading: true);
    try {
      await ref.read(expenseRepositoryProvider).delete(expense.id);
      _invalidateAll(
          companyId: expense.companyId,
          employeeId: expense.employeeId,
          expenseId: expense.id);
      state = const ExpenseActionState();
      return true;
    } catch (e) {
      state = ExpenseActionState(errorMessage: e.toString());
      return false;
    }
  }

  Future<bool> updateExpense(ExpenseModel expense) async {
    if (expense.status != ExpenseStatus.pending) {
      state = const ExpenseActionState(
          errorMessage: 'Seule une dépense en attente peut être modifiée.');
      return false;
    }
    state = const ExpenseActionState(isLoading: true);
    try {
      await ref.read(expenseRepositoryProvider).update(expense);
      _invalidateAll(
          companyId: expense.companyId,
          employeeId: expense.employeeId,
          expenseId: expense.id);
      state = const ExpenseActionState();
      return true;
    } catch (e) {
      state = ExpenseActionState(errorMessage: e.toString());
      return false;
    }
  }

  Future<void> _notifySafely(Future<void> Function() action) async {
    try {
      await action();
    } catch (_) {
      // Une notification qui échoue ne doit jamais remonter comme une erreur métier.
    }
  }

  void _invalidateAll(
      {required String companyId,
      required String employeeId,
      String? expenseId}) {
    ref.invalidate(companyExpensesProvider(companyId));
    ref.invalidate(myExpensesProvider(employeeId));
    ref.invalidate(allExpensesProvider);
    ref.invalidate(pendingExpensesProvider(companyId));
    if (expenseId != null) ref.invalidate(expenseByIdProvider(expenseId));
  }
}

void unawaited(Future<void> future) {}
