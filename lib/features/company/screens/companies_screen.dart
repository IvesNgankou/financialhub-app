import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/colors.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/avatar.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/fade_slide_in.dart';
import '../../../core/widgets/loading_widget.dart';
import '../../dashboard/widgets/stat_card.dart';
import '../../../core/widgets/ranking_bar_chart.dart';
import '../../dashboard/widgets/dashboard_shell.dart';
import '../../expenses/providers/expense_provider.dart';
import '../providers/company_provider.dart';
import 'company_form_screen.dart';

class CompaniesScreen extends ConsumerWidget {
  const CompaniesScreen({super.key});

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
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final companiesAsync = ref.watch(allCompaniesProvider);
    final allExpensesAsync = ref.watch(allExpensesProvider);

    return DashboardShell(
      title: 'Entreprises',
      subtitle: 'Toutes les entreprises inscrites sur la plateforme',
      navItems: _navItems,
      currentRoute: '/super-admin/companies',
      floatingAction: FloatingActionButton.extended(
        onPressed: () => showCompanyFormModal(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Nouvelle entreprise'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      body: companiesAsync.when(
        loading: () => const LoadingWidget(),
        error: (e, st) => Center(child: Text('Erreur : $e')),
        data: (companies) {
          if (companies.isEmpty) {
            return const EmptyState(
                icon: Icons.apartment_outlined,
                title: 'Aucune entreprise enregistrée',
                subtitle: 'Commencez par créer votre première entreprise');
          }

          final isWide = MediaQuery.of(context).size.width > 1100;
          final isMedium = MediaQuery.of(context).size.width > 700;

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(28, 20, 28, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Statistiques
                allExpensesAsync.when(
                  loading: () => const SizedBox.shrink(),
                  error: (e, st) => const SizedBox.shrink(),
                  data: (expenses) {
                    final byCompany = <String, double>{};
                    for (final e in expenses) {
                      byCompany[e.companyId] =
                          (byCompany[e.companyId] ?? 0) + e.amount;
                    }

                    final totalExpenses =
                        byCompany.values.fold(0.0, (sum, v) => sum + v);
                    final average = companies.isEmpty
                        ? 0
                        : totalExpenses / companies.length;

                    return GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: isWide ? 4 : (isMedium ? 2 : 1),
                      mainAxisSpacing: 16,
                      crossAxisSpacing: 16,
                      childAspectRatio: 2.8,
                      children: [
                        FadeSlideIn(
                          delay: const Duration(milliseconds: 50),
                          child: _buildModernStatCard(
                            context,
                            label: 'Entreprises',
                            value: companies.length,
                            icon: Icons.apartment_rounded,
                            color: AppColors.primary,
                            subtitle: 'Inscrites',
                          ),
                        ),
                        FadeSlideIn(
                          delay: const Duration(milliseconds: 100),
                          child: _buildModernStatCard(
                            context,
                            label: 'Transactions',
                            value: expenses.length,
                            icon: Icons.receipt_long_rounded,
                            color: AppColors.info,
                            subtitle: 'Dépenses totales',
                          ),
                        ),
                        FadeSlideIn(
                          delay: const Duration(milliseconds: 150),
                          child: _buildModernStatCard(
                            context,
                            label: 'Montant global',
                            value: '${totalExpenses.toStringAsFixed(0)} FCFA',
                            icon: Icons.attach_money_rounded,
                            color: AppColors.success,
                            subtitle: 'Total des dépenses',
                          ),
                        ),
                        FadeSlideIn(
                          delay: const Duration(milliseconds: 200),
                          child: _buildModernStatCard(
                            context,
                            label: 'Moyenne',
                            value: '${average.toStringAsFixed(0)} FCFA',
                            icon: Icons.trending_up_rounded,
                            color: AppColors.warning,
                            subtitle: 'Par entreprise',
                          ),
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 28),

                // Graphique des dépenses
                allExpensesAsync.when(
                  loading: () => const SizedBox.shrink(),
                  error: (e, st) => const SizedBox.shrink(),
                  data: (expenses) {
                    final byCompany = <String, double>{};
                    for (final e in expenses) {
                      byCompany[e.companyId] =
                          (byCompany[e.companyId] ?? 0) + e.amount;
                    }
                    final ranking = [
                      for (final company in companies)
                        RankingEntry(
                            label: company.name,
                            value: byCompany[company.id] ?? 0),
                    ]..sort((a, b) => b.value.compareTo(a.value));

                    if (ranking.any((e) => e.value > 0)) {
                      return FadeSlideIn(
                        delay: const Duration(milliseconds: 80),
                        child: Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.surface,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: Theme.of(context)
                                  .colorScheme
                                  .outline
                                  .withOpacity(0.06),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.04),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: RankingBarChart(
                            title: 'Dépenses par entreprise',
                            entries: ranking,
                            color: AppColors.secondary,
                          ),
                        ),
                      );
                    }
                    return const SizedBox.shrink();
                  },
                ),
                const SizedBox(height: 32),

                // En-tête liste des entreprises
                FadeSlideIn(
                  delay: const Duration(milliseconds: 120),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Row(
                      children: [
                        Text(
                          'Toutes les entreprises',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: Theme.of(context).colorScheme.onSurface,
                            letterSpacing: 0.2,
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 4),
                          decoration: BoxDecoration(
                            color: Theme.of(context)
                                .colorScheme
                                .primary
                                .withOpacity(0.08),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '${companies.length} total',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Liste des entreprises
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: companies.length,
                  itemBuilder: (context, i) {
                    final company = companies[i];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: FadeSlideIn(
                        delay: Duration(milliseconds: 150 + (30 * i)),
                        child: _ModernCompanyCard(
                          company: company,
                          onTap: () => showCompanyFormModal(context,
                              companyId: company.id),
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 20),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildModernStatCard(
    BuildContext context, {
    required String label,
    required dynamic value,
    required IconData icon,
    required Color color,
    required String subtitle,
  }) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: color.withOpacity(0.1),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value.toString(),
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: scheme.onSurface,
                    height: 1.2,
                    fontFamily: 'Momme',
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    color: scheme.outline,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 0.3,
                    fontFamily: 'Momme',
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 9,
                    color: scheme.outline.withOpacity(0.7),
                    fontWeight: FontWeight.w400,
                    fontFamily: 'Momme',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ModernCompanyCard extends StatelessWidget {
  final dynamic company;
  final VoidCallback onTap;

  const _ModernCompanyCard({
    required this.company,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: scheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: scheme.outline.withOpacity(0.06),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Avatar avec indicateur
              Stack(
                children: [
                  Avatar(fullName: company.name, radius: 26),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: AppColors.success,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: scheme.surface,
                          width: 2,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 16),
              // Informations
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      company.name,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15.5,
                        color: scheme.onSurface,
                        letterSpacing: -0.3,
                        fontFamily: 'Momme',
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.business_center_rounded,
                          size: 13,
                          color: scheme.outline,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'ID: ${company.id.substring(0, 8)}...',
                          style: TextStyle(
                            color: scheme.outline,
                            fontSize: 12,
                            fontWeight: FontWeight.w400,
                            fontFamily: 'Momme',
                          ),
                        ),
                        const SizedBox(width: 12),
                        Icon(
                          Icons.calendar_today_rounded,
                          size: 13,
                          color: scheme.outline,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          _formatDate(company.createdAt),
                          style: TextStyle(
                            color: scheme.outline,
                            fontSize: 12,
                            fontWeight: FontWeight.w400,
                            fontFamily: 'Momme',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              // Action
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: scheme.primary.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Gérer',
                      style: TextStyle(
                        color: scheme.primary,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.2,
                        fontFamily: 'Momme',
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      Icons.chevron_right_rounded,
                      size: 16,
                      color: scheme.primary,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);

    if (diff.inDays == 0) return "Aujourd'hui";
    if (diff.inDays == 1) return 'Hier';
    if (diff.inDays < 7) return 'Il y a ${diff.inDays} jours';
    if (diff.inDays < 30) return 'Il y a ${diff.inDays ~/ 7} semaines';
    return 'Il y a ${diff.inDays ~/ 30} mois';
  }
}
