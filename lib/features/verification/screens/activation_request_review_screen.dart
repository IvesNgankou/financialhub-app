import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/colors.dart';
import '../../../core/utils/app_toast.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_drawer.dart';
import '../../../core/widgets/loading_widget.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/secondary_button.dart';
import '../../../core/widgets/step_header.dart';
import '../../../models/company_verification_request.dart';
import '../providers/verification_provider.dart';

Future<void> showActivationReviewDrawer(
    BuildContext context, String requestId) {
  return showAppDrawer(context,
      width: 560,
      builder: (context) => ActivationReviewPanel(requestId: requestId));
}

class ActivationReviewPanel extends ConsumerStatefulWidget {
  final String requestId;
  const ActivationReviewPanel({super.key, required this.requestId});

  @override
  ConsumerState<ActivationReviewPanel> createState() =>
      _ActivationReviewPanelState();
}

class _ActivationReviewPanelState extends ConsumerState<ActivationReviewPanel> {
  int _step = 0;
  bool _initialized = false;

  static const _stepTitles = [
    'Entreprise',
    'Responsable',
    'Documents',
    'Décision'
  ];

  Future<void> _confirmStep(CompanyVerificationRequest request) async {
    await ref
        .read(verificationControllerProvider.notifier)
        .advanceStep(request.id);
    setState(() => _step = (_step + 1).clamp(0, 3));
  }

