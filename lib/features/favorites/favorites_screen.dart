import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/router/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/message_view.dart';
import '../movies/presentation/widgets/movie_list_tile.dart';
import 'favorite_button.dart';
import 'favorites_notifier.dart';

class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favorites = ref.watch(favoritesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Favoris')),
      body: favorites.isEmpty
          ? const MessageView(
              icon: Icons.favorite_border_rounded,
              title: 'Aucun favori',
              message: 'Touchez le cœur d’un film pour le retrouver ici, même hors connexion.',
            )
          : ListView.builder(
              itemCount: favorites.length,
              itemBuilder: (context, index) {
                final movie = favorites[index];
                return Dismissible(
                  key: ValueKey(movie.id),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    color: AppColors.surfaceHigh,
                    alignment: .centerRight,
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: const Icon(Icons.delete_outline_rounded),
                  ),
                  onDismissed: (_) {
                    final notifier = ref.read(favoritesProvider.notifier);
                    notifier.remove(movie.id);
                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(
                        SnackBar(
                          content: Text(
                            '« ${movie.title} » retiré des favoris',
                          ),
                          action: SnackBarAction(
                            label: 'Annuler',
                            onPressed: () => notifier.add(movie, index: index),
                          ),
                        ),
                      );
                  },
                  child: MovieListTile(
                    movie: movie,
                    trailing: FavoriteButton(movie: movie),
                    onTap: () => context.push(
                      AppRoutes.movieDetail(
                        movie.id,
                        base: AppRoutes.favorites,
                      ),
                      extra: movie,
                    ),
                  ),
                );
              },
            ),
    );
  }
}
