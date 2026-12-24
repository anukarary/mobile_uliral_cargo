import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../providers/auth_provider.dart';
import '../screens/login_screen.dart';
import '../screens/register_screen.dart';
import '../screens/home_screen.dart';
import '../screens/admin_screen.dart';

GoRouter createRouter(AuthProvider auth) {
  return GoRouter(
    initialLocation: '/loading',

    refreshListenable: auth,

    redirect: (context, state) {
      final path = state.uri.path;

      if (!auth.isInitialized) {
        return path == '/loading' ? null : '/loading';
      }

      if (!auth.isLoggedIn) {
        if (path == '/login' || path == '/register') {
          return null;
        }

        return '/login';
      }

      final home = auth.isAdmin ? '/admin' : '/customer';

      if (path != home && !path.startsWith('$home/')) {
        return home;
      }

      return null;
    },

    routes: [
      GoRoute(
        path: '/loading',
        builder: (context, state) => const Scaffold(
          body: Center(
            child: CircularProgressIndicator(),
          ),
        ),
      ),

      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),

      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),

      GoRoute(
        path: '/customer',
        builder: (context, state) => const HomeScreen(),
      ),

      GoRoute(
        path: '/admin',
        builder: (context, state) => const AdminScreen(),
      ),
    ],
  );
}