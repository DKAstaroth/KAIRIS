import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_app/features/dashboard/presentation/dashboard_screen.dart';
import 'package:mobile_app/features/incubator/presentation/incubator_screen.dart';
import 'package:mobile_app/features/profile/presentation/profile_screen.dart';
import 'package:mobile_app/features/social/presentation/social_screen.dart';
import 'package:mobile_app/shared/widgets/kairis_bottom_nav.dart';

// Clave global para la navegación raíz (diálogos, pantallas full screen)
final _rootNavigatorKey = GlobalKey<NavigatorState>();

final appRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: '/dashboard', 
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return KairisScaffoldWithNavBar(navigationShell: navigationShell);
      },
      branches: [
        // RAMA 1: Dashboard
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/dashboard',
              builder: (context, state) => const DashboardScreen(),
            ),
          ],
        ),
        // RAMA 2: Incubadora
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/incubator',
              builder: (context, state) => const IncubatorScreen(),
            ),
          ],
        ),
        // RAMA 3: Social
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/social',
              builder: (context, state) => const SocialScreen(),
            ),
          ],
        ),
        // RAMA 4: Perfil
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/profile',
              builder: (context, state) => const ProfileScreen(),
            ),
          ],
        ),
      ],
    ),
  ],
);