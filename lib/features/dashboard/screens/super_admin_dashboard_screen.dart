import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/colors.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/avatar.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/fade_slide_in.dart';
import '../../../core/widgets/loading_widget.dart';
import '../../../models/company_verification_request.dart';
import '../../company/providers/company_provider.dart';
import '../../verification/providers/verification_provider.dart';
import '../../verification/screens/activation_request_review_screen.dart';
import '../widgets/dashboard_shell.dart';
import '../widgets/stat_card.dart';
import '../widgets/working_capital_chart.dart';
import '../../../core/widgets/skeleton.dart';

class SuperAdminDashboardScreen extends ConsumerWidget {
  const SuperAdminDashboardScreen({super.key});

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

  List<double> _dailySeries(
      List<CompanyVerificationRequest> requests, VerificationStatus status) {
    final now = DateTime.now();
    final buckets = List<double>.filled(7, 0);
    for (final r in requests.where((r) => r.status == status)) {
      final diffDays = now.difference(r.createdAt).inDays;
      if (diffDays >= 0 && diffDays < 7) buckets[6 - diffDays] += 1;
    }
    return buckets;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final companiesAsync = ref.watch(allCompaniesProvider);
    final requestsAsync = ref.watch(allVerificationRequestsProvider);

    return DashboardShell(
      title: 'Tableau de bord',
      subtitle: "Vue d'ensemble des activations",
      navItems: _navItems,
      currentRoute: '/super-admin/dashboard',
      body: requestsAsync.when(
        loading: () => const DashboardSkeleton(statCount: 4),
        error: (e, st) => Center(child: Text('Erreur : $e')),
        data: (requests) {
          final pendingCount = requests
              .where((r) => r.status == VerificationStatus.pending)
              .length;
          final approvedCount = requests
              .where((r) => r.status == VerificationStatus.approved)
              .length;
          final rejectedCount = requests
              .where((r) => r.status == VerificationStatus.rejected)
              .length;
          final companiesCount =
              companiesAsync.maybeWhen(data: (c) => c.length, orElse: () => 0);

          return LayoutBuilder(builder: (context, constraints) {
            final isWide = constraints.maxWidth > 1100;
            final main = _MainColumn(
              pendingCount: pendingCount,
              approvedCount: approvedCount,
              rejectedCount: rejectedCount,
              companiesCount: companiesCount,
              series: [
                ChartSeries(
                    label: 'Approuvées',
                    color: AppColors.success,
                    values:
                        _dailySeries(requests, VerificationStatus.approved)),
                ChartSeries(
                    label: 'Rejetées',
                    color: AppColors.danger,
                    values:
                        _dailySeries(requests, VerificationStatus.rejected)),
                ChartSeries(
                    label: 'Reçues',
                    color: AppColors.primary,
                    values: _dailySeries(requests, VerificationStatus.pending)),
              ],
            );
            final side = _SideColumn(
                requests: requests.take(5).toList(),
                companiesAsync: companiesAsync);

            if (isWide) {
              return SingleChildScrollView(
                padding: const EdgeInsets.all(28),
                child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 7, child: main),
                      const SizedBox(width: 24),
                      Expanded(flex: 3, child: side),
                    ]),
              );
            }
            return SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child:
                    Column(children: [main, const SizedBox(height: 24), side]));
          });
        },
      ),
    );
  }
}

class _MainColumn extends StatelessWidget {
  final int pendingCount;
  final int approvedCount;
  final int rejectedCount;
  final int companiesCount;
  final List<ChartSeries> series;

