import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:iron_mobile/core/database/app_database.dart';
import 'package:iron_mobile/core/design_system/design_system.dart';
import 'package:iron_mobile/core/router/iron_routes.dart';
import 'package:iron_mobile/features/auth/presentation/screens/login_screen.dart';
import 'package:iron_mobile/features/auth/presentation/screens/register_screen.dart';
import 'package:iron_mobile/features/hub/presentation/screens/hub_screen.dart';
import 'package:iron_mobile/features/nutrition/presentation/goals/goals_screen.dart';
import 'package:iron_mobile/features/nutrition/presentation/profile/profile_screen.dart';
import 'package:iron_mobile/features/nutrition/presentation/profile/weight_evolution_screen.dart';
import 'package:iron_mobile/features/nutrition/presentation/settings/settings_screen.dart';

export 'package:iron_mobile/core/router/iron_routes.dart';

final class _AuthRouterRefreshNotifier extends ChangeNotifier {
  void refresh() => notifyListeners();
}

final Provider<GoRouter> appRouterProvider = Provider<GoRouter>((Ref ref) {
  final refreshNotifier = _AuthRouterRefreshNotifier();
  ref.listen<AsyncValue<LocalUser?>>(
    primaryUserStreamProvider,
    (AsyncValue<LocalUser?>? previous, AsyncValue<LocalUser?> next) {
      refreshNotifier.refresh();
    },
  );
  ref.onDispose(refreshNotifier.dispose);

  final router = GoRouter(
    initialLocation: IronRoutes.hub,
    refreshListenable: refreshNotifier,
    redirect: (BuildContext context, GoRouterState state) {
      final userAsync = ref.read(primaryUserStreamProvider);
      if (userAsync.isLoading) {
        return null;
      }
      final isLoggedIn = userAsync.valueOrNull != null;
      final loc = state.matchedLocation;
      final isAuthRoute =
          loc == IronRoutes.login || loc == IronRoutes.register;

      if (!isLoggedIn && !isAuthRoute) {
        return IronRoutes.login;
      }
      if (isLoggedIn && isAuthRoute) {
        return IronRoutes.hub;
      }
      return null;
    },
    routes: <RouteBase>[
      GoRoute(
        path: IronRoutes.hub,
        builder: (BuildContext context, GoRouterState state) =>
            const IronHubScreen(),
      ),
      GoRoute(
        path: IronRoutes.login,
        builder: (BuildContext context, GoRouterState state) =>
            const LoginScreen(),
      ),
      GoRoute(
        path: IronRoutes.register,
        builder: (BuildContext context, GoRouterState state) =>
            const RegisterScreen(),
      ),
      GoRoute(
        path: IronRoutes.summary,
        builder: (BuildContext context, GoRouterState state) =>
            const _SprintPreviewScreen(
          moduleLabel: 'Resumen',
          title: 'Resumen general',
          description:
              'El panel unificado de analítica cruzada se activará en los próximos sprints.',
        ),
      ),
      StatefulShellRoute.indexedStack(
        builder: (
          BuildContext context,
          GoRouterState state,
          StatefulNavigationShell navigationShell,
        ) {
          return Scaffold(
            body: navigationShell,
            bottomNavigationBar: IronNutritionBottomBar(
              selectedIndex: navigationShell.currentIndex,
              onSelected: navigationShell.goBranch,
            ),
          );
        },
        branches: <StatefulShellBranch>[
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: IronRoutes.nutritionProfile,
                builder: (BuildContext context, GoRouterState state) =>
                    const ProfileScreen(),
                routes: <RouteBase>[
                  GoRoute(
                    path: 'weight',
                    builder: (BuildContext context, GoRouterState state) =>
                        const WeightEvolutionScreen(),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: IronRoutes.nutritionGoals,
                builder: (BuildContext context, GoRouterState state) =>
                    const GoalsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: IronRoutes.nutritionDiary,
                builder: (BuildContext context, GoRouterState state) =>
                    const _NutritionDiaryPreviewScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: IronRoutes.nutritionSettings,
                builder: (BuildContext context, GoRouterState state) =>
                    const SettingsScreen(),
              ),
            ],
          ),
        ],
      ),
      StatefulShellRoute.indexedStack(
        builder: (
          BuildContext context,
          GoRouterState state,
          StatefulNavigationShell navigationShell,
        ) {
          return _IronModuleShellScaffold(
            navigationShell: navigationShell,
            destinations: const <NavigationDestination>[
              NavigationDestination(
                icon: Icon(Icons.calendar_today_outlined),
                label: 'Plan',
              ),
              NavigationDestination(
                icon: Icon(Icons.search_outlined),
                label: 'Explorar',
              ),
              NavigationDestination(
                icon: Icon(Icons.add_circle_outline),
                label: 'Libre',
              ),
              NavigationDestination(
                icon: Icon(Icons.collections_bookmark_outlined),
                label: 'Biblioteca',
              ),
              NavigationDestination(
                icon: Icon(Icons.person_outline),
                label: 'Perfil',
              ),
            ],
          );
        },
        branches: <StatefulShellBranch>[
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: IronRoutes.gymPlan,
                builder: (BuildContext context, GoRouterState state) =>
                    const _ModulePlaceholderScreen(
                  moduleLabel: 'Gym',
                  title: 'Tu plan',
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: IronRoutes.gymExplore,
                builder: (BuildContext context, GoRouterState state) =>
                    const _ModulePlaceholderScreen(
                  moduleLabel: 'Social',
                  title: 'Explorar',
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: IronRoutes.gymFree,
                builder: (BuildContext context, GoRouterState state) =>
                    const _ModulePlaceholderScreen(
                  moduleLabel: 'Gym',
                  title: 'Entreno libre',
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: IronRoutes.gymLibrary,
                builder: (BuildContext context, GoRouterState state) =>
                    const _ModulePlaceholderScreen(
                  moduleLabel: 'Gym',
                  title: 'Tu biblioteca',
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: IronRoutes.gymProfile,
                builder: (BuildContext context, GoRouterState state) =>
                    const _ModulePlaceholderScreen(
                  moduleLabel: 'Gym',
                  title: 'Perfil deportivo',
                ),
              ),
            ],
          ),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

class _IronModuleShellScaffold extends StatelessWidget {
  const _IronModuleShellScaffold({
    required this.navigationShell,
    required this.destinations,
  });

  final StatefulNavigationShell navigationShell;
  final List<NavigationDestination> destinations;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        backgroundColor: IronColors.card,
        indicatorColor: IronColors.tintOlive,
        selectedIndex: navigationShell.currentIndex,
        destinations: destinations,
        onDestinationSelected: navigationShell.goBranch,
      ),
    );
  }
}

class _ModulePlaceholderScreen extends StatelessWidget {
  const _ModulePlaceholderScreen({
    required this.moduleLabel,
    required this.title,
  });

  final String moduleLabel;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.go(IronRoutes.hub),
        ),
        title: Text('$moduleLabel · $title'),
      ),
      body: Center(
        child: Text(title, style: IronTypography.screenTitle),
      ),
    );
  }
}

