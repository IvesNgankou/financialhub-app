import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/colors.dart';
import '../../../core/utils/app_toast.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/confirmation_dialog.dart';
import '../../../core/widgets/fade_slide_in.dart';
import '../../../core/widgets/loading_widget.dart';
import '../../company/providers/company_provider.dart';
import '../../dashboard/widgets/dashboard_shell.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  static const _navItems = [
    NavItem(
        icon: Icons.dashboard_outlined,
        selectedIcon: Icons.dashboard_rounded,
        label: 'Tableau de bord',
        route: '/super-admin/dashboard'),
    NavItem(
        icon: Icons.apartment_outlined,
        selectedIcon: Icons.apartment_rounded,
        label: 'Entreprises',
        route: '/super-admin/companies'),
    NavItem(
        icon: Icons.fact_check_outlined,
        selectedIcon: Icons.fact_check_rounded,
        label: "Demandes d'activation",
        route: '/super-admin/activation-requests'),
    NavItem(
        icon: Icons.settings_outlined,
        selectedIcon: Icons.settings_rounded,
        label: 'Paramètres',
        route: '/super-admin/settings'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final companiesAsync = ref.watch(allCompaniesProvider);
    final scheme = Theme.of(context).colorScheme;

    return DashboardShell(
      title: 'Paramètres',
      subtitle: 'Configuration globale de la plateforme',
      navItems: _navItems,
      currentRoute: '/super-admin/settings',
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: LayoutBuilder(builder: (context, constraints) {
          final isWide = constraints.maxWidth > 900;

          final left = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FadeSlideIn(
                  child: _SectionLabel(
                      icon: Icons.tune_rounded,
                      color: AppColors.primary,
                      title: 'Préférences de la plateforme')),
              const SizedBox(height: 12),
              FadeSlideIn(
                delay: const Duration(milliseconds: 60),
                child: AppCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(children: [
                              const _RowIcon(
                                  icon: Icons.speed_rounded,
                                  color: AppColors.primary),
                              const SizedBox(width: 12),
                              const Expanded(
                                child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text('Seuil d\'alerte budgétaire',
                                          style: TextStyle(
                                              fontWeight: FontWeight.w600,
                                              fontSize: 13.5)),
                                      Text(
                                          'À partir de quel % déclencher "budget presque atteint"',
                                          style: TextStyle(fontSize: 11.5)),
                                    ]),
                              ),
                            ]),
                            const SizedBox(height: 6),
                            Slider(value: 0.8, onChanged: (_) {}, label: '80%'),
                          ],
                        ),
                      ),
                      const Divider(height: 1),
                      const _ToggleRow(
                          icon: Icons.mail_outline_rounded,
                          color: AppColors.info,
                          title: 'Notifications par email aux CEO',
                          subtitle: 'Récapitulatif automatique',
                          value: false),
                      const Divider(height: 1),
                      const _ToggleRow(
                          icon: Icons.security_rounded,
                          color: AppColors.success,
                          title: 'Double authentification recommandée',
                          subtitle: 'Suggérée aux CEO à la création de compte',
                          value: true),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 28),
              FadeSlideIn(
                  delay: const Duration(milliseconds: 100),
                  child: _SectionLabel(
                      icon: Icons.folder_delete_outlined,
                      color: AppColors.info,
                      title: 'Gestion des données')),
              const SizedBox(height: 12),
              FadeSlideIn(
                delay: const Duration(milliseconds: 120),
                child: AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        const _RowIcon(
                            icon: Icons.delete_sweep_outlined,
                            color: AppColors.info),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Durée de rétention de la corbeille',
                                    style: TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 13.5)),
                                Text(
                                    'Les éléments supprimés sont effacés définitivement après ce délai',
                                    style: TextStyle(fontSize: 11.5)),
                              ]),
                        ),
                      ]),
                      const SizedBox(height: 14),
                      Row(children: const [
                        SizedBox(
                            width: 90,
                            child: TextField(
                                keyboardType: TextInputType.number,
                                decoration: InputDecoration(isDense: true))),
                        SizedBox(width: 10),
                        Text('jours', style: TextStyle(fontSize: 13)),
                      ]),
                    ],
                  ),
                ),
              ),
            ],
          );

          final right = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FadeSlideIn(
                  delay: const Duration(milliseconds: 140),
                  child: _SectionLabel(
                      icon: Icons.warning_amber_rounded,
                      color: AppColors.danger,
                      title: 'Zone dangereuse')),
              const SizedBox(height: 12),
              FadeSlideIn(
                delay: const Duration(milliseconds: 160),
                child: AppCard(
                  child: companiesAsync.when(
                    loading: () => const LoadingWidget(),
                    error: (e, st) => Text('Erreur : $e'),
                    data: (companies) {
                      if (companies.isEmpty)
                        return Text('Aucune entreprise à afficher.',
                            style: TextStyle(color: scheme.outline));
                      return Column(
                        children: [
                          for (var i = 0; i < companies.length; i++)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                    border: Border.all(
                                        color:
                                            AppColors.danger.withOpacity(0.25)),
                                    borderRadius: BorderRadius.circular(12)),
                                child: Row(children: [
                                  Expanded(
                                    child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(companies[i].name,
                                              style: const TextStyle(
                                                  fontWeight: FontWeight.w700,
                                                  fontSize: 13.5)),
                                          Text(
                                              'Supprime aussi ses employés, dépenses et budgets',
                                              style: TextStyle(
                                                  color: scheme.outline,
                                                  fontSize: 11.5)),
                                        ]),
                                  ),
                                  TextButton.icon(
                                    style: TextButton.styleFrom(
                                        foregroundColor: AppColors.danger),
                                    onPressed: () async {
                                      final confirmed = await ConfirmationDialog.show(
                                          context,
                                          title:
                                              'Supprimer ${companies[i].name}',
                                          message:
                                              'Cette entreprise, ses employés, dépenses et budgets seront supprimés définitivement.',
                                          confirmLabel: 'Tout supprimer',
                                          isDestructive: true);
                                      if (confirmed) {
                                        final success = await ref
                                            .read(companyControllerProvider
                                                .notifier)
                                            .deleteCompany(companies[i].id);
                                        if (!context.mounted) return;
                                        if (success) {
                                          AppToast.success(
                                              context, 'Entreprise supprimée');
                                        } else {
                                          AppToast.error(context,
                                              'Suppression impossible');
                                        }
                                      }
                                    },
                                    icon: const Icon(
                                        Icons.delete_outline_rounded,
                                        size: 16),
                                    label: const Text('Supprimer'),
                                  ),
                                ]),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ],
          );

          if (isWide) {
            return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(child: left),
              const SizedBox(width: 24),
              Expanded(child: right)
            ]);
          }
          return Column(children: [left, const SizedBox(height: 24), right]);
        }),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  const _SectionLabel(
      {required this.icon, required this.color, required this.title});

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      _RowIcon(icon: icon, color: color),
      const SizedBox(width: 12),
      Text(title,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15))
    ]);
  }
}

class _RowIcon extends StatelessWidget {
  final IconData icon;
  final Color color;
  const _RowIcon({required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
            color: color.withOpacity(0.12),
            borderRadius: BorderRadius.circular(9)),
        child: Icon(icon, color: color, size: 16));
  }
}

class _ToggleRow extends StatefulWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final bool value;
  const _ToggleRow(
      {required this.icon,
      required this.color,
      required this.title,
      required this.subtitle,
      required this.value});

  @override
  State<_ToggleRow> createState() => _ToggleRowState();
}

class _ToggleRowState extends State<_ToggleRow> {
  late bool _value = widget.value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
      child: Row(children: [
        _RowIcon(icon: widget.icon, color: widget.color),
        const SizedBox(width: 12),
        Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(widget.title,
                style: const TextStyle(
                    fontWeight: FontWeight.w600, fontSize: 13.5)),
            Text(widget.subtitle,
                style: TextStyle(
                    color: Theme.of(context).colorScheme.outline,
                    fontSize: 11.5)),
          ]),
        ),
        Switch(value: _value, onChanged: (v) => setState(() => _value = v)),
      ]),
    );
  }
}
