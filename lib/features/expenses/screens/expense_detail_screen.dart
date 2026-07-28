import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/formatters.dart';
import '../../../core/services/receipt_service.dart';
import '../../../core/widgets/app_drawer.dart';
import '../../../core/widgets/confirmation_dialog.dart';
import '../../../core/widgets/loading_widget.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/secondary_button.dart';
import '../../../core/widgets/status_chip.dart';
import '../../../models/expense_status.dart';
import '../../../models/user_role.dart';
import '../../auth/providers/auth_provider.dart';
import '../../company/providers/company_provider.dart';
import '../providers/expense_provider.dart';

/// Ouvre le détail d'une dépense dans un drawer.
Future<void> showExpenseDetailDrawer(BuildContext context, String expenseId) {
  return showAppDrawer(context,
      width: 520,
      builder: (context) => ExpenseDetailPanel(expenseId: expenseId));
}

void _showReceiptFullScreen(BuildContext context, String receiptUrl) {
  showDialog(
    context: context,
    builder: (context) => Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(24),
      child: Stack(
        alignment: Alignment.topRight,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: InteractiveViewer(
              child: Image.memory(
                base64Decode(receiptUrl.split(',').last),
                fit: BoxFit.contain,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: CircleAvatar(
              backgroundColor: Colors.black.withOpacity(0.55),
              child: IconButton(
                icon: const Icon(Icons.close_rounded, color: Colors.white),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class ExpenseDetailPanel extends ConsumerWidget {
  final String expenseId;
  const ExpenseDetailPanel({super.key, required this.expenseId});

  Future<void> _reject(
      BuildContext context, WidgetRef ref, dynamic expense) async {
    final reasonController = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Motif du rejet'),
        content: TextField(
          controller: reasonController,
          maxLines: 3,
          decoration: const InputDecoration(
              hintText: 'Expliquez pourquoi cette dépense est rejetée...'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Annuler')),
          FilledButton(
            style: FilledButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.error),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Rejeter'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      final ok =
          await ref.read(expenseControllerProvider.notifier).rejectExpense(
                expense,
                reason: reasonController.text.trim().isEmpty
                    ? 'Non conforme à la politique de dépenses.'
                    : reasonController.text.trim(),
              );
      if (ok && context.mounted) Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final expenseAsync = ref.watch(expenseByIdProvider(expenseId));
    final currentUser = ref.watch(authControllerProvider).user;
    final actionState = ref.watch(expenseControllerProvider);

    return Column(
      children: [
        const AppDrawerHeader(
            icon: Icons.receipt_long_rounded, title: 'Détail de la dépense'),
        Expanded(
          child: expenseAsync.when(
            loading: () => const LoadingWidget(),
            error: (e, st) => Center(child: Text('Erreur : $e')),
            data: (expense) {
              if (expense == null)
                return const Center(child: Text('Dépense introuvable.'));

              final isOwner = currentUser?.id == expense.employeeId;
              final isCeo = currentUser?.role == UserRole.admin;
              final canManage =
                  isOwner && expense.status == ExpenseStatus.pending;
              final canValidate =
                  isCeo && expense.status == ExpenseStatus.pending;

              return SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                            child: Text(expense.title,
                                style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold))),
                        StatusChip(status: expense.status),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                        'Par ${expense.employeeName} · ${Formatters.date(expense.date)}',
                        style: TextStyle(
                            color: Theme.of(context).colorScheme.outline)),
                    const SizedBox(height: 24),
                    _InfoTile(
                        label: 'Montant',
                        value: Formatters.currency(expense.amount)),
                    _InfoTile(label: 'Catégorie', value: expense.category),
                    _InfoTile(label: 'Description', value: expense.description),
                    if (expense.receiptUrl != null) ...[
                      Text('Reçu',
                          style: TextStyle(
                              color: Theme.of(context).colorScheme.outline,
                              fontSize: 12.5)),
                      const SizedBox(height: 4),
                      GestureDetector(
                        onTap: () => _showReceiptFullScreen(
                            context, expense.receiptUrl!),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: Image.memory(
                            base64Decode(
                                expense.receiptUrl!.split(',').last),
                            width: double.infinity,
                            height: 180,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                    ],
                    if (expense.status == ExpenseStatus.rejected &&
                        expense.rejectionReason != null)
                      _InfoTile(
                          label: 'Motif du rejet',
                          value: expense.rejectionReason!,
                          isError: true),
                    if (expense.status == ExpenseStatus.approved) ...[
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            final company = await ref.read(
                                companyByIdProvider(expense.companyId).future);
                            await ReceiptService.printReceipt(
                                expense: expense,
                                companyName: company?.name ?? '');
                          },
                          icon: const Icon(Icons.picture_as_pdf_rounded),
                          label: const Text('Imprimer / Télécharger le reçu'),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size.fromHeight(50),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 24),
                    if (canValidate)
                      Row(
                        children: [
                          Expanded(
                            child: PrimaryButton(
                              label: 'Approuver',
                              icon: Icons.check_rounded,
                              isLoading: actionState.isLoading,
                              onPressed: () async {
                                final ok = await ref
                                    .read(expenseControllerProvider.notifier)
                                    .approveExpense(expense);
                                if (ok && context.mounted)
                                  Navigator.of(context).pop();
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: SecondaryButton(
                                label: 'Rejeter',
                                icon: Icons.close_rounded,
                                onPressed: () =>
                                    _reject(context, ref, expense)),
                          ),
                        ],
                      ),
                    if (canManage)
                      SecondaryButton(
                        label: 'Supprimer',
                        icon: Icons.delete_outline_rounded,
                        width: double.infinity,
                        onPressed: () async {
                          final confirmed = await ConfirmationDialog.show(
                            context,
                            title: 'Supprimer la dépense',
                            message: 'Cette action est irréversible.',
                            confirmLabel: 'Supprimer',
                            isDestructive: true,
                          );
                          if (confirmed) {
                            final ok = await ref
                                .read(expenseControllerProvider.notifier)
                                .deleteExpense(expense);
                            if (ok && context.mounted)
                              Navigator.of(context).pop();
                          }
                        },
                      ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _InfoTile extends StatelessWidget {
  final String label;
  final String value;
  final bool isError;
  const _InfoTile(
      {required this.label, required this.value, this.isError = false});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(color: scheme.outline, fontSize: 12.5)),
          const SizedBox(height: 4),
          Text(value,
              style: TextStyle(
                  fontSize: 15.5, color: isError ? scheme.error : null)),
        ],
      ),
    );
  }
}
