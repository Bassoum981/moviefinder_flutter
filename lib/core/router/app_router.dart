import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/about/about_screen.dart';
import '../../features/favorites/favorites_screen.dart';
import '../../features/movies/domain/movie.dart';
import '../../features/movies/presentation/detail/movie_detail_screen.dart';
import '../../features/movies/presentation/search/search_screen.dart';
import 'app_shell.dart';

abstract final class AppRoutes {
  static const search = '/';
  static const favorites = '/favorites';
  static const about = '/about';

  /// Détail d'un film dans l'onglet [base] ; passer le [MovieSummary] en
  /// `extra` pour un affichage immédiat pendant le chargement.
  static String movieDetail(String id, {String base = search}) =>
      base == search ? '/movie/$id' : '$base/movie/$id';
}

GoRoute _movieDetailRoute() => GoRoute(
  path: 'movie/:id',
  builder: (context, state) => MovieDetailScreen(
    movieId: state.pathParameters['id']!,
    preview: switch (state.extra) {
      final MovieSummary summary => summary,
      _ => null,
    },
  ),
);

final appRouterProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: AppRoutes.search,
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => AppShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.search,
                builder: (context, state) => const SearchScreen(),
                routes: [
                  _movieDetailRoute(),
                  GoRoute(
                    path: 'about',
                    builder: (context, state) => const AboutScreen(),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.favorites,
                builder: (context, state) => const FavoritesScreen(),
                routes: [_movieDetailRoute()],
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
