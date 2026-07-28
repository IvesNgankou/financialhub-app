import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/providers/auth_provider.dart';
import '../../models/user_role.dart';
import 'theme_toggle_button.dart';
import 'translate_button.dart';
import '../localization/app_strings.dart';

class AppBackBar extends ConsumerWidget implements PreferredSizeWidget {
  final String title;
  final List<Widget>? actions;

  const AppBackBar({super.key, required this.title, this.actions});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  String _homeForRole(UserRole? role) {
    switch (role) {
      case UserRole.superAdmin:
        return '/super-admin/dashboard';
      case UserRole.admin:
        return '/ceo/dashboard';
      case UserRole.employee:
        return '/employee/dashboard';
      case null:
        return '/login';
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppBar(
      title: Text(AppStrings.of(ref, title)),
      actions: [
        ...?actions,
        const TranslateButton(),
        const ThemeToggleButton(),
        const SizedBox(width: 4),
      ],
      leading: IconButton(
        tooltip: 'Retour',
        icon: const Icon(Icons.arrow_back_rounded),
        onPressed: () {
          if (context.canPop()) {
            context.pop();
          } else {
            final role = ref.read(authControllerProvider).user?.role;
            context.go(_homeForRole(role));
          }
        },
      ),
    );
  }
}
