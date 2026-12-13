import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:point_hue/features/home/home_screen.dart';
import 'package:point_hue/features/color/library_screen.dart';
import 'package:point_hue/features/color/color_detail_screen.dart';

final RouteObserver<ModalRoute<void>> routeObserver =
    RouteObserver<ModalRoute<void>>();

final goRouter = GoRouter(
  initialLocation: '/',
  observers: [routeObserver],
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const HomeScreen(),
      routes: [
        GoRoute(
          path: 'library',
          pageBuilder: (context, state) => CustomTransitionPage<void>(
            key: state.pageKey,
            child: const LibraryScreen(),
            transitionsBuilder: (
              context,
              animation,
              secondaryAnimation,
              child,
            ) => FadeTransition(opacity: animation, child: child),
          ),
        ),
        GoRoute(
          path: 'details/:hex',
          pageBuilder: (context, state) {
            final hex = state.pathParameters['hex'] ?? '000000';
            return CustomTransitionPage<void>(
              key: state.pageKey,
              child: ColorDetailScreen(hex: hex),
              transitionsBuilder: (
                context,
                animation,
                secondaryAnimation,
                child,
              ) => FadeTransition(opacity: animation, child: child),
            );
          },
        ),
      ],
    ),
  ],
);

class HomeRoute {
  const HomeRoute();

  void go(BuildContext context) => context.go('/');
}

class LibraryRoute {
  const LibraryRoute();

  void go(BuildContext context) => context.go('/library');
}

class ColorDetailRoute {
  final String hex;
  const ColorDetailRoute({required this.hex});

  void go(BuildContext context) =>
      context.go('/details/${Uri.encodeComponent(hex)}');
}
