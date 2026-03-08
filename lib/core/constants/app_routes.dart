import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/auth/presentation/providers/auth_provider.dart';
import '../../features/dashboard/presentation/screens/dashboard_screen.dart';
import '../../features/analysis/presentation/screens/analysis_screen.dart';
import '../../features/suppliers/presentation/screens/suppliers_screen.dart';
import '../../features/suppliers/presentation/screens/supplier_detail_screen.dart';
import '../../features/carbon/presentation/screens/carbon_screen.dart';
import '../../features/marketplace/presentation/screens/marketplace_screen.dart';
import '../../features/advisor/presentation/screens/advisor_screen.dart';
import '../../shared/widgets/main_shell.dart';

class AppRoutes {
  static const String login = '/login';
  static const String register = '/register';
  static const String dashboard = '/dashboard';
  static const String analysis = '/analysis';
  static const String suppliers = '/suppliers';
  static const String supplierDetail = '/suppliers/:id';
  static const String carbon = '/carbon';
  static const String marketplace = '/marketplace';
  static const String advisor = '/advisor';
}

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: AppRoutes.login,
    redirect: (context, state) {
      final isLoggedIn = authState.value != null;
      final isAuthRoute = state.matchedLocation == AppRoutes.login ||
          state.matchedLocation == AppRoutes.register;

      if (!isLoggedIn && !isAuthRoute) return AppRoutes.login;
      if (isLoggedIn && isAuthRoute) return AppRoutes.dashboard;
      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.register,
        builder: (context, state) => const RegisterScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) => MainShell(child: child),
        routes: [
          GoRoute(
            path: AppRoutes.dashboard,
            builder: (context, state) => const DashboardScreen(),
          ),
          GoRoute(
            path: AppRoutes.analysis,
            builder: (context, state) => const AnalysisScreen(),
          ),
          GoRoute(
            path: AppRoutes.suppliers,
            builder: (context, state) => const SuppliersScreen(),
          ),
          GoRoute(
            path: AppRoutes.supplierDetail,
            builder: (context, state) =>
                SupplierDetailScreen(id: state.pathParameters['id']!),
          ),
          GoRoute(
            path: AppRoutes.carbon,
            builder: (context, state) => const CarbonScreen(),
          ),
          GoRoute(
            path: AppRoutes.marketplace,
            builder: (context, state) => const MarketplaceScreen(),
          ),
          GoRoute(
            path: AppRoutes.advisor,
            builder: (context, state) => const AdvisorScreen(),
          ),
        ],
      ),
    ],
  );
});
