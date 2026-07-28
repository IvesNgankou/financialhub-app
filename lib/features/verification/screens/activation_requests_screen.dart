import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/colors.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/fade_slide_in.dart';
import '../../../core/widgets/loading_widget.dart';
import '../../../models/company_verification_request.dart';
import '../../dashboard/widgets/dashboard_shell.dart';
import '../../dashboard/widgets/stat_card.dart';
import '../providers/verification_provider.dart';
import 'activation_request_review_screen.dart';

class ActivationRequestsScreen extends ConsumerWidget {
  const ActivationRequestsScreen({super.key});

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

  String _statusLabel(VerificationStatus status) {
    switch (status) {
      case VerificationStatus.pending:
        return 'En attente';
      case VerificationStatus.approved:
        return 'Approuvé';
      case VerificationStatus.rejected:
        return 'Rejeté';
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final requestsAsync = ref.watch(allVerificationRequestsProvider);
    final sortAscending = ref.watch(sortOrderProvider);

    return DashboardShell(
      title: "Demandes d'activation",
      subtitle: 'Vérifiez et validez les dossiers entreprise reçus',
      navItems: _navItems,
      currentRoute: '/super-admin/activation-requests',
      body: requestsAsync.when(
        loading: () => const LoadingWidget(),
        error: (e, st) => Center(child: Text('Erreur : $e')),
        data: (requests) {
          if (requests.isEmpty) {
            return const EmptyState(
                icon: Icons.fact_check_outlined,
                title: 'Aucune demande pour le moment',
                subtitle:
                    'Les demandes apparaitront ici dès qu\'elles seront soumises');
          }

          final pendingCount = requests
              .where((r) => r.status == VerificationStatus.pending)
              .length;
          final approvedCount = requests
              .where((r) => r.status == VerificationStatus.approved)
              .length;
          final rejectedCount = requests
              .where((r) => r.status == VerificationStatus.rejected)
              .length;
          final isWide = MediaQuery.of(context).size.width > 1100;
          final isMedium = MediaQuery.of(context).size.width > 700;

          // Trier les demandes
          final sortedRequests =
              List<CompanyVerificationRequest>.from(requests);
          sortedRequests.sort((a, b) {
            if (sortAscending) {
              return a.createdAt.compareTo(b.createdAt);
            } else {
              return b.createdAt.compareTo(a.createdAt);
            }
          });

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(28, 20, 28, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Statistiques originales
                FadeSlideIn(
                  delay: const Duration(milliseconds: 100),
                  child: GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: isWide ? 3 : 2,
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                    childAspectRatio: 2.3,
                    children: [
                      StatCard(
                          label: 'En attente',
                          value: pendingCount,
                          icon: Icons.pending_actions_rounded,
                          color: AppColors.warning),
                      StatCard(
                          label: 'Approuvées',
                          value: approvedCount,
                          icon: Icons.check_circle_rounded,
                          color: AppColors.success),
                      StatCard(
                          label: 'Rejetées',
                          value: rejectedCount,
                          icon: Icons.cancel_rounded,
                          color: AppColors.danger),
                    ],
                  ),
                ),
                const SizedBox(height: 32),

                // Liste des demandes avec filtre
                FadeSlideIn(
                  delay: const Duration(milliseconds: 200),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Row(
                      children: [
                        Text(
                          'Toutes les demandes',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Theme.of(context).colorScheme.onSurface,
                            letterSpacing: 0.2,
                          ),
                        ),
                        const Spacer(),
                        GestureDetector(
                          onTap: () {
                            // Correction ici : on utilise state.notifier pour accéder au StateController
                            final notifier =
                                ref.read(sortOrderProvider.notifier);
                            notifier.state = !notifier.state;
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: Theme.of(context)
                                  .colorScheme
                                  .surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  sortAscending
                                      ? Icons.arrow_upward_rounded
                                      : Icons.arrow_downward_rounded,
                                  size: 16,
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  sortAscending
                                      ? 'Plus anciennes'
                                      : 'Plus récentes',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color:
                                        Theme.of(context).colorScheme.primary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Grille des cartes
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: isWide ? 3 : (isMedium ? 2 : 1),
                    mainAxisSpacing: 20,
                    crossAxisSpacing: 20,
                    childAspectRatio: isWide ? 1.2 : 1.2,
                  ),
                  itemCount: sortedRequests.length,
                  itemBuilder: (context, i) {
                    final r = sortedRequests[i];
                    return _ModernRequestCard(
                      request: r,
                      statusColor: _statusColor(r.status),
                      statusLabel: _statusLabel(r.status),
                      onTap: () => showActivationReviewDrawer(context, r.id),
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
}

// Provider pour l'ordre de tri
final sortOrderProvider = StateProvider<bool>((ref) => false);

class _ModernRequestCard extends StatefulWidget {
  final CompanyVerificationRequest request;
  final Color statusColor;
  final String statusLabel;
  final VoidCallback onTap;

  const _ModernRequestCard({
    required this.request,
    required this.statusColor,
    required this.statusLabel,
    required this.onTap,
  });

  @override
  State<_ModernRequestCard> createState() => _ModernRequestCardState();
}

class _ModernRequestCardState extends State<_ModernRequestCard> {
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final r = widget.request;

    return GestureDetector(
      onTap: widget.onTap,
      child: Container(
        decoration: BoxDecoration(
          color: scheme.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: scheme.outline.withOpacity(0.06),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // En-tête avec photo
            ClipRRect(
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(18)),
              child: Container(
                height: 110,
                width: double.infinity,
                color: scheme.surfaceContainerHighest.withOpacity(0.5),
                child: r.ownerPhotoBytes != null
                    ? Image.memory(
                        r.ownerPhotoBytes!,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => _buildPlaceholder(scheme),
                      )
                    : _buildPlaceholder(scheme),
              ),
            ),

            // Contenu
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                r.companyName,
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 16,
                                  color: scheme.onSurface,
                                  letterSpacing: -0.3,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 8),
                            // Badge de statut simplifié
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: widget.statusColor.withOpacity(0.12),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                widget.statusLabel,
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: widget.statusColor,
                                  letterSpacing: 0.3,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(Icons.person_outline_rounded,
                                size: 14, color: scheme.outline),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                r.fullName,
                                style: TextStyle(
                                  color: scheme.outline,
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w400,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        // Tags
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: scheme.surfaceContainerHighest,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                r.sector,
                                style: TextStyle(
                                  color: scheme.onSurfaceVariant,
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: scheme.surfaceContainerHighest,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.schedule_rounded,
                                      size: 12, color: scheme.outline),
                                  const SizedBox(width: 4),
                                  Text(
                                    _relativeTime(r.createdAt),
                                    style: TextStyle(
                                      color: scheme.outline,
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),

                    // Bouton d'action repensé
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: scheme.primary.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.visibility_rounded,
                            size: 16,
                            color: scheme.primary,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Examiner la demande',
                            style: TextStyle(
                              color: scheme.primary,
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                              letterSpacing: 0.2,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Icon(
                            Icons.arrow_forward_rounded,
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
          ],
        ),
      ),
    );
  }

  Widget _buildPlaceholder(ColorScheme scheme) {
    return Center(
      child: Icon(
        Icons.business_center_rounded,
        color: scheme.outline.withOpacity(0.3),
        size: 48,
      ),
    );
  }

  String _relativeTime(DateTime date) {
    final diff = DateTime.now().difference(date);
    if (diff.inMinutes < 60) return '${diff.inMinutes} min';
    if (diff.inHours < 24) return '${diff.inHours} h';
    if (diff.inDays < 7) return '${diff.inDays} j';
    if (diff.inDays < 30) return '${diff.inDays ~/ 7} sem';
    return '${diff.inDays ~/ 30} mois';
  }
}
