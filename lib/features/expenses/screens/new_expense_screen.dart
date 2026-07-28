import 'dart:convert';
import 'dart:typed_data';

import 'package:financialhub/core/widgets/blurred_modal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../app/constants.dart';
import '../../../core/utils/app_toast.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/app_drawer.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../core/widgets/primary_button.dart';
import '../../auth/providers/auth_provider.dart';
import '../providers/expense_provider.dart';

Future<void> showNewExpenseModal(BuildContext context) {
  return showAppDrawer(context, builder: (context) => const NewExpenseForm());
}

class NewExpenseForm extends ConsumerStatefulWidget {
  const NewExpenseForm({super.key});

  @override
  ConsumerState<NewExpenseForm> createState() => _NewExpenseFormState();
}

class _NewExpenseFormState extends ConsumerState<NewExpenseForm> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _amountController = TextEditingController();
  String _category = AppConstants.defaultCategories.first;
  DateTime _date = DateTime.now();
  Uint8List? _receiptBytes;
  bool _pickingReceipt = false;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _pickReceiptFrom(ImageSource source) async {
    try {
      final picker = ImagePicker();
      final file = await picker.pickImage(
        source: source,
        imageQuality: 70,
        maxWidth: 1600,
      );
      if (file == null) return;

      setState(() => _pickingReceipt = true);
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      setState(() {
        _receiptBytes = bytes;
        _pickingReceipt = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _pickingReceipt = false);
      AppToast.error(context, 'Erreur',
          "Impossible de récupérer la photo du reçu.");
    }
  }

  Future<void> _showReceiptSourceSheet() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 16, 20, 4),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text('Ajouter le reçu',
                    style: TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w600)),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('Prendre une photo'),
              onTap: () => Navigator.of(context).pop(ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Importer depuis la galerie'),
              onTap: () => Navigator.of(context).pop(ImageSource.gallery),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (source != null) await _pickReceiptFrom(source);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final user = ref.read(authControllerProvider).user;
    if (user == null) return;

    final success =
        await ref.read(expenseControllerProvider.notifier).createExpense(
              employeeId: user.id,
              employeeName: user.fullName,
              companyId: user.companyId ?? '',
              title: _titleController.text.trim(),
              description: _descriptionController.text.trim(),
              amount: double.parse(_amountController.text.replaceAll(',', '.')),
              category: _category,
              date: _date,
              receiptUrl: _receiptBytes == null
                  ? null
                  : 'data:image/jpeg;base64,${base64Encode(_receiptBytes!)}',
            );

    if (!mounted) return;
    if (success) {
      AppToast.success(context, 'Dépense envoyée',
          'Votre dépense a été soumise pour validation.');
      Navigator.of(context).pop();
    } else {
      final error = ref.read(expenseControllerProvider).errorMessage;
      AppToast.error(context, 'Erreur', error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final actionState = ref.watch(expenseControllerProvider);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const ModalHeader(
          icon: Icons.receipt_long_rounded,
          title: 'Nouvelle dépense',
          subtitle: 'Elle sera envoyée à votre CEO pour validation',
        ),
        Flexible(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  CustomTextField(
                    label: 'Titre',
                    hint: 'Ex : Campagnes publicitaires sur les réseaux sociaux.',
                    controller: _titleController,
                    validator: (v) => Validators.required(v, field: 'Le titre'),
                  ),
                  const SizedBox(height: 18),
                  CustomTextField(
                    label: 'Description',
                    hint: 'Détails de la dépense',
                    controller: _descriptionController,
                    maxLines: 3,
                    validator: (v) =>
                        Validators.required(v, field: 'La description'),
                  ),
                  const SizedBox(height: 18),
                  CustomTextField(
                    label: 'Montant (FCFA), ',
                    hint: 'pas d\'espaces, ni de séparateurs (0.00)',
                    controller: _amountController,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    validator: Validators.amount,
                  ),
                  const SizedBox(height: 18),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Reçu (Justificatif)',
                          style: Theme.of(context).textTheme.labelLarge),
                      const SizedBox(height: 8),
                      _ReceiptPicker(
                        bytes: _receiptBytes,
                        isLoading: _pickingReceipt,
                        onTap: _showReceiptSourceSheet,
                        onRemove: () => setState(() => _receiptBytes = null),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Catégorie',
                          style: Theme.of(context).textTheme.labelLarge),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<String>(
                        initialValue: _category,
                        items: AppConstants.defaultCategories
                            .map((c) =>
                                DropdownMenuItem(value: c, child: Text(c)))
                            .toList(),
                        onChanged: (v) =>
                            setState(() => _category = v ?? _category),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Date',
                          style: Theme.of(context).textTheme.labelLarge),
                      const SizedBox(height: 8),
                      InkWell(
                        onTap: _pickDate,
                        borderRadius: BorderRadius.circular(12),
                        child: InputDecorator(
                          decoration: const InputDecoration(),
                          child: Row(
                            children: [
                              const Icon(Icons.calendar_today_rounded,
                                  size: 18),
                              const SizedBox(width: 10),
                              Text(Formatters.date(_date)),
                            ],
                          ),
                        ),
                      ),
                    ],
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
                  label: 'Envoyer pour validation',
                  icon: Icons.send_rounded,
                  isLoading: actionState.isLoading,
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

/// Zone de sélection / aperçu de la photo du reçu.
class _ReceiptPicker extends StatelessWidget {
  final Uint8List? bytes;
  final bool isLoading;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  const _ReceiptPicker({
    required this.bytes,
    required this.isLoading,
    required this.onTap,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    if (bytes != null) {
      return Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Image.memory(
              bytes!,
              width: double.infinity,
              height: 160,
              fit: BoxFit.cover,
            ),
          ),
          Positioned(
            top: 8,
            right: 8,
            child: InkWell(
              onTap: onRemove,
              borderRadius: BorderRadius.circular(20),
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.55),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.close_rounded,
                    size: 16, color: Colors.white),
              ),
            ),
          ),
          Positioned(
            left: 8,
            bottom: 8,
            child: GestureDetector(
              onTap: onTap,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.55),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text('Changer',
                    style: TextStyle(color: Colors.white, fontSize: 12)),
              ),
            ),
          ),
        ],
      );
    }

    return InkWell(
      onTap: isLoading ? null : onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: double.infinity,
        height: 110,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: scheme.outlineVariant,
            style: BorderStyle.solid,
            width: 1.2,
          ),
          color: scheme.surfaceContainerHighest.withOpacity(0.3),
        ),
        child: isLoading
            ? const Center(
                child: SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(strokeWidth: 2.4),
                ),
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add_a_photo_outlined,
                      size: 24, color: scheme.primary),
                  const SizedBox(height: 8),
                  Text(
                    'Prendre en photo ou importer le reçu',
                    style: TextStyle(fontSize: 13, color: scheme.outline),
                  ),
                ],
              ),
      ),
    );
  }
}
