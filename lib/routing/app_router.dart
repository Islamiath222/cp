import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../features/auth/splash_screen_v2.dart';
import '../features/auth/role_selection_screen_v2.dart';
import '../features/auth/auth_screen.dart';
import '../features/auth/location_setup_screen.dart';
import '../features/customer/customer_dashboard.dart';
import '../features/craftsman/craftsman_dashboard.dart';
import '../features/auth/craftsman_step2_setup.dart';
import '../features/chat/chat_screen.dart';
import '../features/transactions/payment_screen.dart';
import '../features/auth/settings_screen.dart';
import '../core/services/providers.dart';

final routerProvider = Provider<GoRouter>((ref) {
  // Listen to auth state so router refreshes on login/logout
  final authNotifier = _AuthNotifier(ref);

  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: authNotifier,

    redirect: (context, state) async {
      final user = FirebaseAuth.instance.currentUser;
      final loc = state.matchedLocation;

      // Always allow splash
      if (loc == '/splash') return null;

      // Not logged in → send to role selection
      if (user == null) {
        final authPaths = ['/role', '/auth'];
        final isOnAuth = authPaths.any((p) => loc.startsWith(p));
        if (!isOnAuth) return '/role';
        return null;
      }

      // Logged in user hitting auth pages → send home
      if (loc == '/role' || loc == '/auth') {
        final svc = ref.read(firestoreServiceProvider);
        final appUser = await svc.getUser(user.uid);
        if (appUser == null) return null;
        if (appUser.role.name == 'craftsman') {
          return (appUser.onboardingStep ?? 0) >= 3
              ? '/craftsman'
              : '/craftsman/setup';
        }
        return '/customer';
      }

      return null;
    },

    routes: [
      GoRoute(
        path: '/splash',
        builder: (_, __) => const SplashScreen(),
      ),
      GoRoute(
        path: '/role',
        builder: (_, __) => const RoleSelectionScreen(),
      ),
      GoRoute(
        path: '/auth',
        builder: (_, state) {
          final role = state.extra as String? ?? 'customer';
          return AuthScreen(role: role);
        },
      ),
      GoRoute(
        path: '/location',
        builder: (_, __) => const LocationSetupScreen(),
      ),
      GoRoute(
        path: '/craftsman/setup',
        builder: (_, __) => const CraftsmanStep2Setup(),
      ),
      GoRoute(
        path: '/customer',
        builder: (_, __) => const CustomerDashboard(),
      ),
      GoRoute(
        path: '/craftsman',
        builder: (_, __) => const CraftsmanDashboard(),
      ),
      GoRoute(
        path: '/chat/:chatId',
        builder: (_, state) {
          final extra = state.extra as Map<String, String>? ?? {};
          return ChatScreen(
            chatId: state.pathParameters['chatId']!,
            otherName: extra['otherName'] ?? 'User',
            otherUid: extra['otherUid'] ?? '',
          );
        },
      ),
      GoRoute(
        path: '/payment',
        builder: (_, state) {
          final extra = state.extra as Map<String, dynamic>? ?? {};
          return PaymentScreen(
            bookingId: extra['bookingId'] ?? '',
            serviceTitle: extra['serviceTitle'] ?? 'Service',
            craftsmanName: extra['craftsmanName'] ?? '',
          );
        },
      ),
      GoRoute(
        path: '/settings',
        builder: (_, __) => const SettingsScreen(),
      ),
    ],

    errorBuilder: (context, state) => Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      body: Center(
        child: Text(
          'Page not found',
          style: const TextStyle(color: Colors.white70),
        ),
      ),
    ),
  );
});

// Notifies GoRouter to re-evaluate redirect when auth state changes
class _AuthNotifier extends ChangeNotifier {
  _AuthNotifier(this._ref) {
    FirebaseAuth.instance.authStateChanges().listen((_) {
      notifyListeners();
    });
  }
  final Ref _ref;
}