import 'package:financialhub/core/widgets/blurred_modal.dart';
import 'package:financialhub/features/expenses/screens/new_expense_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/constants.dart';
import '../../../core/utils/app_toast.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/app_drawer.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../core/widgets/primary_button.dart';
import '../../auth/providers/auth_provider.dart';
import '../providers/budget_provider.dart';

Future<void> showNewBudgetModal(BuildContext context) {
  return showAppDrawer(context, builder: (context) => const NewBudgetForm());
}

class NewBudgetForm extends ConsumerStatefulWidget {
  const NewBudgetForm({super.key});

  @override
  ConsumerState<NewBudgetForm> createState() => _NewBudgetFormState();
}

class _NewBudgetFormState extends ConsumerState<NewBudgetForm> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  String _category = AppConstants.defaultCategories.first;

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final companyId = ref.read(authControllerProvider).user?.companyId ?? '';
    final success =
        await ref.read(budgetControllerProvider.notifier).createBudget(
              companyId: companyId,
              category: _category,
              allocatedAmount:
                  double.parse(_amountController.text.replaceAll(',', '.')),
            );
    if (!mounted) return;
    if (success) {
      AppToast.success(context, 'Budget créé');
      Navigator.of(context).pop();
    } else {
      AppToast.error(
          context, 'Erreur', ref.read(budgetControllerProvider).errorMessage);
    }
  }

  @override
  Widget build(BuildContext context) {
    final actionState = ref.watch(budgetControllerProvider);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const ModalHeader(
            icon: Icons.pie_chart_rounded,
            title: 'Nouveau budget',
            subtitle: 'Allouez une enveloppe par catégorie'),
        Flexible(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Catégorie',
                      style: Theme.of(context).textTheme.labelLarge),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    initialValue: _category,
                    items: AppConstants.defaultCategories
                        .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                        .toList(),
                    onChanged: (v) =>
                        setState(() => _category = v ?? _category),
                  ),
                  const SizedBox(height: 18),
                  CustomTextField(
                    label: 'Montant alloué (FCFA)',
                    onSubmitted: (_) => _submit(),
                    hint: 'Ex : 5000',
                    controller: _amountController,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    validator: Validators.amount,
                  ),
                ],
              ),
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
              border: Border(
                  top: BorderSide(
                      color: Theme.of(context)
                          .colorScheme
                          .outlineVariant
                          .withOpacity(0.4)))),
          child: Row(
            children: [
              Expanded(
                  child: TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Annuler'))),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: PrimaryButton(
                    label: 'Créer le budget',
                    icon: Icons.check_rounded,
                    isLoading: actionState.isLoading,
                    onPressed: _submit),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
