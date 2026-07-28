import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/localization/app_strings.dart';
import '../../../core/widgets/avatar.dart';
import '../../../core/widgets/global_search_field.dart';
import '../../../core/widgets/notification_bell_button.dart';
import '../../../core/widgets/theme_toggle_button.dart';
import '../../../core/widgets/translate_button.dart';
import '../../../features/auth/providers/auth_provider.dart';
import '../../../core/widgets/confirmation_dialog.dart';
import '../../../features/profile/screens/profile_screen.dart';

class NavItem {
  final IconData icon;
  final IconData? selectedIcon;
  final String label;
  final String route;

  const NavItem(
      {required this.icon,
      this.selectedIcon,
      required this.label,
      required this.route});
}

class DashboardShell extends ConsumerStatefulWidget {
  final String title;
  final String subtitle;
  final List<NavItem> navItems;
  final String currentRoute;
  final Widget body;
  final Widget? floatingAction;

  const DashboardShell({
    super.key,
    required this.title,
    required this.subtitle,
    required this.navItems,
    required this.currentRoute,
    required this.body,
    this.floatingAction,
  });

  @override
  ConsumerState<DashboardShell> createState() => _DashboardShellState();
}

class _DashboardShellState extends ConsumerState<DashboardShell> {
  bool _collapsed = false;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 1000;
        final scheme = Theme.of(context).colorScheme;

        if (!isWide) {
          return Scaffold(
            drawer: Drawer(
                child: _Sidebar(
                    collapsed: false,
                    navItems: widget.navItems,
                    currentRoute: widget.currentRoute,
                    onToggleCollapse: null)),
            appBar: AppBar(
              title: Text(widget.title),
              actions: [
                const TranslateButton(),
                const ThemeToggleButton(),
                const NotificationBellButton(),
                IconButton(
                    icon: const Icon(Icons.person_outline_rounded),
                    onPressed: () => showProfileDrawer(context)),
                const SizedBox(width: 4),
              ],
            ),
            body: SafeArea(child: widget.body),
            floatingActionButton: widget.floatingAction,
          );
        }

        return Scaffold(
          body: Row(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 260),
                curve: Curves.easeInOut,
                width: _collapsed ? 84 : 264,
                child: _Sidebar(
                  collapsed: _collapsed,
                  navItems: widget.navItems,
                  currentRoute: widget.currentRoute,
                  onToggleCollapse: () =>
                      setState(() => _collapsed = !_collapsed),
                ),
              ),
              Expanded(
                child: Column(
                  children: [
                    _TopBar(title: widget.title, subtitle: widget.subtitle),
                    Expanded(
                      child: Container(
                        color: scheme.brightness == Brightness.light
                            ? const Color(0xFFF7F7FB)
                            : Colors.transparent,
                        child: widget.body,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          floatingActionButton: widget.floatingAction,
        );
      },
    );
  }
}

class _Sidebar extends ConsumerWidget {
  final bool collapsed;
  final List<NavItem> navItems;
  final String currentRoute;
  final VoidCallback? onToggleCollapse;

  const _Sidebar(
      {required this.collapsed,
      required this.navItems,
      required this.currentRoute,
      required this.onToggleCollapse});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      color: scheme.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                      color: scheme.primary,
                      borderRadius: BorderRadius.circular(11)),
                  child: const Icon(Icons.account_balance_wallet_rounded,
                      color: Colors.white, size: 20),
                ),
                if (!collapsed) ...[
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('FinancialHub',
                            style: TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 16)),
                        Text('Admin Dashboard',
                            style: TextStyle(fontSize: 11.5)),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                for (final item in navItems)
                  _SidebarTile(
                      item: item,
                      collapsed: collapsed,
                      currentRoute: currentRoute)
              ],
            ),
          ),
          if (onToggleCollapse != null)
            Padding(
              padding: const EdgeInsets.all(12),
              child: TextButton.icon(
                onPressed: onToggleCollapse,
                icon: Icon(collapsed
                    ? Icons.chevron_right_rounded
                    : Icons.chevron_left_rounded),
                label: Text(collapsed ? '' : 'Réduire'),
              ),
            ),
        ],
      ),
    );
  }
}

class _SidebarTile extends ConsumerWidget {
  final NavItem item;
  final bool collapsed;
  final String currentRoute;

  const _SidebarTile(
      {required this.item,
      required this.collapsed,
      required this.currentRoute});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final selected = currentRoute == item.route;
    final label = AppStrings.of(ref, item.label);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
            color: selected ? scheme.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(12)),
        child: ListTile(
          onTap: () => context.go(item.route),
          leading: Icon(selected ? (item.selectedIcon ?? item.icon) : item.icon,
              color: selected ? Colors.white : scheme.onSurfaceVariant,
              size: 21),
          title: collapsed
              ? null
              : Text(label,
                  style: TextStyle(
                      color: selected ? Colors.white : scheme.onSurface,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                      fontSize: 14.5)),
          dense: true,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }
}

class _TopBar extends ConsumerWidget {
  final String title;
  final String subtitle;

  const _TopBar({required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authControllerProvider).user;
    final scheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 18),
      decoration: BoxDecoration(
          color: scheme.surface,
          border: Border(
              bottom:
                  BorderSide(color: scheme.outlineVariant.withOpacity(0.4)))),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(AppStrings.of(ref, title),
                    style: const TextStyle(
                        fontSize: 21, fontWeight: FontWeight.bold)),
                const SizedBox(height: 2),
                Text(AppStrings.of(ref, subtitle),
                    style: TextStyle(color: scheme.outline, fontSize: 12.5)),
              ],
            ),
          ),
          const SizedBox(width: 260, child: GlobalSearchField()),
          const SizedBox(width: 16),
          const NotificationBellButton(),
          const SizedBox(width: 4),
          const TranslateButton(),
          const SizedBox(width: 4),
          const ThemeToggleButton(),
          const SizedBox(width: 8),
          InkWell(
            borderRadius: BorderRadius.circular(24),
            onTap: () => showProfileDrawer(context),
            child: Row(
              children: [
                Avatar(fullName: user?.fullName ?? '?', radius: 18),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(user?.fullName ?? '',
                        style: const TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 13)),
                    Text(user?.email ?? '',
                        style: TextStyle(color: scheme.outline, fontSize: 11)),
                  ],
                ),
                const SizedBox(width: 6),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Déconnexion',
            onPressed: () async {
              final confirmed = await ConfirmationDialog.show(
                context,
                title: 'Se déconnecter',
                message: 'Voulez-vous vraiment vous déconnecter ?',
                confirmLabel: 'Se déconnecter',
                isDestructive: true,
              );
              if (confirmed) {
                await ref.read(authControllerProvider.notifier).logout();
                if (context.mounted) context.go('/login');
              }
            },
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),
    );
  }
}