class _SprintPreviewScreen extends StatelessWidget {
  const _SprintPreviewScreen({
    required this.moduleLabel,
    required this.title,
    required this.description,
  });

  final String moduleLabel;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            IronSpacing.screenHorizontal,
            14,
            IronSpacing.screenHorizontal,
            28,
          ),
          children: <Widget>[
            IronModuleHeader(
              moduleLabel: moduleLabel,
              onBackToHub: () => context.go(IronRoutes.hub),
            ),
            const SizedBox(height: 18),
            IronScreenHeader(title: title),
            const SizedBox(height: 16),
            IronSurfaceCard(
              child: Text(description, style: IronTypography.bodySecondary),
            ),
          ],
        ),
      ),
    );
  }
}

class _NutritionDiaryPreviewScreen extends StatelessWidget {
  const _NutritionDiaryPreviewScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            IronSpacing.screenHorizontal,
            14,
            IronSpacing.screenHorizontal,
            28,
          ),
          children: <Widget>[
            IronModuleHeader(
              moduleLabel: 'Nutrición',
              onBackToHub: () => context.go(IronRoutes.hub),
            ),
            const SizedBox(height: 18),
            const IronScreenHeader(
              title: 'Tu nutrición',
              metaText: 'Sprint 2',
            ),
            const SizedBox(height: 16),
            IronSurfaceCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  const Text(
                    'Diario nutricional diario',
                    style: IronTypography.cardTitle,
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'El registro rápido de alimentos, OpenFoodFacts e hidratación se activa en el Sprint 2. Mientras tanto puedes ajustar tus objetivos, perfil corporal y preferencias.',
                    style: IronTypography.bodySecondary,
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: IronOutlineButton(
                          label: 'Mi perfil',
                          onPressed: () =>
                              context.go(IronRoutes.nutritionProfile),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: IronPrimaryCtaButton(
                          label: 'Objetivos',
                          onPressed: () =>
                              context.go(IronRoutes.nutritionGoals),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
