import 'package:financialhub/features/auth/controllers/auth_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/colors.dart';
import '../../../app/constants.dart';
import '../../../app/theme.dart';
import '../../../core/utils/app_toast.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../core/widgets/fade_slide_in.dart';
import '../../../core/widgets/password_strength_indicator.dart';
import '../providers/auth_provider.dart';

class ForcePasswordChangeScreen extends ConsumerStatefulWidget {
  const ForcePasswordChangeScreen({super.key});

  @override
  ConsumerState<ForcePasswordChangeScreen> createState() =>
      _ForcePasswordChangeScreenState();
}

class _ForcePasswordChangeScreenState
    extends ConsumerState<ForcePasswordChangeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _obscure1 = true;
  bool _obscure2 = true;

  @override
  void initState() {
    super.initState();
    _emailController.text = ref.read(authControllerProvider).user?.email ?? '';
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      AppToast.error(context, 'Champs incomplets',
          'Veuillez remplir tous les champs pour continuer.');
      return;
    }
    final success =
        await ref.read(authControllerProvider.notifier).completeFirstLogin(
              newEmail: _emailController.text.trim(),
              newPassword: _passwordController.text,
            );
    if (!mounted) return;
    if (success) {
      AppToast.success(
          context, 'Compte sécurisé', 'Vos nouveaux identifiants sont actifs.');
      context.go('/super-admin/dashboard');
    } else {
      AppToast.error(
          context, 'Erreur', ref.read(authControllerProvider).errorMessage);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);

    return Theme(
      data: AppTheme.light(),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: PopScope(
          canPop: false,
          child: LayoutBuilder(builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 900;
            final form = _buildForm(authState);
            if (!isWide) {
              return SafeArea(
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 460),
                        child: form),
                  ),
                ),
              );
            }
            return Row(
              children: [
                Expanded(flex: 5, child: _buildBrandingPanel()),
                Expanded(
                  flex: 4,
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 56, vertical: 48),
                      child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 440),
                          child: form),
                    ),
                  ),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }

  Widget _buildBrandingPanel() {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset('assets/images/bank_login_bg.png',
            fit: BoxFit.cover,
            errorBuilder: (c, e, s) => Container(color: AppColors.primary)),
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppColors.primary.withOpacity(0.78),
                Color.alphaBlend(
                    Colors.black.withOpacity(0.4), AppColors.primary)
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(56),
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
                        color: AppColors.primary, size: 26),
                  ),
                  const SizedBox(width: 12),
                  Text(AppConstants.appName,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold)),
                ],
              ),
              const SizedBox(height: 40),
              const Text('CONFIGURATION SÉCURISÉE',
                  style: TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2)),
              const SizedBox(height: 10),
              const Text('Sécurisez votre\ncompte administrateur',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                      height: 1.2)),
              const SizedBox(height: 16),
              Text(
                'Ce compte donne accès à toute la plateforme. Choisissez des identifiants qui vous appartiennent en propre avant de continuer.',
                style: TextStyle(
                    color: Colors.white.withOpacity(0.85),
                    fontSize: 14.5,
                    height: 1.5),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildForm(AuthState authState) {
    final scheme = Theme.of(context).colorScheme;
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          FadeSlideIn(
            child: Text('CONFIGURATION REQUISE',
                style: TextStyle(
                    color: scheme.primary,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    letterSpacing: 1.2)),
          ),
          const SizedBox(height: 10),
          FadeSlideIn(
            delay: const Duration(milliseconds: 40),
            child: Text('Sécurisez votre compte',
                style: Theme.of(context)
                    .textTheme
                    .headlineMedium
                    ?.copyWith(fontWeight: FontWeight.bold)),
          ),
          const SizedBox(height: 6),
          FadeSlideIn(
            delay: const Duration(milliseconds: 80),
            child: Text(
                'Changez vos identifiants par défaut avant de continuer',
                style: TextStyle(color: scheme.outline)),
          ),
          const SizedBox(height: 22),
          FadeSlideIn(
            delay: const Duration(milliseconds: 120),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.warning.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: const Border(
                    left: BorderSide(color: AppColors.warning, width: 4)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.shield_outlined,
                      color: AppColors.warning, size: 20),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Changement obligatoire',
                            style: TextStyle(
                                color: AppColors.warning,
                                fontWeight: FontWeight.bold,
                                fontSize: 13)),
                        SizedBox(height: 2),
                        Text(
                            'Pour des raisons de sécurité, vous devez configurer vos propres identifiants.',
                            style: TextStyle(
                                color: AppColors.warning,
                                fontSize: 12,
                                height: 1.4)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          FadeSlideIn(
            delay: const Duration(milliseconds: 160),
            child: CustomTextField(
              label: 'Nouvel identifiant (email)',
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              prefixIcon: Icons.mail_outline_rounded,
              validator: Validators.email,
            ),
          ),
          const SizedBox(height: 18),
          FadeSlideIn(
            delay: const Duration(milliseconds: 200),
            child: CustomTextField(
              label: 'Nouveau mot de passe',
              hint: '••••••••',
              controller: _passwordController,
              obscureText: _obscure1,
              prefixIcon: Icons.lock_outline_rounded,
              validator: (v) => Validators.password(v, minLength: 6),
              onChanged: (_) => setState(() {}),
              suffixIcon: IconButton(
                icon: Icon(_obscure1
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined),
                onPressed: () => setState(() => _obscure1 = !_obscure1),
              ),
            ),
          ),
          PasswordStrengthIndicator(password: _passwordController.text),
          const SizedBox(height: 18),
          FadeSlideIn(
            delay: const Duration(milliseconds: 240),
            child: CustomTextField(
              label: 'Confirmer le mot de passe',
              hint: '••••••••',
              controller: _confirmController,
              obscureText: _obscure2,
              prefixIcon: Icons.lock_outline_rounded,
              validator: (v) => v != _passwordController.text
                  ? 'Les mots de passe ne correspondent pas'
                  : null,
              onSubmitted: (_) => _submit(),
              suffixIcon: IconButton(
                icon: Icon(_obscure2
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined),
                onPressed: () => setState(() => _obscure2 = !_obscure2),
              ),
            ),
          ),
          const SizedBox(height: 26),
          FadeSlideIn(
            delay: const Duration(milliseconds: 280),
            child: SizedBox(
              height: 52,
              width: double.infinity,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                      colors: [Color(0xFFF59E0B), Color(0xFFFB923C)]),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: authState.isLoading ? null : _submit,
                    child: Center(
                      child: authState.isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2.4, color: Colors.white))
                          : const Text('Confirmer et continuer',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15)),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          FadeSlideIn(
            delay: const Duration(milliseconds: 300),
            child: Center(
              child: Text(
                'Ces identifiants seront utilisés pour toutes vos prochaines connexions',
                style: TextStyle(color: scheme.outline, fontSize: 11.5),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
