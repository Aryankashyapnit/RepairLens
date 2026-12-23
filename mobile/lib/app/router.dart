import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/assistant/presentation/conversational_diagnostic_screen.dart';
import '../features/diagnostics/application/diagnostic_controller.dart';
import '../features/diagnostics/presentation/camera_scanner_screen.dart';
import '../features/diagnostics/presentation/critical_warning_screen.dart';
import '../features/diagnostics/presentation/diagnostic_report_screen.dart';
import '../features/handover/presentation/handover_report_screen.dart';
import '../features/history/presentation/history_screen.dart';
import '../features/home/presentation/home_dashboard_screen.dart';
import '../features/onboarding/presentation/onboarding_screen.dart';
import '../features/settings/presentation/about_screen.dart';
import '../features/settings/presentation/settings_screen.dart';
import '../features/splash/presentation/splash_screen.dart';

/// RepairLens V3 GoRouter:
/// - 3 top-level destinations: /home, /scan, /history
/// - Unified conversational assistant at /assistant
/// - Mandatory non-bypassable critical safety redirect
final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/splash',
    redirect: (context, state) {
      final path = state.uri.path;
      final session = ref.read(diagnosticControllerProvider);

      if (path == '/diagnose/report' && session.criticalStopTriggered) {
        return '/safety/critical';
      }
      return null;
    },
    routes: [
      GoRoute(path: '/splash', builder: (_, _) => const SplashScreen()),
      GoRoute(path: '/onboarding', builder: (_, _) => const OnboardingScreen()),
      GoRoute(path: '/home', builder: (_, _) => const HomeDashboardScreen()),
      GoRoute(
        path: '/assistant',
        builder: (_, _) => const ConversationalDiagnosticScreen(),
      ),
      GoRoute(
        path: '/scan',
        builder: (_, state) => CameraScannerScreen(
          showBottomNav: true,
          initialMode: state.uri.queryParameters['mode'] ?? 'device',
        ),
      ),
      GoRoute(
        path: '/diagnose/report',
        builder: (_, _) => const DiagnosticReportScreen(),
      ),
      GoRoute(
        path: '/safety/critical',
        builder: (_, _) => const CriticalSafetyWarningScreen(),
      ),
      GoRoute(
        path: '/report/handover',
        builder: (_, _) => const HandoverReportScreen(),
      ),
      GoRoute(path: '/history', builder: (_, _) => const HistoryScreen()),
      GoRoute(path: '/settings', builder: (_, _) => const SettingsScreen()),
      GoRoute(path: '/about', builder: (_, _) => const AboutScreen()),
    ],
  );
});
