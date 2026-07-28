import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'dart:typed_data';
import 'package:image_picker/image_picker.dart';

import '../../../app/constants.dart';
import '../../../core/widgets/phone_field.dart';
import '../../../app/theme.dart';
import '../../../core/utils/app_toast.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../core/widgets/document_upload_field.dart';
import '../../../core/widgets/fade_slide_in.dart';
import '../../../core/widgets/password_strength_indicator.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../models/company_verification_request.dart';
import '../../verification/providers/verification_provider.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key, this.initialEmail, this.initialCompanyName});

  /// Valeurs pré-remplies transmises via les paramètres `?email=` et
  /// `?entreprise=` de l'URL (utilisé par le site vitrine FinancialHub
  /// lors de la redirection depuis le parcours "Je suis une entreprise").
  final String? initialEmail;
  final String? initialCompanyName;

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  int _step = 0; // 0, 1, 2, 3

  // Étape 1 : compte & entreprise
  final _step1FormKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _companyNameController = TextEditingController();
  final _companyIdController = TextEditingController();
  final _locationController = TextEditingController();
  bool _obscurePassword = true;
  bool _obscureConfirm = true;

  // Étape 2 : administrateur
  final _step2FormKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _positionController = TextEditingController();

  // Étape 3 : informations légales
  final _step3FormKey = GlobalKey<FormState>();
  final _rccmController = TextEditingController();
  final _niuController = TextEditingController();
  String? _legalForm;
  String? _sector;

  // Étape 4 : documents & activation
  XFile? _cniFront;
  XFile? _cniBack;
  XFile? _ownerPhoto;
  Uint8List? _cniFrontBytes;
  Uint8List? _cniBackBytes;
  Uint8List? _ownerPhotoBytes;
  bool _acceptTerms = false;
  bool _isSubmitting = false;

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
    'Autre',
  ];

  @override
  void initState() {
    super.initState();
    if (widget.initialEmail != null && widget.initialEmail!.isNotEmpty) {
      _emailController.text = widget.initialEmail!;
    }
    if (widget.initialCompanyName != null &&
        widget.initialCompanyName!.isNotEmpty) {
      _companyNameController.text = widget.initialCompanyName!;
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _companyNameController.dispose();
    _companyIdController.dispose();
    _locationController.dispose();
    _fullNameController.dispose();
    _phoneController.dispose();
    _positionController.dispose();
    _rccmController.dispose();
    _niuController.dispose();
    super.dispose();
  }

  void _goNext() {
    final isValid = switch (_step) {
      0 => _step1FormKey.currentState!.validate(),
      1 => _step2FormKey.currentState!.validate(),
      2 => _step3FormKey.currentState!.validate(),
      _ => true,
    };
    if (!isValid) return;
    if (_step < 3) {
      setState(() => _step++);
    } else {
      _submit();
    }
  }

  void _goBack() {
    if (_step > 0) setState(() => _step--);
  }

  Future<void> _submit() async {
    if (!_acceptTerms) {
      AppToast.error(context, 'Conditions requises',
          "Veuillez accepter les conditions d'utilisation.");
      return;
    }
    final missing = <String>[
      if (_cniFront == null) 'CNI recto',
      if (_cniBack == null) 'CNI verso',
      if (_ownerPhoto == null) 'photo du responsable',
    ];
    if (missing.isNotEmpty) {
      AppToast.error(context, 'Documents manquants',
          'Merci d\'ajouter : ${missing.join(', ')}.');
      return;
    }

    setState(() => _isSubmitting = true);
    final success =
        await ref.read(verificationControllerProvider.notifier).create(
              CompanyVerificationRequest(
                id: '',
                email: _emailController.text.trim(),
                password: _passwordController.text,
                fullName: _fullNameController.text.trim(),
                phone: _phoneController.text.trim(),
                position: _positionController.text.trim(),
                companyName: _companyNameController.text.trim(),
                companyIdentifier: _companyIdController.text.trim(),
                location: _locationController.text.trim(),
                rccm: _rccmController.text.trim(),
                niu: _niuController.text.trim(),
                legalForm: _legalForm ?? '',
                sector: _sector ?? '',
                cniFrontBytes: _cniFrontBytes,
                cniBackBytes: _cniBackBytes,
                ownerPhotoBytes: _ownerPhotoBytes,
                createdAt: DateTime.now(),
              ),
            );
    setState(() => _isSubmitting = false);

    if (!mounted) return;
    if (success) {
      AppToast.success(context, 'Dossier envoyé',
          'Un administrateur va vérifier votre dossier. Vous pourrez vous connecter avec l\'email et le mot de passe choisis ici dès que votre compte sera activé.');
      context.go('/login');
    } else {
      AppToast.error(context, 'Erreur',
          ref.read(verificationControllerProvider).errorMessage);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
        data: AppTheme.light(),
        child: Scaffold(
          backgroundColor: Colors.white,
          body: LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 900;
              final form = _buildStepContent();
              if (!isWide) {
                return SafeArea(
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(24),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 460),
                        child: form,
                      ),
                    ),
                  ),
                );
              }
              return Row(
                children: [
                  Expanded(flex: 5, child: _buildStepsPanel()),
                  Expanded(
                    flex: 5,
                    child: Center(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 56, vertical: 48),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 460),
                          child: form,
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ));
  }

  Widget _buildStepsPanel() {
    final scheme = Theme.of(context).colorScheme;
    final steps = [
      ("Informations Entreprise", "Email et identification"),
      ("Informations Administrateur", "Identité du responsable"),
      ("Informations légales", "RCCM, NIU, forme juridique"),
      ("Documents & Envoi", "Pièces justificatives"),
    ];

    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(
          'assets/images/bank_login_bg.png',
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) =>
              Container(color: scheme.primary),
        ),
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                scheme.primary.withOpacity(0.70),
                Color.alphaBlend(
                    Colors.black.withOpacity(0.35), scheme.primary),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(56),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14)),
                      child: Icon(Icons.account_balance_wallet_rounded,
                          color: scheme.primary, size: 26),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      AppConstants.appName,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 40),
                const Text(
                  'Rejoignez FinancialHub',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                Text(
                  'Soumettez votre dossier entreprise. Après vérification, vous recevrez '
                  'votre clé d\'activation par email.',
                  style: TextStyle(
                      color: Colors.white.withOpacity(0.85),
                      fontSize: 14.5,
                      height: 1.5),
                ),
                const SizedBox(height: 40),
                for (var i = 0; i < steps.length; i++) ...[
                  _StepTile(
                    index: i + 1,
                    title: steps[i].$1,
                    subtitle: steps[i].$2,
                    state: i < _step
                        ? _StepState.done
                        : i == _step
                            ? _StepState.active
                            : _StepState.upcoming,
                    accentColor: scheme.primary,
                  ),
                  if (i != steps.length - 1)
                    Padding(
                      padding: const EdgeInsets.only(left: 19),
                      child: Container(
                        width: 2,
                        height: 22,
                        color: Colors.white.withOpacity(i < _step ? 0.6 : 0.25),
                      ),
                    ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStepContent() {
    return switch (_step) {
      0 => _buildStep1(),
      1 => _buildStep2(),
      2 => _buildStep3(),
      _ => _buildStep4(),
    };
  }

  Widget _buildHeader(String step) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FadeSlideIn(
          child: Text('Créer un compte',
              style: Theme.of(context)
                  .textTheme
                  .headlineMedium
                  ?.copyWith(fontWeight: FontWeight.bold, fontSize: 28)),
        ),
        const SizedBox(height: 6),
        FadeSlideIn(
            delay: const Duration(milliseconds: 60),
            child: Text(step, style: TextStyle(color: scheme.outline))),
        const SizedBox(height: 28),
      ],
    );
  }

  Widget _buildStep1() {
    return Form(
      key: _step1FormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildHeader('Étape 1 sur 4'),
          FadeSlideIn(
            delay: const Duration(milliseconds: 100),
            child: CustomTextField(
              label: 'Adresse email',
              hint: 'admin@entreprise.com',
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              prefixIcon: Icons.mail_outline_rounded,
              validator: Validators.email,
            ),
          ),
          const SizedBox(height: 16),
          FadeSlideIn(
            delay: const Duration(milliseconds: 140),
            child: CustomTextField(
              label: 'Mot de passe',
              hint: 'Minimum 8 caractères',
              controller: _passwordController,
              obscureText: _obscurePassword,
              prefixIcon: Icons.lock_outline_rounded,
              validator: (v) => Validators.password(v, minLength: 8),
              onChanged: (_) => setState(() {}),
              suffixIcon: IconButton(
                icon: Icon(_obscurePassword
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined),
                onPressed: () =>
                    setState(() => _obscurePassword = !_obscurePassword),
              ),
            ),
          ),
          PasswordStrengthIndicator(password: _passwordController.text),
          const SizedBox(height: 16),
          FadeSlideIn(
            delay: const Duration(milliseconds: 180),
            child: CustomTextField(
              label: 'Confirmer le mot de passe',
              hint: '••••••••',
              controller: _confirmPasswordController,
              obscureText: _obscureConfirm,
              prefixIcon: Icons.lock_outline_rounded,
              validator: (v) => v != _passwordController.text
                  ? 'Les mots de passe ne correspondent pas'
                  : null,
              suffixIcon: IconButton(
                icon: Icon(_obscureConfirm
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined),
                onPressed: () =>
                    setState(() => _obscureConfirm = !_obscureConfirm),
              ),
            ),
          ),
          const SizedBox(height: 16),
          FadeSlideIn(
            delay: const Duration(milliseconds: 220),
            child: CustomTextField(
              label: "Nom de l'entreprise",
              hint: 'Entreprise SARL',
              controller: _companyNameController,
              prefixIcon: Icons.apartment_rounded,
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Champ requis' : null,
            ),
          ),
          const SizedBox(height: 16),
          FadeSlideIn(
            delay: const Duration(milliseconds: 260),
            child: CustomTextField(
              label: "Identifiant de l'entreprise",
              hint: 'ENT_Yaounde',
              controller: _companyIdController,
              prefixIcon: Icons.badge_outlined,
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Champ requis' : null,
            ),
          ),
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.only(left: 4),
            child: Text('Ex : ENT_Yaounde, ENT_Douala, etc.',
                style: TextStyle(
                    fontSize: 12,
                    color: Theme.of(context).colorScheme.outline)),
          ),
          const SizedBox(height: 16),
          FadeSlideIn(
            delay: const Duration(milliseconds: 300),
            child: CustomTextField(
              label: 'Localisation',
              onSubmitted: (_) => _goNext(),
              hint: 'Yaoundé, Cameroun',
              controller: _locationController,
              prefixIcon: Icons.location_on_outlined,
            ),
          ),
          const SizedBox(height: 28),
          FadeSlideIn(
            delay: const Duration(milliseconds: 340),
            child: PrimaryButton(
                label: 'Suivant',
                icon: Icons.arrow_forward_rounded,
                onPressed: _goNext,
                width: double.infinity),
          ),
          const SizedBox(height: 20),
          _loginLink(),
        ],
      ),
    );
  }

  Widget _buildStep2() {
    return Form(
      key: _step2FormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildHeader('Étape 2 sur 4'),
          FadeSlideIn(
            child: CustomTextField(
              label: 'Nom complet',
              hint: 'Takam Alan',
              controller: _fullNameController,
              prefixIcon: Icons.person_outline_rounded,
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Champ requis' : null,
            ),
          ),
          const SizedBox(height: 16),
          FadeSlideIn(
            delay: const Duration(milliseconds: 60),
            child: PhoneField(label: 'Téléphone', controller: _phoneController),
          ),
          const SizedBox(height: 16),
          FadeSlideIn(
            delay: const Duration(milliseconds: 100),
            child: CustomTextField(
              label: 'Fonction',
              onSubmitted: (_) => _goNext(),
              hint: 'Directeur Général, RH, ...',
              controller: _positionController,
              prefixIcon: Icons.work_outline_rounded,
            ),
          ),
          const SizedBox(height: 28),
          FadeSlideIn(
            delay: const Duration(milliseconds: 140),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _goBack,
                    icon: const Icon(Icons.arrow_back_rounded),
                    label: const Text('Retour'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  flex: 2,
                  child: PrimaryButton(
                      label: 'Suivant',
                      icon: Icons.arrow_forward_rounded,
                      onPressed: _goNext,
                      width: double.infinity),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          _loginLink(),
        ],
      ),
    );
  }

  Widget _buildStep3() {
    return Form(
      key: _step3FormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildHeader('Étape 3 sur 4'),
          FadeSlideIn(
            child: CustomTextField(
              label: 'Numéro RCCM',
              hint: 'RC/YAO/2024/A/1234',
              controller: _rccmController,
              prefixIcon: Icons.numbers_rounded,
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Champ requis' : null,
            ),
          ),
          const SizedBox(height: 16),
          FadeSlideIn(
            delay: const Duration(milliseconds: 60),
            child: CustomTextField(
              label: "Numéro d'Identifiant Unique (NIU)",
              onSubmitted: (_) => _goNext(),
              hint: 'M012345678901X',
              controller: _niuController,
              prefixIcon: Icons.fingerprint_rounded,
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Champ requis' : null,
            ),
          ),
          const SizedBox(height: 16),
          FadeSlideIn(
            delay: const Duration(milliseconds: 100),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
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
                  validator: (v) => v == null ? 'Champ requis' : null,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          FadeSlideIn(
            delay: const Duration(milliseconds: 140),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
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
                  validator: (v) => v == null ? 'Champ requis' : null,
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          FadeSlideIn(
            delay: const Duration(milliseconds: 180),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _goBack,
                    icon: const Icon(Icons.arrow_back_rounded),
                    label: const Text('Retour'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  flex: 2,
                  child: PrimaryButton(
                      label: 'Suivant',
                      icon: Icons.arrow_forward_rounded,
                      onPressed: _goNext,
                      width: double.infinity),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          _loginLink(),
        ],
      ),
    );
  }

  Widget _buildStep4() {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildHeader('Étape 4 sur 4'),
        FadeSlideIn(
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: scheme.primaryContainer.withOpacity(0.3),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline_rounded,
                    size: 18, color: scheme.primary),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text(
                    "Ces documents servent uniquement à vérifier votre entreprise avant la validation de votre compte.",
                    style: TextStyle(fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
        FadeSlideIn(
          delay: const Duration(milliseconds: 60),
          child: DocumentUploadField(
            label: 'CNI recto',
            hint: 'JPG, PNG — max 5 Mo',
            icon: Icons.badge_outlined,
            onChanged: (f) async {
              _cniFront = f;
              _cniFrontBytes = f != null ? await f.readAsBytes() : null;
              setState(() {});
            },
          ),
        ),
        const SizedBox(height: 16),
        FadeSlideIn(
          delay: const Duration(milliseconds: 100),
          child: DocumentUploadField(
            label: 'CNI verso',
            hint: 'JPG, PNG — max 5 Mo',
            icon: Icons.badge_outlined,
            onChanged: (f) async {
              _cniBack = f;
              _cniBackBytes = f != null ? await f.readAsBytes() : null;
              setState(() {});
            },
          ),
        ),
        const SizedBox(height: 16),
        FadeSlideIn(
          delay: const Duration(milliseconds: 140),
          child: DocumentUploadField(
            label: 'Photo du responsable',
            hint: 'JPG, PNG — max 5 Mo',
            icon: Icons.badge_outlined,
            onChanged: (f) async {
              _ownerPhoto = f;
              _ownerPhotoBytes = f != null ? await f.readAsBytes() : null;
              setState(() {});
            },
          ),
        ),
        const SizedBox(height: 18),
        FadeSlideIn(
          delay: const Duration(milliseconds: 180),
          child: CheckboxListTile(
            value: _acceptTerms,
            onChanged: (v) => setState(() => _acceptTerms = v ?? false),
            controlAffinity: ListTileControlAffinity.leading,
            contentPadding: EdgeInsets.zero,
            title: const Text(
              "J'accepte les conditions d'utilisation et la politique de confidentialité.",
              style: TextStyle(fontSize: 13.5),
            ),
          ),
        ),
        const SizedBox(height: 20),
        FadeSlideIn(
          delay: const Duration(milliseconds: 220),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _goBack,
                  icon: const Icon(Icons.arrow_back_rounded),
                  label: const Text('Retour'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                flex: 2,
                child: PrimaryButton(
                  label: "Soumettre ma demande",
                  icon: Icons.send_rounded,
                  isLoading: _isSubmitting,
                  onPressed: _goNext,
                  width: double.infinity,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        _loginLink(),
      ],
    );
  }

  Widget _loginLink() {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: RichText(
        text: TextSpan(
          style: TextStyle(color: scheme.outline, fontSize: 14),
          children: [
            const TextSpan(text: 'Vous avez déjà un compte ? '),
            TextSpan(
              text: 'Se connecter',
              style:
                  TextStyle(color: scheme.primary, fontWeight: FontWeight.w600),
              recognizer: TapGestureRecognizer()
                ..onTap = () => context.go('/login'),
            ),
          ],
        ),
      ),
    );
  }
}

enum _StepState { done, active, upcoming }

class _StepTile extends StatelessWidget {
  const _StepTile({
    required this.index,
    required this.title,
    required this.subtitle,
    required this.state,
    required this.accentColor,
  });

  final int index;
  final String title;
  final String subtitle;
  final _StepState state;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final isDone = state == _StepState.done;
    final isActive = state == _StepState.active;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 38,
          height: 38,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isActive || isDone ? Colors.white : Colors.transparent,
            border: Border.all(
                color: Colors.white.withOpacity(isActive || isDone ? 1 : 0.4),
                width: 1.5),
          ),
          child: isDone
              ? Icon(Icons.check_rounded, color: accentColor, size: 20)
              : Text(
                  '$index',
                  style: TextStyle(
                    color:
                        isActive ? accentColor : Colors.white.withOpacity(0.6),
                    fontWeight: FontWeight.bold,
                  ),
                ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color:
                        Colors.white.withOpacity(isActive || isDone ? 1 : 0.55),
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                      color: Colors.white.withOpacity(isActive ? 0.8 : 0.45),
                      fontSize: 12.5),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
