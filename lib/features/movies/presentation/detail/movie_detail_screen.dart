import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/error/app_exception.dart';
import '../../../../core/i18n/movie_labels.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/translation/translator.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/message_view.dart';
import '../../../favorites/favorite_button.dart';
import '../../domain/movie.dart';
import '../widgets/poster_image.dart';
import 'movie_detail_provider.dart';

class MovieDetailScreen extends ConsumerWidget {
  const MovieDetailScreen({super.key, required this.movieId, this.preview});

  final String movieId;

  /// Résumé issu de la liste : affiché immédiatement pendant le chargement.
  final MovieSummary? preview;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detail = ref.watch(movieDetailProvider(movieId));

    final Widget body;
    if (detail case AsyncData(:final value)) {
      body = _DetailContent(movie: value);
    } else if (detail.isLoading) {
      body = _LoadingContent(movieId: movieId, preview: preview);
    } else {
      final error = detail.error;
      body = MessageView.error(
        error is AppException
            ? error
            : UnexpectedException(detail: error.toString()),
        onRetry: () => ref.invalidate(movieDetailProvider(movieId)),
      );
    }

    final summary = detail.value?.toSummary() ?? preview;
    return Scaffold(
      appBar: AppBar(
        actions: [if (summary != null) FavoriteButton(movie: summary)],
      ),
      body: body,
    );
  }
}

class _LoadingContent extends StatelessWidget {
  const _LoadingContent({required this.movieId, this.preview});

  final String movieId;
  final MovieSummary? preview;

  @override
  Widget build(BuildContext context) {
    final preview = this.preview;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
      children: [
        _Header(
          movieId: movieId,
          title: preview?.title,
          posterUrl: preview?.posterUrl,
          meta: [if (preview?.year != null) '${preview!.year}'],
        ),
        const SizedBox(height: 48),
        const Center(
          child: SizedBox.square(
            dimension: 24,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      ],
    );
  }
}

class _DetailContent extends StatelessWidget {
  const _DetailContent({required this.movie});

  final MovieDetail movie;

  @override
  Widget build(BuildContext context) {
    final runtime = movie.runtimeMinutes;
    final releaseDate = movie.releaseDate;
    final plot = movie.plot;
    final director = movie.director;
    final rating = MovieLabels.rating(movie.rated);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
      children: [
        _Header(
          movieId: movie.id,
          title: movie.title,
          posterUrl: movie.posterUrl,
          rating: movie.imdbRating,
          meta: [
            if (movie.year != null) '${movie.year}',
            if (runtime != null) Formatters.runtime(runtime),
            ?rating,
          ],
        ),
        if (movie.genres.isNotEmpty) ...[
          const SizedBox(height: 24),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final g in movie.genres) _GenreTag(MovieLabels.genre(g)),
            ],
          ),
        ],
        if (plot != null)
          _Section(title: 'Synopsis', child: _TranslatedText(plot)),
        if (director != null)
          _Section.text(title: 'Réalisation', body: director),
        if (movie.actors.isNotEmpty)
          _Section.text(title: 'Distribution', body: movie.actors.join(', ')),
        if (releaseDate != null)
          _Section.text(title: 'Sortie', body: Formatters.date(releaseDate)),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.movieId,
    required this.title,
    required this.posterUrl,
    this.meta = const [],
    this.rating,
  });

  static const posterWidth = 120.0;

  final String movieId;
  final String? title;
  final String? posterUrl;
  final List<String> meta;
  final double? rating;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final rating = this.rating;

    return Row(
      crossAxisAlignment: .start,
      children: [
        Hero(
          tag: posterHeroTag(movieId),
          child: PosterImage(
            url: posterUrl,
            width: posterWidth,
            borderRadius: 10,
          ),
        ),
        const SizedBox(width: 20),
        Expanded(
          child: Column(
            crossAxisAlignment: .start,
            children: [
              if (title != null)
                Text(
                  title!,
                  style: textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.3,
                  ),
                ),
              if (meta.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  meta.join('  ·  '),
                  style: textTheme.bodyMedium?.copyWith(color: AppColors.muted),
                ),
              ],
              if (rating != null) ...[
                const SizedBox(height: 16),
                Semantics(
                  label: 'Note IMDb ${Formatters.rating(rating)} sur 10',
                  excludeSemantics: true,
                  child: Row(
                    children: [
                      const Icon(
                        Icons.star_rounded,
                        size: 20,
                        color: AppColors.foreground,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        Formatters.rating(rating),
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        ' / 10',
                        style: textTheme.bodyMedium?.copyWith(
                          color: AppColors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _GenreTag extends StatelessWidget {
  const _GenreTag(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.outline),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(label, style: Theme.of(context).textTheme.labelMedium),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  _Section.text({required String title, required String body})
    : this(title: title, child: _BodyText(body));

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(top: 28),
      child: Column(
        crossAxisAlignment: .start,
        children: [
          Text(
            title.toUpperCase(),
            style: textTheme.labelSmall?.copyWith(
              color: AppColors.muted,
              letterSpacing: 1.2,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }
}

class _BodyText extends StatelessWidget {
  const _BodyText(this.text, {super.key, this.color});

  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: Theme.of(context).textTheme.bodyLarge
          ?.copyWith(height: 1.5, color: color),
    );
  }
}

/// Texte anglais traduit en français sur l'appareil (ML Kit).
///
/// Affiche l'original pendant la traduction et en cas d'échec ; une fois
/// traduit, permet de revenir à l'original.
class _TranslatedText extends ConsumerStatefulWidget {
  const _TranslatedText(this.original);

  final String original;

  @override
  ConsumerState<_TranslatedText> createState() => _TranslatedTextState();
}

class _TranslatedTextState extends ConsumerState<_TranslatedText> {
  bool _showOriginal = false;

  @override
  Widget build(BuildContext context) {
    final translation = ref.watch(translationProvider(widget.original));
    final translated = translation.value;
    final textTheme = Theme.of(context).textTheme;
    final noteStyle = textTheme.bodySmall?.copyWith(color: AppColors.muted);

    final Widget note;
    if (translated != null) {
      note = Row(
        children: [
          Expanded(
            child: Text(
              _showOriginal
                  ? 'Texte original (anglais)'
                  : 'Traduit automatiquement par Google',
              style: noteStyle,
            ),
          ),
          TextButton(
            style: TextButton.styleFrom(
              visualDensity: VisualDensity.compact,
              textStyle: textTheme.labelMedium,
            ),
            onPressed: () => setState(() => _showOriginal = !_showOriginal),
            child: Text(
              _showOriginal ? 'Voir la traduction' : "Voir l'original",
            ),
          ),
        ],
      );
    } else if (translation.isLoading) {
      note = Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            const SizedBox.square(
              dimension: 12,
              child: CircularProgressIndicator(strokeWidth: 1.5),
            ),
            const SizedBox(width: 8),
            Text('Traduction en cours…', style: noteStyle),
          ],
        ),
      );
    } else {
      note = Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Text(
          'Traduction indisponible, texte original affiché.',
          style: noteStyle,
        ),
      );
    }

    final showTranslation = translated != null && !_showOriginal;
    return Column(
      crossAxisAlignment: .start,
      children: [
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: _BodyText(
            showTranslation ? translated : widget.original,
            key: ValueKey(showTranslation),
            color: translated == null && translation.isLoading
                ? AppColors.muted
                : null,
          ),
        ),
        const SizedBox(height: 4),
        note,
      ],
    );
  }
}