  Future<void> _approve(CompanyVerificationRequest request) async {
    final success = await ref
        .read(verificationControllerProvider.notifier)
        .approve(request.id);
    if (!mounted) return;
    if (success) {
      await showDialog(
        context: context,
        builder: (context) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          title: const Row(children: [
            Icon(Icons.check_circle_rounded, color: AppColors.success),
            SizedBox(width: 10),
            Text('Compte activé')
          ]),
          content: Text(
            'Le compte de ${request.fullName} (${request.companyName}) est actif. '
            'Il peut se connecter dès maintenant avec l\'email et le mot de passe qu\'il a choisis à l\'inscription.',
          ),
          actions: [
            FilledButton(
                onPressed: () => context.pop(), child: const Text('Fermer'))
          ],
        ),
      );
      if (mounted) Navigator.of(context).pop();
    } else {
      AppToast.error(context, 'Erreur',
          ref.read(verificationControllerProvider).errorMessage);
    }
  }

  Future<void> _reject(CompanyVerificationRequest request) async {
    final reasonController = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                      color: AppColors.danger.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(12)),
                  child:
                      const Icon(Icons.block_rounded, color: AppColors.danger),
                ),
                const SizedBox(width: 14),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Rejeter ce dossier',
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16)),
                      Text('Le motif sera visible par le demandeur',
                          style: TextStyle(fontSize: 11.5)),
                    ],
                  ),
                ),
              ]),
              const SizedBox(height: 20),
              TextField(
                controller: reasonController,
                maxLines: 4,
                autofocus: true,
                decoration: InputDecoration(
                  hintText:
                      'Ex : documents illisibles, informations incohérentes...',
                  filled: true,
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none),
                ),
              ),
              const SizedBox(height: 20),
              Row(children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context, false),
                    style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12))),
                    child: const Text('Annuler'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton(
                    onPressed: () => Navigator.pop(context, true),
                    style: FilledButton.styleFrom(
                        backgroundColor: AppColors.danger,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12))),
                    child: const Text('Rejeter le dossier'),
                  ),
                ),
              ]),
            ],
          ),
        ),
      ),
    );
    if (confirmed == true) {
      final success =
          await ref.read(verificationControllerProvider.notifier).reject(
                request.id,
                reasonController.text.trim().isEmpty
                    ? 'Documents non conformes.'
                    : reasonController.text.trim(),
              );
      if (!mounted) return;
      if (success) {
        AppToast.success(context, 'Dossier rejeté');
        Navigator.of(context).pop();
      } else {
        AppToast.error(context, 'Erreur',
            ref.read(verificationControllerProvider).errorMessage);
      }
    }
  }

  void _openImage(dynamic bytes) {
    if (bytes == null) return;
    showNestedDrawer(
      context,
      width: 420,
      builder: (context) => Column(
        children: [
          const AppDrawerHeader(
              icon: Icons.image_rounded,
              title: 'Document',
              accentColor: AppColors.info),
          Expanded(
            child: Container(
                color: Colors.black,
                child: InteractiveViewer(
                    minScale: 0.5,
                    maxScale: 4,
                    child: Center(child: Image.memory(bytes)))),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final requestAsync =
        ref.watch(verificationRequestByIdProvider(widget.requestId));

    return requestAsync.when(
      loading: () => const LoadingWidget(),
      error: (e, st) => Center(child: Text('Erreur : $e')),
      data: (request) {
        if (request == null)
          return const Center(child: Text('Dossier introuvable.'));
        if (!_initialized) {
          _step = request.status == VerificationStatus.pending
              ? request.validatedSteps.clamp(0, 3)
              : 3;
          _initialized = true;
        }

        return Column(
          children: [
            AppDrawerHeader(
                icon: Icons.fact_check_rounded,
                title: 'Examen du dossier',
                subtitle: request.companyName),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    StepHeader(currentStep: _step, titles: _stepTitles),
                    const SizedBox(height: 24),
                    AnimatedSwitcher(
                        duration: const Duration(milliseconds: 220),
                        child: _buildStepContent(request)),
                  ],
                ),
              ),
            ),
            _buildActions(request),
          ],
        );
      },
    );
  }

  Widget _buildStepContent(CompanyVerificationRequest r) {
    switch (_step) {
      case 0:
        return AppCard(
          key: const ValueKey(0),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Informations entreprise',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 16),
            _InfoRow(
                icon: Icons.apartment_rounded,
                label: "Nom de l'entreprise",
                value: r.companyName),
            _InfoRow(
                icon: Icons.badge_outlined,
                label: 'Identifiant',
                value: r.companyIdentifier),
            _InfoRow(
                icon: Icons.location_on_outlined,
                label: 'Localisation',
                value: r.location),
            _InfoRow(icon: Icons.numbers_rounded, label: 'RCCM', value: r.rccm),
            _InfoRow(
                icon: Icons.fingerprint_rounded, label: 'NIU', value: r.niu),
            _InfoRow(
                icon: Icons.account_balance_rounded,
                label: 'Forme juridique',
                value: r.legalForm),
            _InfoRow(
                icon: Icons.category_outlined,
                label: "Secteur d'activité",
                value: r.sector,
                isLast: true),
          ]),
        );
      case 1:
        return AppCard(
          key: const ValueKey(1),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Représentant légal',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 16),
            _InfoRow(
                icon: Icons.person_outline_rounded,
                label: 'Nom complet',
                value: r.fullName),
            _InfoRow(
                icon: Icons.work_outline_rounded,
                label: 'Fonction',
                value: r.position),
            _InfoRow(
                icon: Icons.phone_outlined, label: 'Téléphone', value: r.phone),
            _InfoRow(
                icon: Icons.mail_outline_rounded,
                label: 'Email',
                value: r.email,
                isLast: true),
          ]),
        );
      case 2:
        return Column(key: const ValueKey(2), children: [
          _DocumentPreviewCard(
              title: 'CNI recto',
              bytes: r.cniFrontBytes,
              onTap: () => _openImage(r.cniFrontBytes)),
          const SizedBox(height: 14),
          _DocumentPreviewCard(
              title: 'CNI verso',
              bytes: r.cniBackBytes,
              onTap: () => _openImage(r.cniBackBytes)),
          const SizedBox(height: 14),
          _DocumentPreviewCard(
              title: 'Photo du responsable',
              bytes: r.ownerPhotoBytes,
              onTap: () => _openImage(r.ownerPhotoBytes)),
        ]);
      default:
        return AppCard(
          key: const ValueKey(3),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Décision finale',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 10),
            Text(
                'Toutes les informations ont été vérifiées. Choisissez une décision pour ce dossier.',
                style: TextStyle(
                    color: Theme.of(context).colorScheme.outline,
                    fontSize: 13)),
            if (r.status != VerificationStatus.pending) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                    color: (r.status == VerificationStatus.approved
                            ? AppColors.success
                            : AppColors.danger)
                        .withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12)),
                child: Row(children: [
                  Icon(
                      r.status == VerificationStatus.approved
                          ? Icons.check_circle_rounded
                          : Icons.cancel_rounded,
                      color: r.status == VerificationStatus.approved
                          ? AppColors.success
                          : AppColors.danger),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      r.status == VerificationStatus.approved
                          ? 'Dossier déjà approuvé. Le compte est actif.'
                          : 'Dossier déjà rejeté : ${r.rejectionReason}',
                      style: const TextStyle(
                          fontWeight: FontWeight.w600, fontSize: 12.5),
                    ),
                  ),
                ]),
              ),
            ],
          ]),
        );
    }
  }

  Widget _buildActions(CompanyVerificationRequest r) {
    final actionState = ref.watch(verificationControllerProvider);
    final isLastStep = _step == 3;

    if (isLastStep && r.status == VerificationStatus.pending) {
      return Container(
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
                flex: 0,
                child: SecondaryButton(
                    label: 'Précédent',
                    icon: Icons.arrow_back_rounded,
                    onPressed: () => setState(() => _step -= 1))),
            const SizedBox(width: 8),
            Expanded(
                flex: 0,
                child: SecondaryButton(
                    label: 'Rejeter',
                    icon: Icons.close_rounded,
                    onPressed: () => _reject(r))),
            const SizedBox(width: 8),
            Expanded(
                flex: 1,
                child: PrimaryButton(
                    label: 'Approuver',
                    icon: Icons.vpn_key_rounded,
                    isLoading: actionState.isLoading,
                    onPressed: () => _approve(r))),
          ],
        ),
      );
    }

    return AppDrawerFooter(
      cancelButton: _step > 0
          ? SecondaryButton(
              label: 'Précédent',
              icon: Icons.arrow_back_rounded,
              onPressed: () => setState(() => _step -= 1))
          : SecondaryButton(
              label: 'Fermer', onPressed: () => Navigator.of(context).pop()),
      actionButton: !isLastStep
          ? PrimaryButton(
              label: 'Confirmer cette étape',
              icon: Icons.check_rounded,
              onPressed: () => _confirmStep(r))
          : PrimaryButton(
              label: 'Fermer', onPressed: () => Navigator.of(context).pop()),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool isLast;
  const _InfoRow(
      {required this.icon,
      required this.label,
      required this.value,
      this.isLast = false});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 14),
      child: Row(children: [
        Icon(icon, size: 17, color: scheme.outline),
        const SizedBox(width: 12),
        Expanded(
            child: Text(label,
                style: TextStyle(color: scheme.outline, fontSize: 13))),
        Flexible(
            child: Text(value.isEmpty ? '—' : value,
                style:
                    const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                textAlign: TextAlign.end)),
      ]),
    );
  }
}

class _DocumentPreviewCard extends StatelessWidget {
  final String title;
  final dynamic bytes;
  final VoidCallback onTap;
  const _DocumentPreviewCard(
      {required this.title, required this.bytes, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Row(children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Container(
              width: 64,
              height: 64,
              color: scheme.surfaceContainerHighest,
              child: bytes != null
                  ? Image.memory(bytes, fit: BoxFit.cover)
                  : Icon(Icons.image_not_supported_outlined,
                      color: scheme.outline)),
        ),
        const SizedBox(width: 14),
        Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title,
                style:
                    const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            const SizedBox(height: 4),
            Text(bytes != null ? 'Document reçu' : 'Aucun document (démo)',
                style: TextStyle(color: scheme.outline, fontSize: 12)),
          ]),
        ),
        if (bytes != null)
          TextButton.icon(
              onPressed: onTap,
              icon: const Icon(Icons.zoom_in_rounded, size: 18),
              label: const Text('Agrandir')),
      ]),
    );
  }
}
