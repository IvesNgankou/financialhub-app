import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/auth/providers/auth_provider.dart';
import '../features/auth/screens/login_screen.dart';
import '../features/auth/screens/register_screen.dart';
import '../features/auth/screens/splash_screen.dart';
import '../features/budgets/screens/budgets_screen.dart';
import '../features/company/screens/companies_screen.dart';
import '../features/dashboard/screens/ceo_dashboard_screen.dart';
import '../features/dashboard/screens/employee_dashboard_screen.dart';
import '../features/dashboard/screens/super_admin_dashboard_screen.dart';
import '../features/employees/screens/employees_screen.dart';
import '../features/expenses/screens/my_expenses_screen.dart';
import '../features/expenses/screens/pending_expenses_screen.dart';
import '../features/notifications/screens/notifications_screen.dart';
import '../features/auth/screens/force_password_change_screen.dart';
import '../features/verification/screens/activation_requests_screen.dart';
import '../models/user_role.dart';

/// Transition standard fondu + léger glissement vertical, utilisée partout.
CustomTransitionPage<void> buildPageWithTransition({
  required GoRouterState state,
  required Widget child,
}) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 320),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final fade = CurvedAnimation(parent: animation, curve: Curves.easeOut);
      final slide =
          Tween<Offset>(begin: const Offset(0, 0.03), end: Offset.zero).animate(
              CurvedAnimation(parent: animation, curve: Curves.easeOutCubic));
      return FadeTransition(
        opacity: fade,
        child: SlideTransition(position: slide, child: child),
      );
    },
  );
}

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: GoRouterRefreshNotifier(ref),
    redirect: (context, state) {
      final authState = ref.read(authControllerProvider);
      final isSplash = state.matchedLocation == '/splash';
      final isAuthPage = state.matchedLocation == '/login' ||
          state.matchedLocation == '/register';
      final isLoggedIn = authState.user != null;
      final isForcePasswordChange =
          state.matchedLocation == '/super-admin/force-password-change';

      if (isSplash) return null;

      if (!isLoggedIn && !isAuthPage) return '/login';
      if (isLoggedIn && isAuthPage) return _homeForRole(authState.user!.role);

      if (isLoggedIn &&
          authState.user!.mustChangePassword &&
          !isForcePasswordChange) {
        return '/super-admin/force-password-change';
      }
      if (isLoggedIn &&
          !authState.user!.mustChangePassword &&
          isForcePasswordChange) {
        return _homeForRole(authState.user!.role);
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/',
        redirect: (context, state) => '/splash',
      ),
      GoRoute(
        path: '/splash',
        pageBuilder: (context, state) =>
            buildPageWithTransition(state: state, child: const SplashScreen()),
      ),
      GoRoute(
        path: '/login',
        pageBuilder: (context, state) => buildPageWithTransition(
          state: state,
          child: LoginScreen(
            initialEmail: state.uri.queryParameters['email'],
          ),
        ),
      ),
      GoRoute(
        path: '/register',
        pageBuilder: (context, state) => buildPageWithTransition(
          state: state,
          child: RegisterScreen(
            initialEmail: state.uri.queryParameters['email'],
            initialCompanyName: state.uri.queryParameters['entreprise'],
          ),
        ),
      ),
      GoRoute(
        path: '/super-admin/force-password-change',
        pageBuilder: (context, state) => buildPageWithTransition(
            state: state, child: const ForcePasswordChangeScreen()),
      ),

      // ---- Super Admin ----
      GoRoute(
        path: '/super-admin/dashboard',
        pageBuilder: (context, state) => buildPageWithTransition(
            state: state, child: const SuperAdminDashboardScreen()),
      ),
      GoRoute(
        path: '/super-admin/companies',
        pageBuilder: (context, state) => buildPageWithTransition(
            state: state, child: const CompaniesScreen()),
      ),
      GoRoute(
        path: '/super-admin/activation-requests',
        pageBuilder: (context, state) => buildPageWithTransition(
            state: state, child: const ActivationRequestsScreen()),
      ),
      // ---- CEO / Admin ----
      GoRoute(
        path: '/ceo/dashboard',
        pageBuilder: (context, state) => buildPageWithTransition(
            state: state, child: const CeoDashboardScreen()),
      ),
      GoRoute(
        path: '/ceo/employees',
        pageBuilder: (context, state) => buildPageWithTransition(
            state: state, child: const EmployeesScreen()),
      ),
      GoRoute(
        path: '/ceo/budgets',
        pageBuilder: (context, state) =>
            buildPageWithTransition(state: state, child: const BudgetsScreen()),
      ),
      GoRoute(
        path: '/ceo/expenses/pending',
        pageBuilder: (context, state) => buildPageWithTransition(
            state: state, child: const PendingExpensesScreen()),
      ),

      // ---- Employé ----
      GoRoute(
        path: '/employee/dashboard',
        pageBuilder: (context, state) => buildPageWithTransition(
            state: state, child: const EmployeeDashboardScreen()),
      ),
      GoRoute(
        path: '/employee/expenses',
        pageBuilder: (context, state) => buildPageWithTransition(
            state: state, child: const MyExpensesScreen()),
      ),

      // ---- Communs à tous les rôles ----
      GoRoute(
        path: '/notifications',
        pageBuilder: (context, state) => buildPageWithTransition(
            state: state, child: const NotificationsScreen()),
      ),
    ],
  );
});

String _homeForRole(UserRole role) {
  switch (role) {
    case UserRole.superAdmin:
      return '/super-admin/dashboard';
    case UserRole.admin:
      return '/ceo/dashboard';
    case UserRole.employee:
      return '/employee/dashboard';
  }
}

/// Permet à GoRouter de réagir aux changements d'état d'authentification.
class GoRouterRefreshNotifier extends ChangeNotifier {
  GoRouterRefreshNotifier(this.ref) {
    ref.listen(authControllerProvider, (_, __) => notifyListeners());
  }
  final Ref ref;
}
