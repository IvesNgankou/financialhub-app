import 'package:financialhub/features/auth/controllers/auth_controller.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/constants.dart';
import '../../../app/theme.dart';
import '../../../core/utils/app_toast.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../core/widgets/fade_slide_in.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../models/user_role.dart';
import '../providers/auth_provider.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key, this.initialEmail});

  /// Email pré-rempli, transmis via le paramètre `?email=` de l'URL
  /// (utilisé par le site vitrine FinancialHub lors de la redirection).
  final String? initialEmail;

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void initState() {
    super.initState();
    if (widget.initialEmail != null && widget.initialEmail!.isNotEmpty) {
      _emailController.text = widget.initialEmail!;
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      AppToast.error(context, 'Champs incomplets',
          'Veuillez remplir tous les champs pour continuer.');
      return;
    }
    await ref.read(authControllerProvider.notifier).login(
          email: _emailController.text,
          password: _passwordController.text,
        );
    final state = ref.read(authControllerProvider);
    if (!mounted || state.user == null) return;
    switch (state.user!.role) {
      case UserRole.superAdmin:
        context.go(
            '/super-admin/dashboard'); // redirigé automatiquement vers le changement de mdp si nécessaire
      case UserRole.admin:
        context.go('/ceo/dashboard');
      case UserRole.employee:
        context.go('/employee/dashboard');
    }
  }

  Future<void> _loginWithGoogle() async {
    // TODO: brancher la connexion Google (voir fichier 16 mock ou 14 Supabase)
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);

    ref.listen(authControllerProvider, (previous, next) {
      if (next.errorMessage != null) {
        AppToast.error(context, 'Identifiants incorrects',
            'Vérifiez votre email et votre mot de passe.');
        _emailController.clear();
        _passwordController.clear();
      }
    });

    // Le mode sombre ne doit pas affecter les écrans d'authentification.
    return Theme(
      data: AppTheme.light(),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 900;
            final form = _buildForm(authState);
            if (!isWide) {
              return SafeArea(
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 440),
                        child: form),
                  ),
                ),
              );
            }
            return Row(
              children: [
                Expanded(
                    flex: 5,
                    child: _buildBrandingPanel(Theme.of(context).colorScheme)),
                Expanded(
                  flex: 4,
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 56, vertical: 48),
                      child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 420),
                          child: form),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildBrandingPanel(ColorScheme scheme) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset('assets/images/bank_login_bg.png',
            fit: BoxFit.cover,
            errorBuilder: (c, e, s) => Container(color: scheme.primary)),
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                scheme.primary.withOpacity(0.70),
                Color.alphaBlend(Colors.black.withOpacity(0.35), scheme.primary)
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
              FadeSlideIn(
                child: Row(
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
                    Text(AppConstants.appName,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
              const SizedBox(height: 56),
              const FadeSlideIn(
                delay: Duration(milliseconds: 100),
                child: Text('Bienvenue !',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 40,
                        fontWeight: FontWeight.bold)),
              ),
              const SizedBox(height: 16),
              FadeSlideIn(
                delay: const Duration(milliseconds: 180),
                child: Text(
                  'Connectez-vous pour accéder à votre tableau de bord et gérer efficacement les dépenses de votre entreprise.',
                  style: TextStyle(
                      color: Colors.white.withOpacity(0.88),
                      fontSize: 15.5,
                      height: 1.55),
                ),
              ),
              const Spacer(),
              FadeSlideIn(
                delay: const Duration(milliseconds: 260),
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.white.withOpacity(0.18)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Propulsé par',
                          style: TextStyle(
                              color: Colors.white.withOpacity(0.75),
                              fontSize: 13)),
                      const SizedBox(height: 4),
                      const Text('FinancialHub™',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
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
            child: Text('Connexion',
                style: Theme.of(context)
                    .textTheme
                    .headlineMedium
                    ?.copyWith(fontWeight: FontWeight.bold, fontSize: 30)),
          ),
          const SizedBox(height: 6),
          FadeSlideIn(
              delay: const Duration(milliseconds: 60),
              child: Text('Accédez à votre espace',
                  style: TextStyle(color: scheme.outline))),
          const SizedBox(height: 32),
          FadeSlideIn(
            delay: const Duration(milliseconds: 120),
            child: CustomTextField(
              label: 'Email',
              hint: 'Votre adresse email',
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              prefixIcon: Icons.mail_outline_rounded,
              validator: Validators.email,
            ),
          ),
          const SizedBox(height: 18),
          FadeSlideIn(
            delay: const Duration(milliseconds: 180),
            child: CustomTextField(
              label: 'Mot de passe',
              hint: '••••••••',
              controller: _passwordController,
              obscureText: _obscurePassword,
              prefixIcon: Icons.lock_outline_rounded,
              validator: (v) => Validators.password(v, minLength: 6),
              onSubmitted: (_) => _submit(),
              suffixIcon: IconButton(
                icon: Icon(_obscurePassword
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined),
                onPressed: () =>
                    setState(() => _obscurePassword = !_obscurePassword),
              ),
            ),
          ),
          const SizedBox(height: 28),
          FadeSlideIn(
            delay: const Duration(milliseconds: 240),
            child: PrimaryButton(
                label: 'Se connecter',
                isLoading: authState.isLoading,
                onPressed: _submit,
                width: double.infinity),
          ),
          const SizedBox(height: 20),
          FadeSlideIn(
            delay: const Duration(milliseconds: 260),
            child: Row(
              children: [
                Expanded(child: Divider(color: scheme.outlineVariant)),
                Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text('ou', style: TextStyle(color: scheme.outline))),
                Expanded(child: Divider(color: scheme.outlineVariant)),
              ],
            ),
          ),
          const SizedBox(height: 20),
          FadeSlideIn(
            delay: const Duration(milliseconds: 300),
            child: OutlinedButton.icon(
              onPressed: _loginWithGoogle,
              icon: Image.asset('assets/images/google_logo.png',
                  height: 52,
                  width: 52,
                  errorBuilder: (c, e, s) =>
                      const Icon(Icons.g_mobiledata_rounded, size: 22)),
              label: const Text('Se connecter avec Google'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(double.infinity, 52),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
                side: BorderSide(color: scheme.outlineVariant),
                foregroundColor: scheme.onSurface,
              ),
            ),
          ),
          const SizedBox(height: 28),
          FadeSlideIn(
            delay: const Duration(milliseconds: 340),
            child: Center(
              child: RichText(
                text: TextSpan(
                  style: TextStyle(color: scheme.outline, fontSize: 14),
                  children: [
                    const TextSpan(text: "Pas encore de compte ? "),
                    TextSpan(
                      text: 'Créer un compte',
                      style: TextStyle(
                          color: scheme.primary, fontWeight: FontWeight.w600),
                      recognizer: TapGestureRecognizer()
                        ..onTap = () => context.push('/register'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
