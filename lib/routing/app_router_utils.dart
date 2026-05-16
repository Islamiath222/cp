import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/services/supabase_service.dart';


import '../features/auth/splash_screen.dart';
import '../features/auth/login_screen.dart';
import '../features/auth/register_screen.dart';
import '../features/auth/role_selection_screen.dart';
import '../features/customer/customer_home_screen.dart';
import '../features/customer/customer_profile_screen.dart';
import '../features/customer/craftsman_detail_screen.dart';
import '../features/customer/saved_posts_screen.dart';
import '../features/customer/customer_messages_screen.dart';
import '../features/craftsman/craftsman_home_screen.dart';
import '../features/craftsman/craftsman_profile_screen.dart';
import '../features/craftsman/create_post_screen.dart';
import '../features/portfolio/portfolio_screen.dart';
import '../features/craftsman/craftsman_messages_screen.dart';
import '../features/chat/chat_screen_shared.dart';
import '../features/auth/edit_profile_screen.dart';
import '../features/admin/admin_dashboard_screen.dart';
import '../features/auth/location_setup_screen.dart';


final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/splash',
    redirect: (context, state) {
      final user = supabase.auth.currentUser;
      final loc = state.matchedLocation;

      // Always allow splash through
      if (loc == '/splash') return null;

      if (user == null) {
        // Not logged in — only allow auth pages
        if (loc.startsWith('/auth')) return null;
        return '/auth/login';
      } else {
        // Logged in — redirect away from auth pages back to splash (which re-routes by role)
        if (loc.startsWith('/auth')) return '/splash';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        builder: (_, _) => const SplashScreen(),
      ),
      GoRoute(
        path: '/auth/login',
        builder: (_, _) => const LoginScreen(),
      ),
      GoRoute(
        path: '/auth/register',
        builder: (_, _) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/auth/role-select',
        builder: (_, _) => const RoleSelectionScreen(),
      ),
      GoRoute(
        path: '/admin/dashboard',
        builder: (_, _) => const AdminDashboardScreen(),
      ),
      GoRoute(
        path: '/edit-profile',
        builder: (_, _) => const EditProfileScreen(),
      ),
      GoRoute(
        path: '/location',
        builder: (_, _) => const LocationSetupScreen(),
      ),
      GoRoute(
        path: '/chat/:chatId',
        builder: (_, state) => ChatScreen(
          chatId: state.pathParameters['chatId']!,
          recipientName: state.uri.queryParameters['name'] ?? '',
          recipientId: state.uri.queryParameters['recipientId'] ?? '',
        ),
      ),

      ShellRoute(
        builder: (_, _, child) => CustomerShell(child: child),
        routes: [
          GoRoute(
            path: '/customer/home',
            builder: (_, _) => const CustomerHomeScreen(),
          ),
          GoRoute(
            path: '/customer/saved',
            builder: (_, _) => const SavedPostsScreen(),
          ),
          GoRoute(
            path: '/customer/messages',
            builder: (_, _) => const CustomerMessagesScreen(),
          ),
          GoRoute(
            path: '/customer/profile',
            builder: (_, _) => const CustomerProfileScreen(),
          ),
        ],
      ),

      ShellRoute(
        builder: (_, _, child) => CraftsmanShell(child: child),
        routes: [
          GoRoute(
            path: '/craftsman/home',
            builder: (_, _) => const CraftsmanHomeScreen(),
          ),
          GoRoute(
            path: '/craftsman/portfolio',
            builder: (_, _) => const PortfolioScreen(),
          ),
          GoRoute(
            path: '/craftsman/messages',
            builder: (_, _) => const CraftsmanMessagesScreen(),
          ),
          GoRoute(
            path: '/craftsman/profile',
            builder: (_, _) => const CraftsmanProfileScreen(),
          ),
        ],
      ),

      GoRoute(
        path: '/craftsman/create-post',
        builder: (_, _) => const CreatePostScreen(),
      ),

      // Must be AFTER ShellRoutes so '/craftsman/home' etc. are matched first
      GoRoute(
        path: '/craftsman/:id',
        builder: (_, state) => CraftsmanDetailScreen(
          craftsmanId: state.pathParameters['id']!,
        ),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text('Page not found: ${state.error}'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => context.go('/auth/login'),
              child: const Text('Go Home'),
            ),
          ],
        ),
      ),
    ),
  );
});


class CustomerShell extends StatefulWidget {
  final Widget child;
  const CustomerShell({super.key, required this.child});

  @override
  State<CustomerShell> createState() => _CustomerShellState();
}

class _CustomerShellState extends State<CustomerShell> {
  final List<String> _routes = [
    '/customer/home',
    '/customer/saved',
    '/customer/messages',
    '/customer/profile',
  ];

  int _selectedIndex(BuildContext context) {
    final loc = GoRouterState.of(context).matchedLocation;
    if (loc.startsWith('/customer/home')) return 0;
    if (loc.startsWith('/customer/saved')) return 1;
    if (loc.startsWith('/customer/messages')) return 2;
    if (loc.startsWith('/customer/profile')) return 3;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: widget.child,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex(context),
        onTap: (i) => context.go(_routes[i]),
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_rounded), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.bookmark_rounded), label: 'Saved'),
          BottomNavigationBarItem(icon: Icon(Icons.chat_rounded), label: 'Messages'),
          BottomNavigationBarItem(icon: Icon(Icons.person_rounded), label: 'Profile'),
        ],
      ),
    );
  }
}

class CraftsmanShell extends StatefulWidget {
  final Widget child;
  const CraftsmanShell({super.key, required this.child});

  @override
  State<CraftsmanShell> createState() => _CraftsmanShellState();
}

class _CraftsmanShellState extends State<CraftsmanShell> {
  final List<String> _routes = [
    '/craftsman/home',
    '/craftsman/portfolio',
    '/craftsman/messages',
    '/craftsman/profile',
  ];

  int _selectedIndex(BuildContext context) {
    final loc = GoRouterState.of(context).matchedLocation;
    if (loc.startsWith('/craftsman/home')) return 0;
    if (loc.startsWith('/craftsman/portfolio')) return 1;
    if (loc.startsWith('/craftsman/messages')) return 2;
    if (loc.startsWith('/craftsman/profile')) return 3;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: widget.child,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex(context),
        onTap: (i) => context.go(_routes[i]),
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_rounded), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.work_rounded), label: 'Portfolio'),
          BottomNavigationBarItem(icon: Icon(Icons.chat_rounded), label: 'Messages'),
          BottomNavigationBarItem(icon: Icon(Icons.person_rounded), label: 'Profile'),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/craftsman/create-post'),
        icon: const Icon(Icons.add),
        label: const Text('New Post'),
        backgroundColor: const Color(0xFFFF2D95),
      ),
    );
  }
}