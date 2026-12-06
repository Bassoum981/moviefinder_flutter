import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../movies/domain/movie.dart';
import 'favorites_notifier.dart';

/// Cœur ajout / retrait des favoris.
class FavoriteButton extends ConsumerWidget {
  const FavoriteButton({super.key, required this.movie});

  final MovieSummary movie;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isFavorite = ref.watch(isFavoriteProvider(movie.id));
    return IconButton(
      tooltip: isFavorite ? 'Retirer des favoris' : 'Ajouter aux favoris',
      onPressed: () => ref.read(favoritesProvider.notifier).toggle(movie),
      icon: AnimatedSwitcher(
        duration: const Duration(milliseconds: 150),
        transitionBuilder: (child, animation) =>
            ScaleTransition(scale: animation, child: child),
        child: Icon(
          isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
          key: ValueKey(isFavorite),
        ),
      ),
    );
  }
}
