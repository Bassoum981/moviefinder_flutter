import 'package:material_ui/material_ui.dart';

import '../../domain/movie.dart';
import 'poster_image.dart';

/// Ligne de résultat : affiche, titre, année.
class MovieListTile extends StatelessWidget {
  const MovieListTile({
    super.key,
    required this.movie,
    this.onTap,
    this.trailing,
  });

  static const posterWidth = 56.0;

  final MovieSummary movie;
  final VoidCallback? onTap;

  /// Action en fin de ligne (ex. bouton favori).
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final year = movie.year;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          children: [
            Hero(
              tag: posterHeroTag(movie.id),
              child: PosterImage(url: movie.posterUrl, width: posterWidth),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: .start,
                children: [
                  Text(
                    movie.title,
                    style: theme.textTheme.titleMedium,
                    maxLines: 2,
                    overflow: .ellipsis,
                  ),
                  if (year != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      '$year',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            ?trailing,
          ],
        ),
      ),
    );
  }
}

/// Ligne fantôme affichée pendant le premier chargement.
class MovieListTileSkeleton extends StatelessWidget {
  const MovieListTileSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.surfaceContainerHigh;
    Widget bar(double width) => Container(
      width: width,
      height: 14,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(4),
      ),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Container(
            width: MovieListTile.posterWidth,
            height: MovieListTile.posterWidth * 1.5,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(6),
            ),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: .start,
            children: [bar(160), const SizedBox(height: 8), bar(48)],
          ),
        ],
      ),
    );
  }
}
