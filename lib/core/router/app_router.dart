import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/auth_providers.dart';
import '../../features/auth/login_screen.dart';
import '../../features/auth/onboarding_providers.dart';
import '../../features/auth/onboarding_screen.dart';
import '../../features/auth/splash_screen.dart';
import '../../features/entry/home_screen.dart';
import '../../features/heatmap/heatmap_screen.dart';
import '../../features/review/review_screen.dart';
import '../../features/settings/settings_screen.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    refreshListenable: _AuthChangeNotifier(ref),
    redirect: (context, state) {
      final auth = ref.read(authStateProvider);
      final onboardingDone = ref.read(onboardingDoneProvider);
      final loggingIn = state.matchedLocation == '/login';
      final onSplash = state.matchedLocation == '/';
      final onOnboarding = state.matchedLocation == '/onboarding';

      return auth.when(
        data: (user) {
          if (user != null) {
            if (loggingIn || onSplash || onOnboarding) return '/home';
            return null;
          }
          if (!onboardingDone) {
            return onOnboarding ? null : '/onboarding';
          }
          return loggingIn ? null : '/login';
        },
        loading: () => onSplash ? null : '/',
        error: (_, _) => '/login',
      );
    },
    routes: [
      GoRoute(path: '/', builder: (_, _) => const SplashScreen()),
      GoRoute(path: '/login', builder: (_, _) => const LoginScreen()),
      GoRoute(
        path: '/onboarding',
        builder: (_, _) => const OnboardingScreen(),
      ),
      GoRoute(path: '/home', builder: (_, _) => const HomeScreen()),
      GoRoute(path: '/heatmap', builder: (_, _) => const HeatmapScreen()),
      GoRoute(path: '/review', builder: (_, _) => const ReviewScreen()),
      GoRoute(path: '/settings', builder: (_, _) => const SettingsScreen()),
    ],
  );
});

class _AuthChangeNotifier extends ChangeNotifier {
  _AuthChangeNotifier(this._ref) {
    _ref.listen(authStateProvider, (_, _) => notifyListeners());
  }

  final Ref _ref;
}
