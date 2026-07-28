import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/app_toast.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/app_drawer.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../core/widgets/document_upload_field.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/secondary_button.dart';
import '../../../core/widgets/step_header.dart';
import '../providers/company_provider.dart';

Future<void> showCompanyFormModal(BuildContext context, {String? companyId}) {
  return showAppDrawer(context,
      width: 520, builder: (context) => CompanyForm(companyId: companyId));
}

class CompanyForm extends ConsumerStatefulWidget {
  final String? companyId;
  const CompanyForm({super.key, this.companyId});

  @override
  ConsumerState<CompanyForm> createState() => _CompanyFormState();
}

class _CompanyFormState extends ConsumerState<CompanyForm> {
  int _step = 0;
  final _step1Key = GlobalKey<FormState>();
  final _step2Key = GlobalKey<FormState>();
  final _editKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _identifierController = TextEditingController();
  final _locationController = TextEditingController();
  final _adminIdController = TextEditingController();
  final _rccmController = TextEditingController();
  final _niuController = TextEditingController();
  String? _legalForm;
  String? _sector;
  Uint8List? _cniFrontBytes;
  Uint8List? _cniBackBytes;
  Uint8List? _ownerPhotoBytes;
  bool _isSubmitting = false;
  bool _loadedInitialValues = false;

  static const _stepTitles = ['Général', 'Légal', 'Documents'];
  static const _legalForms = [
    'SARL',
    'SARL Unipersonnelle',
    'SA',
    'Entreprise Individuelle',
    'GIE',
    'Coopérative',
    'Autre'
  ];
  static const _sectors = [
    'Commerce',
    'Services',
    'Industrie',
    'Agriculture',
    'Technologie',
    'Santé',
    'Éducation',
    'BTP',
    'Transport',
    'Autre'
  ];

  bool get isEditing => widget.companyId != null;

  @override
  void dispose() {
    _nameController.dispose();
    _identifierController.dispose();
    _locationController.dispose();
    _adminIdController.dispose();
    _rccmController.dispose();
    _niuController.dispose();
    super.dispose();
  }

  void _goNext() {
    final valid = switch (_step) {
      0 => _step1Key.currentState!.validate(),
      1 => _step2Key.currentState!.validate(),
      _ => true,
    };
    if (!valid) {
      AppToast.error(context, 'Champs incomplets',
          'Veuillez remplir tous les champs pour continuer.');
      return;
    }
    if (_step < 2) {
      setState(() => _step++);
    } else {
      _submitCreate();
    }
  }

  void _goBack() => setState(() => _step = (_step - 1).clamp(0, 2));

  Future<void> _submitCreate() async {
    setState(() => _isSubmitting = true);
    final success =
        await ref.read(companyControllerProvider.notifier).createCompany(
              name: _nameController.text.trim(),
              identifier: _identifierController.text.trim(),
              location: _locationController.text.trim(),
              adminId: _adminIdController.text.trim(),
              rccm: _rccmController.text.trim(),
              niu: _niuController.text.trim(),
              legalForm: _legalForm,
              sector: _sector,
              cniFrontBytes: _cniFrontBytes,
              cniBackBytes: _cniBackBytes,
              ownerPhotoBytes: _ownerPhotoBytes,
            );
    setState(() => _isSubmitting = false);
    if (!mounted) return;
    if (success) {
      AppToast.success(context, 'Entreprise créée');
      Navigator.of(context).pop();
    } else {
      AppToast.error(
          context, 'Erreur', ref.read(companyControllerProvider).errorMessage);
    }
  }

  Future<void> _submitEdit() async {
    if (!_editKey.currentState!.validate()) {
      AppToast.error(context, 'Champs incomplets',
          'Veuillez remplir tous les champs pour continuer.');
      return;
    }
    final current =
        await ref.read(companyByIdProvider(widget.companyId!).future);
    if (current == null) return;
    final success =
        await ref.read(companyControllerProvider.notifier).updateCompany(
              current.copyWith(
                name: _nameController.text.trim(),
                location: _locationController.text.trim(),
                rccm: _rccmController.text.trim(),
                niu: _niuController.text.trim(),
                legalForm: _legalForm,
                sector: _sector,
              ),
            );
    if (!mounted) return;
    if (success) {
      AppToast.success(context, 'Entreprise modifiée');
      Navigator.of(context).pop();
    } else {
      AppToast.error(
          context, 'Erreur', ref.read(companyControllerProvider).errorMessage);
    }
  }

