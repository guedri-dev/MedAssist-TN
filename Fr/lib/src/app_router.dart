import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:medassist_tn/src/presentation/auth/auth_page.dart';
import 'package:medassist_tn/src/presentation/auth/forgot_password_page.dart';
import 'package:medassist_tn/src/presentation/auth/code_verification_page.dart';
import 'package:medassist_tn/src/presentation/auth/reset_password_page.dart';
import 'package:medassist_tn/src/presentation/auth/auth_providers.dart';
import 'package:medassist_tn/src/presentation/appointments/appointments_page.dart';
import 'package:medassist_tn/src/presentation/dashboard/dashboard_page.dart';
import 'package:medassist_tn/src/presentation/medications/medications_page.dart';
import 'package:medassist_tn/src/presentation/onboarding/onboarding_appointments_page.dart';
import 'package:medassist_tn/src/presentation/onboarding/onboarding_medications_page.dart';
import 'package:medassist_tn/src/presentation/onboarding/onboarding_profile_page.dart';
import 'package:medassist_tn/src/presentation/onboarding/onboarding_providers.dart';
import 'package:medassist_tn/src/presentation/profile/profile_page.dart';
import 'package:medassist_tn/src/presentation/admin/admin_page.dart';
import 'package:medassist_tn/src/presentation/admin/admin_dashboard_page.dart';
import 'package:medassist_tn/src/presentation/admin/admin_data_page.dart';
import 'package:medassist_tn/src/presentation/notifications/notifications_page.dart';
import 'package:medassist_tn/src/presentation/heart/heart_bpm_page.dart';
import 'package:medassist_tn/src/presentation/steps/pedometer_page.dart';
import 'package:medassist_tn/src/presentation/ocr/ocr_scan_page.dart';
import 'package:medassist_tn/src/presentation/chat/chat_page.dart';
import 'package:medassist_tn/src/presentation/settings/settings_page.dart';
import 'package:medassist_tn/src/presentation/splash/splash_page.dart';
import 'package:medassist_tn/src/presentation/stats/stats_page.dart';
import 'package:medassist_tn/src/presentation/data/data_providers.dart';

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/splash',
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashPage(),
      ),
      GoRoute(
        path: '/onboarding/profile',
        builder: (context, state) => const OnboardingProfilePage(),
      ),
      GoRoute(
        path: '/onboarding/medications',
        builder: (context, state) => const OnboardingMedicationsPage(),
      ),
      GoRoute(
        path: '/onboarding/appointments',
        builder: (context, state) => const OnboardingAppointmentsPage(),
      ),
      GoRoute(
        path: '/auth',
        builder: (context, state) => const AuthPage(),
      ),
      GoRoute(
        path: '/forgot-password',
        builder: (context, state) => const ForgotPasswordPage(),
      ),
      GoRoute(
        path: '/verify-code',
        builder: (context, state) {
          final email = state.uri.queryParameters['email'] ?? '';
          return CodeVerificationPage(email: email);
        },
      ),
      GoRoute(
        path: '/reset-password',
        builder: (context, state) {
          final email = state.uri.queryParameters['email'] ?? '';
          final vt = state.uri.queryParameters['vt'] ?? '';
          return ResetPasswordPage(email: email, verificationToken: vt);
        },
      ),
      GoRoute(
        path: '/dashboard',
        builder: (context, state) => const DashboardPage(),
      ),
      GoRoute(
        path: '/medications',
        builder: (context, state) => const MedicationsPage(),
      ),
      GoRoute(
        path: '/appointments',
        builder: (context, state) => const AppointmentsPage(),
      ),
      GoRoute(
        path: '/profile',
        builder: (context, state) => const ProfilePage(),
      ),
      GoRoute(
        path: '/notifications',
        builder: (context, state) => const NotificationsPage(),
      ),
      GoRoute(
        path: '/heart-bpm',
        builder: (context, state) => const HeartBpmPage(),
      ),
      GoRoute(
        path: '/pedometer',
        builder: (context, state) => const PedometerPage(),
      ),
      GoRoute(
        path: '/ocr',
        builder: (context, state) => const OcrScanPage(),
      ),
      GoRoute(
        path: '/chat',
        builder: (context, state) => const ChatPage(),
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsPage(),
      ),
      GoRoute(
        path: '/stats',
        builder: (context, state) => const StatsPage(),
      ),
      GoRoute(
        path: '/admin',
        redirect: (context, state) => '/admin/dashboard',
      ),
      GoRoute(
        path: '/admin/dashboard',
        builder: (context, state) => const AdminDashboardPage(),
      ),
      GoRoute(
        path: '/admin/users',
        builder: (context, state) => const AdminPage(),
      ),
      GoRoute(
        path: '/admin/data',
        builder: (context, state) => const AdminDataPage(),
      ),
    ],
    redirect: (context, state) async {
      final token = await ref.read(authRepositoryProvider).getToken();
      bool onboardingCompleted =
          await ref.read(onboardingStorageProvider).isCompleted();

      final goingToAdmin = state.matchedLocation == '/admin' ||
          state.matchedLocation.startsWith('/admin/');

      final goingToAuth = state.matchedLocation == '/auth';
      final goingToForgotPassword = state.matchedLocation == '/forgot-password';
      final goingToVerifyCode = state.matchedLocation == '/verify-code';
      final goingToResetPassword = state.matchedLocation == '/reset-password';
      final goingToSplash = state.matchedLocation == '/splash';
      final goingToOnboarding = state.matchedLocation.startsWith('/onboarding');
      if (token == null || token.isEmpty) {
        if (goingToAuth ||
            goingToForgotPassword ||
            goingToVerifyCode ||
            goingToResetPassword ||
            goingToSplash) return null;
        return '/auth';
      }

      if (goingToAdmin) {
        try {
          final me = await ref.read(userApiProvider).me(token: token);
          final role = (me.data?.role ?? 'USER').toUpperCase();
          if (role != 'ADMIN') return '/dashboard';
        } catch (_) {
          return '/dashboard';
        }
      }

      if (!onboardingCompleted && !goingToOnboarding) {
        return '/onboarding/profile';
      }

      if (onboardingCompleted && goingToOnboarding) {
        return '/dashboard';
      }

      if (goingToAuth || goingToForgotPassword || goingToSplash) {
        return '/dashboard';
      }
      return null;
    },
  );
});
