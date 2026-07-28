import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/app_toast.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/blurred_modal.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../core/widgets/primary_button.dart';
import '../../auth/providers/auth_provider.dart';
import '../providers/employee_provider.dart';

Future<void> showEmployeeFormModal(BuildContext context, {String? employeeId}) {
  return showBlurredModal(context,
      builder: (context) => EmployeeForm(employeeId: employeeId));
}

class EmployeeForm extends ConsumerStatefulWidget {
  final String? employeeId;
  const EmployeeForm({super.key, this.employeeId});

  @override
  ConsumerState<EmployeeForm> createState() => _EmployeeFormState();
}

class _EmployeeFormState extends ConsumerState<EmployeeForm> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _positionController = TextEditingController();
  bool _loadedInitialValues = false;

  bool get isEditing => widget.employeeId != null;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _positionController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final controller = ref.read(employeeControllerProvider.notifier);
    bool success;
    if (isEditing) {
      final current =
          await ref.read(employeeByIdProvider(widget.employeeId!).future);
      success = await controller.updateEmployee(current!.copyWith(
        fullName: _nameController.text.trim(),
        position: _positionController.text.trim(),
      ));
    } else {
      final companyId = ref.read(authControllerProvider).user?.companyId ?? '';
      success = await controller.createEmployee(
        companyId: companyId,
        fullName: _nameController.text.trim(),
        email: _emailController.text.trim(),
        position: _positionController.text.trim(),
      );
    }
    if (!mounted) return;
    if (success) {
      AppToast.success(
          context, isEditing ? 'Employé modifié' : 'Employé ajouté');
      Navigator.of(context).pop();
    } else {
      AppToast.error(
          context, 'Erreur', ref.read(employeeControllerProvider).errorMessage);
    }
  }

  Widget _form() {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          CustomTextField(
              label: 'Nom complet',
              controller: _nameController,
              validator: (v) => Validators.required(v, field: 'Le nom')),
          const SizedBox(height: 18),
          CustomTextField(
            label: 'Email',
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            validator: isEditing ? null : Validators.email,
          ),
          const SizedBox(height: 18),
          CustomTextField(
              label: 'Poste',
              onSubmitted: (_) => _submit(),
              controller: _positionController,
              validator: (v) => Validators.required(v, field: 'Le poste')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    Widget body = SingleChildScrollView(
        padding: const EdgeInsets.all(24), child: _form());

    if (isEditing) {
      final employeeAsync = ref.watch(employeeByIdProvider(widget.employeeId!));
      body = employeeAsync.when(
        loading: () => const Padding(
            padding: EdgeInsets.all(40),
            child: Center(child: CircularProgressIndicator())),
        error: (e, st) => Padding(
            padding: const EdgeInsets.all(24), child: Text('Erreur : $e')),
        data: (employee) {
          if (employee == null)
            return const Padding(
                padding: EdgeInsets.all(24),
                child: Text('Employé introuvable.'));
          if (!_loadedInitialValues) {
            _nameController.text = employee.fullName;
            _emailController.text = employee.email;
            _positionController.text = employee.position;
            _loadedInitialValues = true;
          }
          return SingleChildScrollView(
              padding: const EdgeInsets.all(24), child: _form());
        },
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ModalHeader(
          icon: Icons.person_add_alt_1_rounded,
          title: isEditing ? "Modifier l'employé" : 'Nouvel employé',
          subtitle: isEditing
              ? 'Mettez à jour ses informations'
              : 'Ajoutez un membre à votre entreprise',
        ),
        Flexible(child: body),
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
                  label: isEditing ? 'Enregistrer' : "Ajouter l'employé",
                  isLoading: ref.watch(employeeControllerProvider).isLoading,
                  onPressed: _submit,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
