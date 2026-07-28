import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/colors.dart';
import '../../../core/utils/app_toast.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_drawer.dart';
import '../../../core/widgets/avatar.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../core/widgets/fade_slide_in.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/secondary_button.dart';
import '../../../core/widgets/sparkline.dart';
import '../../../models/user_role.dart';
import '../../auth/providers/auth_provider.dart';
import '../../dashboard/providers/dashboard_provider.dart';
import '../../dashboard/widgets/stat_card.dart';
import '../../employees/providers/employee_provider.dart';
import '../../../core/widgets/confirmation_dialog.dart';
import '../../expenses/providers/expense_provider.dart';

Future<void> showProfileDrawer(BuildContext context) {
  return showAppDrawer(context,
      width: 480, builder: (context) => const ProfilePanel());
}

class ProfilePanel extends ConsumerStatefulWidget {
  const ProfilePanel({super.key});

  @override
  ConsumerState<ProfilePanel> createState() => _ProfilePanelState();
}

class _ProfilePanelState extends ConsumerState<ProfilePanel> {
  bool _editingInfo = false;
  bool _editingSecurity = false;

  final _nameController = TextEditingController();
  final _positionController = TextEditingController();
  final _emailController = TextEditingController();
  final _newPasswordController = TextEditingController();

  List<double> _monthlyCounts(List expenses) {
    final now = DateTime.now();
    final buckets = List<double>.filled(6, 0);
    for (final e in expenses) {
      final date = e.date as DateTime;
      final monthsAgo = (now.year - date.year) * 12 + (now.month - date.month);
      if (monthsAgo >= 0 && monthsAgo < 6) buckets[5 - monthsAgo] += 1;
    }
    return buckets;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _positionController.dispose();
    _emailController.dispose();
    _newPasswordController.dispose();
    super.dispose();
  }

  Future<void> _saveInfo(bool isEmployee) async {
    if (isEmployee) {
      final user = ref.read(authControllerProvider).user!;
      final employee = await ref.read(myEmployeeRecordProvider(user.id).future);
      if (employee == null) return;
      final success =
          await ref.read(employeeControllerProvider.notifier).updateOwnInfo(
                employee.copyWith(
                    fullName: _nameController.text.trim(),
                    position: _positionController.text.trim()),
              );
      if (!mounted) return;
      if (success) {
        AppToast.success(context, 'Informations mises à jour',
            'Votre CEO a été notifié du changement.');
        setState(() => _editingInfo = false);
        ref.invalidate(myEmployeeRecordProvider(user.id));
      } else {
        AppToast.error(context, 'Erreur',
            ref.read(employeeControllerProvider).errorMessage);
      }
    } else {
      final success = await ref
          .read(authControllerProvider.notifier)
          .updateProfile(fullName: _nameController.text.trim());
      if (!mounted) return;
      if (success) {
        AppToast.success(context, 'Nom mis à jour');
        setState(() => _editingInfo = false);
      } else {
        AppToast.error(
            context, 'Erreur', ref.read(authControllerProvider).errorMessage);
      }
    }
  }

  Future<void> _saveSecurity() async {
    final success =
        await ref.read(authControllerProvider.notifier).updateCredentials(
              email: _emailController.text.trim().isEmpty
                  ? null
                  : _emailController.text.trim(),
              password: _newPasswordController.text.isEmpty
                  ? null
                  : _newPasswordController.text,
            );
    if (!mounted) return;
    if (success) {
      AppToast.success(context, 'Identifiants mis à jour');
      setState(() => _editingSecurity = false);
      _newPasswordController.clear();
    } else {
      AppToast.error(
          context, 'Erreur', ref.read(authControllerProvider).errorMessage);
    }
  }

