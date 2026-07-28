import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/colors.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/fade_slide_in.dart';
import '../../../core/widgets/notification_tile.dart';
import '../../../core/widgets/skeleton.dart';
import '../../dashboard/widgets/stat_card.dart';
import '../../../models/notification_model.dart';
import '../../../models/user_role.dart';
import '../../auth/providers/auth_provider.dart';
import '../../budgets/screens/budget_detail_screen.dart';
import '../../dashboard/widgets/dashboard_shell.dart';
import '../../employees/screens/employee_form_screen.dart';
import '../../expenses/screens/expense_detail_screen.dart';
import '../providers/notification_provider.dart';

class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  String _filter = 'Toutes';

  static const _employeeNav = [
    NavItem(
        icon: Icons.dashboard_outlined,
        selectedIcon: Icons.dashboard_rounded,
        label: 'Tableau de bord',
        route: '/employee/dashboard'),
    NavItem(
        icon: Icons.receipt_long_outlined,
        selectedIcon: Icons.receipt_long_rounded,
        label: 'Mes dépenses',
        route: '/employee/expenses'),
    NavItem(
        icon: Icons.notifications_none_rounded,
        selectedIcon: Icons.notifications_rounded,
        label: 'Notifications',
        route: '/notifications'),
  ];

  static const _ceoNav = [
    NavItem(
        icon: Icons.dashboard_outlined,
        selectedIcon: Icons.dashboard_rounded,
        label: 'Tableau de bord',
        route: '/ceo/dashboard'),
    NavItem(
        icon: Icons.people_outline_rounded,
        selectedIcon: Icons.people_rounded,
        label: 'Employés',
        route: '/ceo/employees'),
    NavItem(
        icon: Icons.pie_chart_outline_rounded,
        selectedIcon: Icons.pie_chart_rounded,
        label: 'Budgets',
        route: '/ceo/budgets'),
    NavItem(
        icon: Icons.receipt_long_outlined,
        selectedIcon: Icons.receipt_long_rounded,
        label: 'Dépenses à valider',
        route: '/ceo/expenses/pending'),
    NavItem(
        icon: Icons.notifications_none_rounded,
        selectedIcon: Icons.notifications_rounded,
        label: 'Notifications',
        route: '/notifications'),
  ];

  static const _superAdminNav = [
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

  List<NavItem> _navItemsForRole(UserRole? role) {
    switch (role) {
      case UserRole.employee:
        return _employeeNav;
      case UserRole.admin:
        return _ceoNav;
      case UserRole.superAdmin:
        return _superAdminNav;
      case null:
        return const [];
    }
  }

  String _typeLabel(NotificationType type) {
    switch (type) {
      case NotificationType.expenseCreated:
        return 'Nouvelles dépenses';
      case NotificationType.budgetNearLimit:
        return 'Budgets proches';
      case NotificationType.budgetExceeded:
        return 'Budgets dépassés';
      case NotificationType.expenseApproved:
        return 'Dépenses validées';
      case NotificationType.expenseRejected:
        return 'Dépenses rejetées';
      case NotificationType.employeeProfileUpdated:
        return 'Profils modifiés';
    }
  }

  Future<void> _handleTap(NotificationModel n, String userId) async {
    await ref.read(notificationRepositoryProvider).markAsRead(n.id);
    ref.invalidate(myNotificationsProvider(userId));
    if (!mounted || n.relatedId == null) return;

    switch (n.type) {
      case NotificationType.expenseCreated:
      case NotificationType.expenseApproved:
      case NotificationType.expenseRejected:
        showExpenseDetailDrawer(context, n.relatedId!);
      case NotificationType.employeeProfileUpdated:
        showEmployeeFormModal(context, employeeId: n.relatedId!);
      case NotificationType.budgetNearLimit:
      case NotificationType.budgetExceeded:
        showBudgetDetailDrawer(context, n.relatedId!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authControllerProvider).user;
    final userId = user?.id ?? '';
    final notificationsAsync = ref.watch(myNotificationsProvider(userId));

    return DashboardShell(
      title: 'Notifications',
      subtitle: 'Restez informé de ce qui vous concerne',
      navItems: _navItemsForRole(user?.role),
      currentRoute: '/notifications',
      body: notificationsAsync.when(
        loading: () => const ListPageSkeleton(statCount: 4, itemCount: 5),
        error: (e, st) => Center(child: Text('Erreur : $e')),
        data: (notifications) {
          if (notifications.isEmpty) {
            return const EmptyState(
                icon: Icons.notifications_none_rounded,
                title: 'Aucune notification',
                subtitle: 'Vous êtes à jour !');
          }

          final unread = notifications.where((n) => !n.isRead).length;
          final today = notifications.where((n) {
            final now = DateTime.now();
            return n.createdAt.year == now.year &&
                n.createdAt.month == now.month &&
                n.createdAt.day == now.day;
          }).length;
          final thisWeek = notifications
              .where((n) => DateTime.now().difference(n.createdAt).inDays < 7)
              .length;

          final filtered = notifications.where((n) {
            if (_filter == 'Toutes') return true;
            if (_filter == 'Non lues') return !n.isRead;
            return _typeLabel(n.type) == _filter;
          }).toList();

          final types = notifications.map((n) => _typeLabel(n.type)).toSet();
          final isWide = MediaQuery.of(context).size.width > 700;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: () async {
                      await ref
                          .read(notificationRepositoryProvider)
                          .markAllAsRead(userId);
                      ref.invalidate(myNotificationsProvider(userId));
                    },
                    icon: const Icon(Icons.done_all_rounded, size: 18),
                    label: const Text('Tout marquer comme lu'),
                  ),
                ),
                FadeSlideIn(
                  child: GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: isWide ? 4 : 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 1.5,
                    children: [
                      StatCard(
                          label: 'Non lues',
                          value: unread,
                          icon: Icons.mark_email_unread_rounded,
                          color: AppColors.primary),
                      StatCard(
                          label: "Aujourd'hui",
                          value: today,
                          icon: Icons.today_rounded,
                          color: AppColors.info),
                      StatCard(
                          label: 'Cette semaine',
                          value: thisWeek,
                          icon: Icons.calendar_view_week_rounded,
                          color: AppColors.warning),
                      StatCard(
                          label: 'Total',
                          value: notifications.length,
                          icon: Icons.all_inbox_rounded,
                          color: AppColors.success),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                FadeSlideIn(
                  delay: const Duration(milliseconds: 60),
                  child: SizedBox(
                    height: 40,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        for (final f in ['Toutes', 'Non lues', ...types])
                          Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ChoiceChip(
                                  label: Text(f),
                                  selected: _filter == f,
                                  onSelected: (_) =>
                                      setState(() => _filter = f)))
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                if (filtered.isEmpty)
                  const Padding(
                      padding: EdgeInsets.only(top: 40),
                      child: EmptyState(
                          icon: Icons.filter_alt_off_rounded,
                          title: 'Aucune notification pour ce filtre'))
                else
                  for (var i = 0; i < filtered.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: FadeSlideIn(
                        delay: Duration(milliseconds: 40 * i),
                        child: Dismissible(
                          key: ValueKey(filtered[i].id),
                          direction: filtered[i].isRead
                              ? DismissDirection.none
                              : DismissDirection.startToEnd,
                          confirmDismiss: (direction) async {
                            await ref
                                .read(notificationRepositoryProvider)
                                .markAsRead(filtered[i].id);
                            ref.invalidate(myNotificationsProvider(userId));
                            return false;
                          },
                          background: Container(
                            alignment: Alignment.centerLeft,
                            padding: const EdgeInsets.only(left: 20),
                            decoration: BoxDecoration(
                                color: AppColors.success.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(12)),
                            child: const Row(children: [
                              Icon(Icons.done_rounded,
                                  color: AppColors.success),
                              SizedBox(width: 8),
                              Text('Marquer comme lu',
                                  style: TextStyle(
                                      color: AppColors.success,
                                      fontWeight: FontWeight.w600))
                            ]),
                          ),
                          child: NotificationTile(
                              notification: filtered[i],
                              onTap: () => _handleTap(filtered[i], userId)),
                        ),
                      ),
                    ),
              ],
            ),
          );
        },
      ),
    );
  }
}
