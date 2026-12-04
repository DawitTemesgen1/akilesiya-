import 'package:amde_haymanot_abalat_guday/core/providers/user_provider.dart';
import 'package:amde_haymanot_abalat_guday/features/activities/presentation/admin_notes_screen.dart';
import 'package:amde_haymanot_abalat_guday/features/activities/presentation/private_space_screen.dart';
import 'package:amde_haymanot_abalat_guday/features/admin/presentation/post_management.dart';
import 'package:amde_haymanot_abalat_guday/features/admin/presentation/student_list.dart';
import 'package:amde_haymanot_abalat_guday/features/auth/presentation/auth_gate.dart';
import 'package:amde_haymanot_abalat_guday/features/auth/presentation/forgot_password_screen.dart';
import 'package:amde_haymanot_abalat_guday/features/auth/presentation/login_screen.dart';
import 'package:amde_haymanot_abalat_guday/features/auth/presentation/otp_verification_screen.dart';
import 'package:amde_haymanot_abalat_guday/features/auth/presentation/signup_screen.dart';
import 'package:amde_haymanot_abalat_guday/features/auth/presentation/splash_screen.dart';
import 'package:amde_haymanot_abalat_guday/features/auth/presentation/start_screen.dart';
import 'package:amde_haymanot_abalat_guday/features/home/presentation/home_screen.dart';
import 'package:amde_haymanot_abalat_guday/features/profile/presentation/settings_screen.dart';
import 'package:amde_haymanot_abalat_guday/features/system_admin/presentation/platform_analytics_screen.dart';
import 'package:amde_haymanot_abalat_guday/features/system_admin/presentation/system_admin_dashboard.dart';
import 'package:amde_haymanot_abalat_guday/features/system_admin/presentation/system_settings_screen.dart';
import 'package:amde_haymanot_abalat_guday/features/system_admin/presentation/system_user_detail.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Centralized GoRouter configuration with reactive auth guards.
class AppRouter {
  AppRouter._();

  static GoRouter create({
    required GlobalKey<NavigatorState> navigatorKey,
    required UserProvider userProvider,
  }) {
    return GoRouter(
      navigatorKey: navigatorKey,
      refreshListenable: userProvider,
      initialLocation: '/splash',
      routes: <RouteBase>[
        GoRoute(
          path: '/',
          builder: (context, state) => const AuthGate(),
        ),
        GoRoute(
          path: '/splash',
          builder: (context, state) => const SplashScreen(),
        ),
        GoRoute(
          path: '/start',
          builder: (context, state) => const StartScreen(),
        ),
        GoRoute(
          path: '/login',
          builder: (context, state) => const Login(),
        ),
        GoRoute(
          path: '/signup',
          builder: (context, state) => const SignUpScreen(),
        ),
        GoRoute(
          path: '/forgot-password',
          builder: (context, state) => const ForgotPasswordScreen(),
        ),
        GoRoute(
          path: '/otp-verify',
          builder: (context, state) {
            final extra = state.extra;
            if (extra is Map<String, dynamic>) {
              return OtpVerificationScreen(
                email: extra['email'] as String,
                password: extra['password'] as String?,
                isRegistration: (extra['isRegistration'] as bool?) ?? true,
              );
            } else if (extra is String) {
              return OtpVerificationScreen(
                email: extra,
                isRegistration: false,
              );
            }
            return const OtpVerificationScreen(
              email: '',
              isRegistration: false,
            );
          },
        ),
        GoRoute(
          path: '/home',
          builder: (context, state) => const HomeScreen(),
        ),
        GoRoute(
          path: '/settings',
          builder: (context, state) => const SettingsScreen(),
        ),
        GoRoute(
          path: '/admin/development-hub',
          builder: (context, state) => const MemberDevelopmentHubScreen(),
        ),
        GoRoute(
          path: '/admin/member-development/notes',
          builder: (context, state) {
            final user = state.extra as Map<String, dynamic>;
            return AdminMemberDevelopmentScreen(user: user);
          },
        ),
        GoRoute(
          path: '/admin/posts',
          builder: (context, state) => const AdminPostManagementScreen(),
        ),
        GoRoute(
          path: '/system-admin',
          builder: (context, state) => const SystemAdminDashboard(),
        ),
        GoRoute(
          path: '/system-admin/user-management',
          builder: (context, state) => const UserManagementScreen(),
        ),
        GoRoute(
          path: '/system-admin/user-details/:userId',
          builder: (context, state) {
            final userId = state.pathParameters['userId']!;
            return UserDetailsScreen(userId: userId);
          },
        ),
        GoRoute(
          path: '/system-admin/analytics',
          builder: (context, state) => const PlatformAnalyticsScreen(),
        ),
        GoRoute(
          path: '/system-admin/settings',
          builder: (context, state) => const SystemSettingsScreen(),
        ),
      ],
      redirect: (context, state) {
        final isLoggedIn = userProvider.isLoggedIn;
        final isLoading = userProvider.isLoading;

        if (isLoading) return null;
        if (state.uri.path == '/splash') return null;

        final isAuthPath = state.uri.path == '/login' ||
            state.uri.path == '/signup' ||
            state.uri.path == '/start' ||
            state.uri.path == '/otp-verify' ||
            state.uri.path == '/forgot-password';

        if (isLoggedIn && isAuthPath) return '/home';
        if (!isLoggedIn && !isAuthPath && state.uri.path != '/') {
          return '/login';
        }

        return null;
      },
      errorBuilder: (context, state) => Scaffold(
        appBar: AppBar(title: const Text('Page Not Found')),
        body: Center(child: Text('Error: ${state.error}')),
      ),
      debugLogDiagnostics: kDebugMode,
    );
  }
}
