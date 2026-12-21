import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/assistant/presentation/conversational_diagnostic_screen.dart';
import '../features/diagnostics/application/diagnostic_controller.dart';
import '../features/diagnostics/presentation/camera_scanner_screen.dart';
import '../features/diagnostics/presentation/critical_warning_screen.dart';
import '../features/diagnostics/presentation/device_selection_screen.dart';
import '../features/diagnostics/presentation/diagnostic_report_screen.dart';
import '../features/diagnostics/presentation/image_preview_screen.dart';
import '../features/diagnostics/presentation/questionnaire_screen.dart';
import '../features/diagnostics/presentation/safety_assessment_screen.dart';
import '../features/diagnostics/presentation/symptom_selection_screen.dart';
import '../features/handover/presentation/handover_report_screen.dart';
import '../features/history/presentation/history_screen.dart';
import '../features/home/presentation/home_dashboard_screen.dart';
import '../features/onboarding/presentation/onboarding_screen.dart';
import '../features/settings/presentation/settings_screen.dart';
import '../features/splash/presentation/splash_screen.dart';

/// RepairLens V2 GoRouter with unbypassable safety-gate redirect guard.
final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/splash',
    redirect: (context, state) {
      final path = state.uri.path;
      final session = ref.read(diagnosticControllerProvider);

      const gatedPaths = {
        '/diagnose/symptoms',
        '/diagnose/camera',
        '/diagnose/camera/preview',
        '/diagnose/questionnaire',
      };

      if (gatedPaths.contains(path)) {
        if (session.criticalStopTriggered) {
          return '/safety/critical';
        }
        if (!session.safetyCheckPassed) {
          return '/diagnose/safety-check';
        }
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
        builder: (_, _) => const CameraScannerScreen(showBottomNav: true),
      ),
      GoRoute(
        path: '/diagnose/device',
        builder: (_, _) => const DeviceSelectionScreen(),
      ),
      GoRoute(
        path: '/diagnose/safety-check',
        builder: (_, _) => const SafetyAssessmentScreen(),
      ),
      GoRoute(
        path: '/diagnose/symptoms',
        builder: (_, _) => const SymptomSelectionScreen(),
      ),
      GoRoute(
        path: '/diagnose/camera',
        builder: (_, _) => const CameraScannerScreen(),
      ),
      GoRoute(
        path: '/diagnose/camera/preview',
        builder: (_, _) => const ImagePreviewScreen(),
      ),
      GoRoute(
        path: '/diagnose/questionnaire',
        builder: (_, _) => const QuestionnaireScreen(),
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
    ],
  );
});
