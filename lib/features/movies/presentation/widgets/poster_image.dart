import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

/// Tag Hero partagé entre la liste et le détail.
String posterHeroTag(String movieId) => 'poster-$movieId';

/// Affiche d'un film au ratio 2:3, avec repli si absente ou en erreur.
class PosterImage extends StatelessWidget {
  const PosterImage({
    super.key,
    required this.url,
    required this.width,
    this.borderRadius = 6,
  });

  final String? url;
  final double width;
  final double borderRadius;

  double get height => width * 1.5;

  @override
  Widget build(BuildContext context) {
    final placeholder = _Placeholder(width: width, height: height);
    final url = this.url;
    // Décodage à la taille affichée : économise la mémoire sur les listes.
    final cacheWidth = (width * MediaQuery.devicePixelRatioOf(context)).round();

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: url == null || url.isEmpty
          ? placeholder
          : CachedNetworkImage(
              imageUrl: url,
              width: width,
              height: height,
              fit: BoxFit.cover,
              memCacheWidth: cacheWidth,
              fadeInDuration: const Duration(milliseconds: 150),
              placeholder: (_, _) => placeholder,
              errorWidget: (_, _, _) => placeholder,
            ),
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder({required this.width, required this.height});

  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: width,
      height: height,
      color: scheme.surfaceContainerHigh,
      alignment: .center,
      child: Icon(
        Icons.movie_outlined,
        size: width * 0.4,
        color: scheme.onSurfaceVariant,
      ),
    );
  }
}
