import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:iron_mobile/core/database/app_database.dart';
import 'package:iron_mobile/core/design_system/design_system.dart';

abstract final class IronRoutes {
  static const String hub = '/hub';
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String summary = '/summary';

  static const String nutritionProfile = '/nutrition/profile';
  static const String nutritionGoals = '/nutrition/goals';
  static const String nutritionDiary = '/nutrition/diary';
  static const String nutritionSettings = '/nutrition/settings';

  static const String gymPlan = '/gym/plan';
  static const String gymExplore = '/gym/explore';
  static const String gymFree = '/gym/free';
  static const String gymLibrary = '/gym/library';
  static const String gymProfile = '/gym/profile';
}

final Provider<GoRouter> appRouterProvider = Provider<GoRouter>((Ref ref) {
  final router = GoRouter(
    initialLocation: IronRoutes.hub,
    routes: <RouteBase>[
      GoRoute(
        path: IronRoutes.hub,
        builder: (BuildContext context, GoRouterState state) => const IronHubBootstrapScreen(),
      ),
      GoRoute(
        path: IronRoutes.login,
        builder: (BuildContext context, GoRouterState state) => const _ModulePlaceholderScreen(
          moduleLabel: 'Auth',
          title: 'Iniciar sesión',
        ),
      ),
      GoRoute(
        path: IronRoutes.register,
        builder: (BuildContext context, GoRouterState state) => const _ModulePlaceholderScreen(
          moduleLabel: 'Auth',
          title: 'Crear cuenta',
        ),
      ),
      GoRoute(
        path: IronRoutes.summary,
        builder: (BuildContext context, GoRouterState state) => const _ModulePlaceholderScreen(
          moduleLabel: 'Resumen',
          title: 'Resumen general',
        ),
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
              NavigationDestination(icon: Icon(Icons.person_outline), label: 'Perfil'),
              NavigationDestination(icon: Icon(Icons.track_changes_outlined), label: 'Objetivos'),
              NavigationDestination(icon: Icon(Icons.restaurant_outlined), label: 'Nutrición'),
              NavigationDestination(icon: Icon(Icons.tune_outlined), label: 'Configuración'),
            ],
          );
        },
        branches: <StatefulShellBranch>[
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: IronRoutes.nutritionProfile,
                builder: (BuildContext context, GoRouterState state) =>
                    const _ModulePlaceholderScreen(moduleLabel: 'Nutrición', title: 'Mi perfil'),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: IronRoutes.nutritionGoals,
                builder: (BuildContext context, GoRouterState state) =>
                    const _ModulePlaceholderScreen(moduleLabel: 'Nutrición', title: 'Objetivos'),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: IronRoutes.nutritionDiary,
                builder: (BuildContext context, GoRouterState state) =>
                    const _ModulePlaceholderScreen(moduleLabel: 'Nutrición', title: 'Tu nutrición'),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: IronRoutes.nutritionSettings,
                builder: (BuildContext context, GoRouterState state) =>
                    const _ModulePlaceholderScreen(moduleLabel: 'Nutrición', title: 'Configuración'),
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
              NavigationDestination(icon: Icon(Icons.calendar_today_outlined), label: 'Plan'),
              NavigationDestination(icon: Icon(Icons.search_outlined), label: 'Explorar'),
              NavigationDestination(icon: Icon(Icons.add_circle_outline), label: 'Libre'),
              NavigationDestination(icon: Icon(Icons.collections_bookmark_outlined), label: 'Biblioteca'),
              NavigationDestination(icon: Icon(Icons.person_outline), label: 'Perfil'),
            ],
          );
        },
        branches: <StatefulShellBranch>[
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: IronRoutes.gymPlan,
                builder: (BuildContext context, GoRouterState state) =>
                    const _ModulePlaceholderScreen(moduleLabel: 'Gym', title: 'Tu plan'),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: IronRoutes.gymExplore,
                builder: (BuildContext context, GoRouterState state) =>
                    const _ModulePlaceholderScreen(moduleLabel: 'Social', title: 'Explorar'),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: IronRoutes.gymFree,
                builder: (BuildContext context, GoRouterState state) =>
                    const _ModulePlaceholderScreen(moduleLabel: 'Gym', title: 'Entreno libre'),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: IronRoutes.gymLibrary,
                builder: (BuildContext context, GoRouterState state) =>
                    const _ModulePlaceholderScreen(moduleLabel: 'Gym', title: 'Tu biblioteca'),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: IronRoutes.gymProfile,
                builder: (BuildContext context, GoRouterState state) =>
                    const _ModulePlaceholderScreen(moduleLabel: 'Gym', title: 'Perfil deportivo'),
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

/// Root Hub bootstrap screen reading reactively from Drift (`Single Source of Truth`).
class IronHubBootstrapScreen extends ConsumerWidget {
  const IronHubBootstrapScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(primaryUserStreamProvider);
    final outboxAsync = ref.watch(pendingOutboxCountProvider);

    final greetingName = userAsync.valueOrNull?.displayName.split(' ').first ?? 'Atleta';
    final pendingOps = outboxAsync.valueOrNull ?? 0;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(
            horizontal: IronSpacing.screenHorizontal,
            vertical: IronSpacing.lg,
          ),
          children: <Widget>[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                DecoratedBox(
                  decoration: const BoxDecoration(
                    color: IronColors.brandBlack,
                    borderRadius: IronRadii.pillBorder,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                    child: Text(
                      'IRON',
                      style: IronTypography.cardTitle.copyWith(color: IronColors.accentLime),
                    ),
                  ),
                ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: IronColors.card,
                    borderRadius: IronRadii.pillBorder,
                    border: Border.all(color: IronColors.borderCard),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    child: Text(
                      'Outbox: $pendingOps',
                      style: IronTypography.labelCompact.tabular,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: IronSpacing.sectionGap),
            Text('Hola, $greetingName', style: IronTypography.screenTitle),
            const SizedBox(height: IronSpacing.xxs),
            const Text('Elige por dónde empezar hoy.', style: IronTypography.bodySecondary),
            const SizedBox(height: IronSpacing.lg),
            IronHeroCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const Text('VISIÓN DIARIA', style: IronTypography.kickerUppercase),
                  const SizedBox(height: IronSpacing.xs),
                  const Text('Resumen general', style: IronTypography.heroCardTitle),
                  const SizedBox(height: IronSpacing.md),
                  Text('0 kcal', style: IronTypography.displayHeroMetric.tabular),
                  const SizedBox(height: IronSpacing.md),
                  IronPrimaryCtaButton(
                    label: 'Abrir Resumen',
                    trailingIcon: Icons.arrow_forward_rounded,
                    onPressed: () => context.push(IronRoutes.summary),
                  ),
                ],
              ),
            ),
            const SizedBox(height: IronSpacing.sectionGap),
            const Text('Tus módulos', style: IronTypography.sectionTitle),
            const SizedBox(height: IronSpacing.md),
            _ModuleEntryCard(
              title: 'Nutrición',
              subtitle: 'Comidas, macros e hidratación',
              tint: IronColors.tintOlive,
              onTap: () => context.go(IronRoutes.nutritionDiary),
            ),
            const SizedBox(height: IronSpacing.md),
            _ModuleEntryCard(
              title: 'Gym',
              subtitle: 'Rutinas, sesiones y fuerza',
              tint: IronColors.tintLavender,
              onTap: () => context.go(IronRoutes.gymPlan),
            ),
          ],
        ),
      ),
    );
  }
}

class _ModuleEntryCard extends StatelessWidget {
  const _ModuleEntryCard({
    required this.title,
    required this.subtitle,
    required this.tint,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final Color tint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: IronRadii.cardBorder,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(IronSpacing.cardPadding),
          child: Row(
            children: <Widget>[
              DecoratedBox(
                decoration: BoxDecoration(
                  color: tint,
                  borderRadius: const BorderRadius.all(Radius.circular(IronRadii.iconBox)),
                ),
                child: const SizedBox(
                  width: 44,
                  height: 44,
                  child: Icon(Icons.bolt_rounded, color: IronColors.textPrimary),
                ),
              ),
              const SizedBox(width: IronSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(title, style: IronTypography.sectionTitle),
                    const SizedBox(height: 2),
                    Text(subtitle, style: IronTypography.bodySecondary),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_rounded, color: IronColors.textPrimary),
            ],
          ),
        ),
      ),
    );
  }
}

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
