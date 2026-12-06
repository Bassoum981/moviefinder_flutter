import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/movies/domain/movie.dart';
import '../../features/movies/presentation/detail/movie_detail_screen.dart';
import '../../features/movies/presentation/search/search_screen.dart';

abstract final class AppRoutes {
  static const search = '/';

  /// Détail d'un film ; passer le [MovieSummary] en `extra` pour un affichage
  /// immédiat pendant le chargement.
  static String movieDetail(String id) => '/movie/$id';
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: AppRoutes.search,
    routes: [
      GoRoute(
        path: AppRoutes.search,
        builder: (context, state) => const SearchScreen(),
        routes: [
          GoRoute(
            path: 'movie/:id',
            builder: (context, state) => MovieDetailScreen(
              movieId: state.pathParameters['id']!,
              preview: switch (state.extra) {
                final MovieSummary summary => summary,
                _ => null,
              },
            ),
          ),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