  Widget _stepOne() {
    return Form(
      key: _step1Key,
      child: Column(
        key: const ValueKey(0),
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          CustomTextField(
              label: "Nom de l'entreprise",
              controller: _nameController,
              prefixIcon: Icons.apartment_rounded,
              validator: (v) => Validators.required(v, field: 'Le nom')),
          const SizedBox(height: 16),
          CustomTextField(
              label: "Identifiant de l'entreprise",
              hint: 'ENT_Yaounde',
              controller: _identifierController,
              prefixIcon: Icons.badge_outlined,
              validator: (v) => Validators.required(v, field: "L'identifiant")),
          const SizedBox(height: 16),
          CustomTextField(
              label: 'Localisation',
              controller: _locationController,
              prefixIcon: Icons.location_on_outlined),
          const SizedBox(height: 16),
          CustomTextField(
              label: 'ID du CEO (utilisateur admin)',
              hint: 'Ex : u-ceo-2',
              controller: _adminIdController,
              prefixIcon: Icons.person_outline_rounded,
              onSubmitted: (_) => _goNext(),
              validator: (v) =>
                  Validators.required(v, field: "L'identifiant du CEO")),
        ],
      ),
    );
  }

  Widget _stepTwo() {
    return Form(
      key: _step2Key,
      child: Column(
        key: const ValueKey(1),
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          CustomTextField(
              label: 'Numéro RCCM',
              controller: _rccmController,
              prefixIcon: Icons.numbers_rounded,
              validator: (v) => Validators.required(v, field: 'Le RCCM')),
          const SizedBox(height: 16),
          CustomTextField(
              label: "Numéro d'Identifiant Unique (NIU)",
              controller: _niuController,
              prefixIcon: Icons.fingerprint_rounded,
              onSubmitted: (_) => _goNext(),
              validator: (v) => Validators.required(v, field: 'Le NIU')),
          const SizedBox(height: 16),
          Text('Forme juridique',
              style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
              initialValue: _legalForm,
              hint: const Text('Sélectionner...'),
              items: _legalForms
                  .map((f) => DropdownMenuItem(value: f, child: Text(f)))
                  .toList(),
              onChanged: (v) => setState(() => _legalForm = v),
              validator: (v) => v == null ? 'Champ requis' : null),
          const SizedBox(height: 16),
          Text("Secteur d'activité",
              style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
              initialValue: _sector,
              hint: const Text('Sélectionner...'),
              items: _sectors
                  .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                  .toList(),
              onChanged: (v) => setState(() => _sector = v),
              validator: (v) => v == null ? 'Champ requis' : null),
        ],
      ),
    );
  }

  Widget _stepThree() {
    return Column(
      key: const ValueKey(2),
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        DocumentUploadField(
          label: 'CNI recto',
          hint: 'JPG, PNG',
          icon: Icons.badge_outlined,
          onChanged: (f) async {
            if (f == null) {
              setState(() => _cniFrontBytes = null);
              return;
            }
            final bytes = await f.readAsBytes();
            setState(() => _cniFrontBytes = bytes);
          },
        ),
        const SizedBox(height: 16),
        DocumentUploadField(
          label: 'CNI verso',
          hint: 'JPG, PNG',
          icon: Icons.badge_outlined,
          onChanged: (f) async {
            if (f == null) {
              setState(() => _cniBackBytes = null);
              return;
            }
            final bytes = await f.readAsBytes();
            setState(() => _cniBackBytes = bytes);
          },
        ),
        const SizedBox(height: 16),
        DocumentUploadField(
          label: 'Photo du responsable',
          hint: 'Portrait récent',
          icon: Icons.person_rounded,
          onChanged: (f) async {
            if (f == null) {
              setState(() => _ownerPhotoBytes = null);
              return;
            }
            final bytes = await f.readAsBytes();
            setState(() => _ownerPhotoBytes = bytes);
          },
        ),
      ],
    );
  }

  Widget _editForm(String identifier) {
    return Form(
      key: _editKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          CustomTextField(
              label: 'Identifiant (non modifiable)',
              controller: TextEditingController(text: identifier),
              enabled: false,
              prefixIcon: Icons.badge_outlined),
          const SizedBox(height: 16),
          CustomTextField(
              label: "Nom de l'entreprise",
              controller: _nameController,
              prefixIcon: Icons.apartment_rounded,
              validator: (v) => Validators.required(v, field: 'Le nom')),
          const SizedBox(height: 16),
          CustomTextField(
              label: 'Localisation',
              controller: _locationController,
              prefixIcon: Icons.location_on_outlined),
          const SizedBox(height: 16),
          CustomTextField(
              label: 'Numéro RCCM',
              controller: _rccmController,
              prefixIcon: Icons.numbers_rounded),
          const SizedBox(height: 16),
          CustomTextField(
              label: "Numéro d'Identifiant Unique (NIU)",
              controller: _niuController,
              prefixIcon: Icons.fingerprint_rounded),
          const SizedBox(height: 16),
          Text('Forme juridique',
              style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
              initialValue: _legalForm,
              hint: const Text('Sélectionner...'),
              items: _legalForms
                  .map((f) => DropdownMenuItem(value: f, child: Text(f)))
                  .toList(),
              onChanged: (v) => setState(() => _legalForm = v)),
          const SizedBox(height: 16),
          Text("Secteur d'activité",
              style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
              initialValue: _sector,
              hint: const Text('Sélectionner...'),
              items: _sectors
                  .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                  .toList(),
              onChanged: (v) => setState(() => _sector = v)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isEditing) {
      final companyAsync = ref.watch(companyByIdProvider(widget.companyId!));
      return Column(
        children: [
          const AppDrawerHeader(
              icon: Icons.apartment_rounded, title: "Modifier l'entreprise"),
          Expanded(
            child: companyAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, st) => Center(child: Text('Erreur : $e')),
              data: (company) {
                if (company == null)
                  return const Center(child: Text('Entreprise introuvable.'));
                if (!_loadedInitialValues) {
                  _nameController.text = company.name;
                  _locationController.text = company.location ?? '';
                  _rccmController.text = company.rccm ?? '';
                  _niuController.text = company.niu ?? '';
                  _legalForm = company.legalForm;
                  _sector = company.sector;
                  _loadedInitialValues = true;
                }
                return SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: _editForm(company.identifier));
              },
            ),
          ),
          AppDrawerFooter(
            cancelButton: TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Annuler')),
            actionButton: PrimaryButton(
                label: 'Enregistrer',
                isLoading: ref.watch(companyControllerProvider).isLoading,
                onPressed: _submitEdit),
          ),
        ],
      );
    }

    return Column(
      children: [
        const AppDrawerHeader(
            icon: Icons.apartment_rounded,
            title: 'Nouvelle entreprise',
            subtitle: 'Enregistrez une entreprise vérifiée'),
        Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 4),
            child: StepHeader(currentStep: _step, titles: _stepTitles)),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              child: switch (_step) {
                0 => _stepOne(),
                1 => _stepTwo(),
                _ => _stepThree()
              },
            ),
          ),
        ),
        AppDrawerFooter(
          cancelButton: _step > 0
              ? SecondaryButton(
                  label: 'Précédent',
                  icon: Icons.arrow_back_rounded,
                  onPressed: _goBack)
              : TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Annuler')),
          actionButton: PrimaryButton(
            label: _step < 2 ? 'Suivant' : "Créer l'entreprise",
            icon: _step < 2 ? Icons.arrow_forward_rounded : Icons.check_rounded,
            isLoading: _isSubmitting,
            onPressed: _goNext,
          ),
        ),
      ],
    );
  }
}