  Widget _statsForRole(UserRole role) {
    switch (role) {
      case UserRole.employee:
        final statsAsync = ref.watch(employeeDashboardStatsProvider);
        return statsAsync.when(
          loading: () => const SizedBox(height: 90),
          error: (e, st) => const SizedBox.shrink(),
          data: (stats) => Row(children: [
            Expanded(
                child: StatCard(
                    label: 'Validées',
                    value: stats.approved,
                    icon: Icons.check_circle_rounded,
                    color: AppColors.success)),
            const SizedBox(width: 12),
            Expanded(
                child: StatCard(
                    label: 'En attente',
                    value: stats.pending,
                    icon: Icons.schedule_rounded,
                    color: AppColors.warning)),
          ]),
        );
      case UserRole.admin:
        final statsAsync = ref.watch(ceoDashboardStatsProvider);
        return statsAsync.when(
          loading: () => const SizedBox(height: 90),
          error: (e, st) => const SizedBox.shrink(),
          data: (stats) => Row(children: [
            Expanded(
                child: StatCard(
                    label: 'Employés',
                    value: stats.employeesCount,
                    icon: Icons.people_alt_rounded,
                    color: AppColors.info)),
            const SizedBox(width: 12),
            Expanded(
                child: StatCard(
                    label: 'Budgets actifs',
                    value: stats.budgetsCount,
                    icon: Icons.pie_chart_rounded,
                    color: AppColors.success)),
          ]),
        );
      case UserRole.superAdmin:
        final statsAsync = ref.watch(superAdminDashboardStatsProvider);
        return statsAsync.when(
          loading: () => const SizedBox(height: 90),
          error: (e, st) => const SizedBox.shrink(),
          data: (stats) => StatCard(
              label: 'Entreprises supervisées',
              value: stats.companiesCount,
              icon: Icons.apartment_rounded,
              color: AppColors.primary),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authControllerProvider).user;
    final scheme = Theme.of(context).colorScheme;
    final isEmployee = user?.role == UserRole.employee;
    final myExpensesAsync =
        isEmployee ? ref.watch(myExpensesProvider(user!.id)) : null;

    if (user != null) _emailController.text = user.email;

    return Column(
      children: [
        const AppDrawerHeader(icon: Icons.person_rounded, title: 'Profil'),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                FadeSlideIn(
                  child: Column(
                    children: [
                      Avatar(fullName: user?.fullName ?? '?', radius: 42),
                      const SizedBox(height: 16),
                      Text(user?.fullName ?? '',
                          style: const TextStyle(
                              fontSize: 20, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text(user?.email ?? '',
                          style: TextStyle(color: scheme.outline)),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 5),
                        decoration: BoxDecoration(
                            color: scheme.primaryContainer,
                            borderRadius: BorderRadius.circular(20)),
                        child: Text(user?.role.label ?? '',
                            style: TextStyle(
                                color: scheme.onPrimaryContainer,
                                fontSize: 12,
                                fontWeight: FontWeight.w600)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                if (user != null)
                  FadeSlideIn(
                      delay: const Duration(milliseconds: 80),
                      child: _statsForRole(user.role)),
                const SizedBox(height: 20),
                if (myExpensesAsync != null)
                  myExpensesAsync.when(
                    loading: () => const SizedBox.shrink(),
                    error: (e, st) => const SizedBox.shrink(),
                    data: (expenses) {
                      if (expenses.isEmpty) return const SizedBox.shrink();
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 20),
                        child: FadeSlideIn(
                          delay: const Duration(milliseconds: 120),
                          child: AppCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Mon activité (6 derniers mois)',
                                    style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14)),
                                const SizedBox(height: 10),
                                Sparkline(
                                    values: _monthlyCounts(expenses),
                                    color: AppColors.primary,
                                    height: 50),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                FadeSlideIn(
                  delay: const Duration(milliseconds: 160),
                  child: _SectionCard(
                    icon: Icons.person_outline_rounded,
                    color: AppColors.primary,
                    title: 'Mes informations',
                    subtitle: 'Personnalisez votre nom affiché' +
                        (isEmployee ? ' et votre poste' : ''),
                    trailing: _editingInfo
                        ? null
                        : TextButton.icon(
                            onPressed: () {
                              _nameController.text = user?.fullName ?? '';
                              setState(() => _editingInfo = true);
                            },
                            icon: const Icon(Icons.edit_outlined, size: 16),
                            label: const Text('Modifier'),
                          ),
                    child: _editingInfo
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CustomTextField(
                                  label: 'Nom complet',
                                  controller: _nameController,
                                  prefixIcon: Icons.badge_outlined),
                              if (isEmployee) ...[
                                const SizedBox(height: 14),
                                CustomTextField(
                                    label: 'Poste',
                                    controller: _positionController,
                                    prefixIcon: Icons.work_outline_rounded,
                                    onSubmitted: (_) => _saveInfo(isEmployee)),
                              ],
                              const SizedBox(height: 16),
                              Row(children: [
                                Expanded(
                                    child: SecondaryButton(
                                        label: 'Annuler',
                                        onPressed: () => setState(
                                            () => _editingInfo = false))),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: PrimaryButton(
                                    label: 'Enregistrer',
                                    isLoading: ref
                                            .watch(authControllerProvider)
                                            .isLoading ||
                                        ref
                                            .watch(employeeControllerProvider)
                                            .isLoading,
                                    onPressed: () => _saveInfo(isEmployee),
                                  ),
                                ),
                              ]),
                            ],
                          )
                        : Text('Ce nom s\'affiche dans toute l\'application.',
                            style: TextStyle(
                                color: scheme.outline, fontSize: 12.5)),
                  ),
                ),
                const SizedBox(height: 16),
                FadeSlideIn(
                  delay: const Duration(milliseconds: 200),
                  child: _SectionCard(
                    icon: Icons.lock_outline_rounded,
                    color: AppColors.info,
                    title: 'Sécurité et authentification',
                    subtitle: 'Gérez vos identifiants de connexion',
                    trailing: _editingSecurity
                        ? null
                        : TextButton.icon(
                            onPressed: () =>
                                setState(() => _editingSecurity = true),
                            icon: const Icon(Icons.edit_outlined, size: 16),
                            label: const Text('Modifier')),
                    child: _editingSecurity
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CustomTextField(
                                  label: 'Email',
                                  controller: _emailController,
                                  keyboardType: TextInputType.emailAddress,
                                  prefixIcon: Icons.mail_outline_rounded,
                                  validator: Validators.email),
                              const SizedBox(height: 14),
                              CustomTextField(
                                  label:
                                      'Nouveau mot de passe (laisser vide pour ne pas changer)',
                                  controller: _newPasswordController,
                                  obscureText: true,
                                  prefixIcon: Icons.lock_outline_rounded,
                                  onSubmitted: (_) => _saveSecurity()),
                              const SizedBox(height: 16),
                              Row(children: [
                                Expanded(
                                    child: SecondaryButton(
                                        label: 'Annuler',
                                        onPressed: () => setState(
                                            () => _editingSecurity = false))),
                                const SizedBox(width: 10),
                                Expanded(
                                    child: PrimaryButton(
                                        label: 'Enregistrer',
                                        isLoading: ref
                                            .watch(authControllerProvider)
                                            .isLoading,
                                        onPressed: _saveSecurity)),
                              ]),
                            ],
                          )
                        : Row(children: [
                            Icon(Icons.mail_outline_rounded,
                                size: 18, color: scheme.outline),
                            const SizedBox(width: 10),
                            Text(user?.email ?? '',
                                style: const TextStyle(
                                    fontWeight: FontWeight.w600, fontSize: 13)),
                          ]),
                  ),
                ),
                const SizedBox(height: 24),
                FadeSlideIn(
                  delay: const Duration(milliseconds: 240),
                  child: SecondaryButton(
                    label: 'Se déconnecter',
                    icon: Icons.logout_rounded,
                    width: double.infinity,
                    onPressed: () async {
                      final confirmed = await ConfirmationDialog.show(
                        context,
                        title: 'Se déconnecter',
                        message: 'Voulez-vous vraiment vous déconnecter ?',
                        confirmLabel: 'Se déconnecter',
                        isDestructive: true,
                      );
                      if (confirmed) {
                        await ref
                            .read(authControllerProvider.notifier)
                            .logout();
                        if (context.mounted) context.go('/login');
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _SectionCard extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final Widget? trailing;
  final Widget child;

  const _SectionCard(
      {required this.icon,
      required this.color,
      required this.title,
      required this.subtitle,
      required this.trailing,
      required this.child});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
          color: scheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: scheme.outlineVariant.withOpacity(0.5))),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            color: color.withOpacity(0.06),
            child: Row(children: [
              Container(
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                      color: color, borderRadius: BorderRadius.circular(10)),
                  child: Icon(icon, color: Colors.white, size: 18)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title,
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 15)),
                      Text(subtitle,
                          style:
                              TextStyle(color: scheme.outline, fontSize: 12)),
                    ]),
              ),
              if (trailing != null) trailing!,
            ]),
          ),
          Padding(padding: const EdgeInsets.all(18), child: child),
        ],
      ),
    );
  }
}
