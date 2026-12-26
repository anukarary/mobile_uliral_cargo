import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/cargo_provider.dart';
import '../providers/admin_provider.dart';

import '../screens/login_screen.dart';
import '../screens/register_screen.dart';
import '../screens/home_screen.dart';
import '../screens/admin_screen.dart';
import '../screens/cargo_form_screen.dart';
import '../screens/cargo_detail_screen.dart';
import '../screens/admin_cargo_detail_screen.dart';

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

      ShellRoute(
        builder: (context, state, child) {
          return ChangeNotifierProvider(
            create: (_) => CargoProvider()..loadCargos(),
            child: child,
          );
        },
        routes: [
          GoRoute(
            path: '/customer',
            builder: (context, state) => const HomeScreen(),
            routes: [
              GoRoute(
                path: 'new',
                builder: (context, state) =>
                    const CargoFormScreen(),
              ),
              GoRoute(
                path: 'cargo/:id',
                builder: (context, state) =>
                    CargoDetailScreen(
                  cargoId: state.pathParameters['id']!,
                ),
                routes: [
                  GoRoute(
                    path: 'edit',
                    builder: (context, state) =>
                        CargoFormScreen(
                      cargoId: state.pathParameters['id']!,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),

      ShellRoute(
        builder: (context, state, child) {
          return ChangeNotifierProvider(
            create: (_) => AdminProvider()..loadCargos(),
            child: child,
          );
        },
        routes: [
          GoRoute(
            path: '/admin',
            builder: (context, state) =>
                const AdminScreen(),
            routes: [
              GoRoute(
                path: 'cargo/:id',
                builder: (context, state) =>
                    AdminCargoDetailScreen(
                  cargoId: state.pathParameters['id']!,
                ),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}