  const _MainColumn({
    required this.pendingCount,
    required this.approvedCount,
    required this.rejectedCount,
    required this.companiesCount,
    required this.series,
  });

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width > 700;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FadeSlideIn(
            child: _HeroBanner(
                pendingCount: pendingCount, companiesCount: companiesCount)),
        const SizedBox(height: 20),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: isWide ? 4 : 2,
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
          childAspectRatio: 1.4,
          children: [
            FadeSlideIn(
                child: StatCard(
                    label: 'Entreprises activées',
                    value: companiesCount,
                    icon: Icons.apartment_rounded,
                    color: AppColors.primary)),
            FadeSlideIn(
                delay: const Duration(milliseconds: 60),
                child: StatCard(
                  label: 'En attente',
                  value: pendingCount,
                  icon: Icons.pending_actions_rounded,
                  color: AppColors.warning,
                )),
            FadeSlideIn(
                delay: const Duration(milliseconds: 120),
                child: StatCard(
                    label: 'Approuvées',
                    value: approvedCount,
                    icon: Icons.check_circle_rounded,
                    color: AppColors.success)),
            FadeSlideIn(
                delay: const Duration(milliseconds: 180),
                child: StatCard(
                    label: 'Rejetées',
                    value: rejectedCount,
                    icon: Icons.cancel_rounded,
                    color: AppColors.danger)),
          ],
        ),
        const SizedBox(height: 20),
        FadeSlideIn(
          delay: const Duration(milliseconds: 220),
          child: WorkingCapitalChart(
              title: "Demandes d'activation (7 derniers jours)",
              xLabels: const ['-6j', '-5j', '-4j', '-3j', '-2j', '-1j', 'Auj.'],
              series: series),
        ),
      ],
    );
  }
}

class _SideColumn extends StatelessWidget {
  final List<CompanyVerificationRequest> requests;
  final AsyncValue companiesAsync;

  const _SideColumn({required this.requests, required this.companiesAsync});

  Color _statusColor(VerificationStatus status) {
    switch (status) {
      case VerificationStatus.pending:
        return AppColors.warning;
      case VerificationStatus.approved:
        return AppColors.success;
      case VerificationStatus.rejected:
        return AppColors.danger;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Dernières demandes',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        const SizedBox(height: 8),
        if (requests.isEmpty)
          const EmptyState(
              icon: Icons.fact_check_outlined, title: 'Aucune demande')
        else
          Column(
            children: [
              for (var i = 0; i < requests.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: FadeSlideIn(
                    delay: Duration(milliseconds: 60 * i),
                    child: AppCard(
                      onTap: () =>
                          showActivationReviewDrawer(context, requests[i].id),
                      child: Row(children: [
                        Avatar(fullName: requests[i].companyName, radius: 18),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(requests[i].companyName,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 13.5),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis),
                                Text(requests[i].fullName,
                                    style: TextStyle(
                                        color: Theme.of(context)
                                            .colorScheme
                                            .outline,
                                        fontSize: 11.5)),
                              ]),
                        ),
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                              color: _statusColor(requests[i].status),
                              shape: BoxShape.circle),
                        ),
                      ]),
                    ),
                  ),
                ),
            ],
          ),
        const SizedBox(height: 24),
        const Text('Entreprises activées',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        const SizedBox(height: 8),
        companiesAsync.when(
          loading: () => const LoadingWidget(),
          error: (e, st) => Text('Erreur : $e'),
          data: (companies) {
            if (companies.isEmpty)
              return const EmptyState(
                  icon: Icons.apartment_outlined, title: 'Aucune entreprise');
            final recent = companies.take(4).toList();
            return Column(
              children: [
                for (var i = 0; i < recent.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: FadeSlideIn(
                      delay: Duration(milliseconds: 60 * i),
                      child: AppCard(
                        child: Row(children: [
                          Avatar(fullName: recent[i].name, radius: 18),
                          const SizedBox(width: 12),
                          Expanded(
                              child: Text(recent[i].name,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13.5),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis)),
                          Icon(Icons.verified_rounded,
                              size: 16, color: AppColors.success),
                        ]),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _HeroBanner extends StatelessWidget {
  final int pendingCount;
  final int companiesCount;
  const _HeroBanner({required this.pendingCount, required this.companiesCount});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
          gradient: AppColors.gradient(AppColors.heroGradient),
          borderRadius: BorderRadius.circular(20)),
      child: Row(children: [
        Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Bienvenue !',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(
              pendingCount > 0
                  ? '$pendingCount dossier(s) en attente de vérification sur $companiesCount entreprise(s) activées.'
                  : 'Vous supervisez $companiesCount entreprise(s) activées. Aucun dossier en attente.',
              style: TextStyle(
                  color: Colors.white.withOpacity(0.9), fontSize: 13.5),
            ),
          ]),
        ),
        const Icon(Icons.shield_moon_rounded, color: Colors.white24, size: 64),
      ]),
    );
  }
}
