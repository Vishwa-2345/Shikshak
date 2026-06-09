import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shikshak_setu/features/ask_ai/screens/ask_ai_screen.dart';
import 'package:shikshak_setu/features/classroom_mirror/screens/mirror_screen.dart';
import 'package:shikshak_setu/features/dashboard/screens/dashboard_screen.dart';
import 'package:shikshak_setu/features/dashboard/providers/dashboard_provider.dart';
import 'package:shikshak_setu/features/onboarding/screens/language_selection_screen.dart';
import 'package:shikshak_setu/features/onboarding/screens/profile_setup_screen.dart';
import 'package:shikshak_setu/features/onboarding/screens/sign_in_screen.dart';
import 'package:shikshak_setu/features/onboarding/screens/splash_screen.dart';
import 'package:shikshak_setu/features/onboarding/screens/welcome_screen.dart';
import 'package:shikshak_setu/features/peer_cluster/screens/cluster_screen.dart';
import 'package:shikshak_setu/features/progress/screens/progress_screen.dart';
import 'package:shikshak_setu/features/settings/screens/settings_screen.dart';
import 'package:shikshak_setu/features/diagnostics/screens/diagnostics_screen.dart';
import 'package:shikshak_setu/features/quiz/screens/quiz_screen.dart';
import 'package:shikshak_setu/features/gaps/screens/gaps_screen.dart';
import 'package:shikshak_setu/features/confirmation/screens/confirmation_screen.dart';
import 'package:shikshak_setu/features/remediation/screens/remediation_screen.dart';
import 'package:shikshak_setu/shared/layout/app_scaffold.dart';

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/splash',
    routes: [
      GoRoute(path: '/splash', builder: (_, _) => const SplashScreen()),
      GoRoute(
        path: '/onboarding/language',
        builder: (_, _) => const LanguageSelectionScreen(),
      ),
      GoRoute(
        path: '/onboarding/profile',
        builder: (_, _) => const ProfileSetupScreen(),
      ),
      GoRoute(path: '/landing', builder: (_, _) => const LandingScreen()),
      GoRoute(path: '/signin', builder: (_, _) => const SignInScreen()),
      StatefulShellRoute.indexedStack(
        builder: (_, _, navigationShell) {
          final lang = ref.watch(teacherProvider).language;
          return AppScaffold(
            currentIndex: navigationShell.currentIndex,
            lang: lang,
            child: navigationShell,
            onTabChange: (i) => navigationShell.goBranch(i),
          );
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                builder: (_, _) => const DashboardScreen(),
                routes: [
                  GoRoute(
                    path: 'diagnostics',
                    builder: (_, _) => const DiagnosticsScreen(),
                  ),
                  GoRoute(path: 'quiz', builder: (_, _) => const QuizScreen()),
                  GoRoute(path: 'gaps', builder: (_, _) => const GapsScreen()),
                  GoRoute(
                    path: 'confirmation',
                    builder: (_, _) => const ConfirmationScreen(),
                  ),
                  GoRoute(
                    path: 'remediation',
                    builder: (_, _) => const RemediationScreen(),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/ask', builder: (_, _) => const AskAIScreen()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/cluster',
                builder: (_, _) => const ClusterScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/mirror', builder: (_, _) => const MirrorScreen()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/progress',
                builder: (_, _) => const ProgressScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(path: '/settings', builder: (_, _) => const SettingsScreen()),
    ],
  );
});

class App extends ConsumerWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    return MaterialApp.router(
      title: 'Shikshak-Setu',
      debugShowCheckedModeBanner: false,
      routerConfig: router,
    );
  }
}
