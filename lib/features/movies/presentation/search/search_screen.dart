import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/message_view.dart';
import '../../../favorites/favorite_button.dart';
import '../../data/movie_repository.dart';
import '../widgets/movie_list_tile.dart';
import 'movie_search_notifier.dart';
import 'search_history_notifier.dart';
import 'search_state.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _textController = TextEditingController();

  MovieSearchNotifier get _notifier => ref.read(movieSearchProvider.notifier);

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  void _clear() {
    _textController.clear();
    _notifier.onQueryChanged('');
  }

  /// Validation clavier : recherche immédiate + historique.
  void _submit(String text) {
    _notifier.submit(text);
    ref
        .read(searchHistoryProvider.notifier)
        .add(MovieRepository.normalizeQuery(text));
  }

  /// Recherche relancée depuis l'historique.
  void _searchFromHistory(String query) {
    _textController.value = TextEditingValue(
      text: query,
      selection: TextSelection.collapsed(offset: query.length),
    );
    FocusScope.of(context).unfocus();
    _submit(query);
  }

  Future<void> _pickYear(int? current) async {
    final picked = await showDialog<int>(
      context: context,
      builder: (context) => _YearPickerDialog(initialYear: current),
    );
    if (picked != null) _notifier.setYear(picked);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(movieSearchProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('MovieFinder'),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline_rounded),
            tooltip: 'À propos',
            onPressed: () => context.push(AppRoutes.about),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: _SearchField(
              controller: _textController,
              onChanged: _notifier.onQueryChanged,
              onSubmitted: _submit,
              onClear: _clear,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Align(
              alignment: .centerLeft,
              child: FilterChip(
                label: Text(state.year?.toString() ?? 'Toutes les années'),
                selected: state.year != null,
                showCheckmark: false,
                avatar: const Icon(Icons.calendar_today_outlined, size: 16),
                onSelected: (_) => _pickYear(state.year),
                onDeleted: state.year == null
                    ? null
                    : () => _notifier.setYear(null),
                deleteButtonTooltipMessage: "Retirer le filtre d'année",
              ),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: _SearchBody(
              state: state,
              onHistorySelected: _searchFromHistory,
            ),
          ),
        ],
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({
    required this.controller,
    required this.onChanged,
    required this.onSubmitted,
    required this.onClear,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onSubmitted;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      textInputAction: .search,
      autocorrect: false,
      maxLength: MovieRepository.maxQueryLength,
      decoration: InputDecoration(
        hintText: 'Titre du film',
        prefixIcon: const Icon(Icons.search_rounded),
        counterText: '',
        suffixIcon: ListenableBuilder(
          listenable: controller,
          builder: (context, _) => controller.text.isEmpty
              ? const SizedBox.shrink()
              : IconButton(
                  icon: const Icon(Icons.close_rounded),
                  tooltip: 'Effacer',
                  onPressed: onClear,
                ),
        ),
      ),
    );
  }
}

class _SearchBody extends ConsumerWidget {
  const _SearchBody({required this.state, required this.onHistorySelected});

  final SearchState state;
  final ValueChanged<String> onHistorySelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(movieSearchProvider.notifier);
    final history = ref.watch(searchHistoryProvider);
    return switch (state) {
      SearchState(query: '') when history.isNotEmpty => _RecentSearches(
        entries: history,
        onSelected: onHistorySelected,
      ),
      SearchState(query: '') => const MessageView(
        icon: Icons.movie_filter_outlined,
        title: 'Recherchez un film',
        message: 'Saisissez au moins 3 caractères du titre.',
      ),
      SearchState(isLoading: true) => ListView.builder(
        physics: const NeverScrollableScrollPhysics(),
        itemCount: 8,
        itemBuilder: (_, _) => const MovieListTileSkeleton(),
      ),
      SearchState(:final error?) => MessageView.error(
        error,
        onRetry: notifier.retry,
      ),
      SearchState(movies: []) => MessageView(
        icon: Icons.search_off_rounded,
        title: 'Aucun résultat',
        message: 'Aucun film ne correspond à « ${state.query} ».',
      ),
      _ => _ResultsList(state: state),
    };
  }
}

class _ResultsList extends ConsumerWidget {
  const _ResultsList({required this.state});

  final SearchState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(movieSearchProvider.notifier);
    final theme = Theme.of(context);
    final movies = state.movies;
    final hasFooter = state.hasMore || state.loadMoreError != null;
    final total = state.totalResults;

    return ListView.builder(
      keyboardDismissBehavior: .onDrag,
      itemCount: 1 + movies.length + (hasFooter ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == 0) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            // Annoncé par le lecteur d'écran à l'arrivée des résultats.
            child: Semantics(
              liveRegion: true,
              child: Text(
                '$total résultat${total > 1 ? 's' : ''} pour « ${state.query} »',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          );
        }
        final i = index - 1;
        if (i < movies.length) {
          final movie = movies[i];
          return MovieListTile(
            key: ValueKey(movie.id),
            movie: movie,
            trailing: FavoriteButton(movie: movie),
            onTap: () {
              // Ouvrir un résultat = recherche « utile » : on l'historise.
              ref.read(searchHistoryProvider.notifier).add(state.query);
              context.push(AppRoutes.movieDetail(movie.id), extra: movie);
            },
          );
        }
        final loadMoreError = state.loadMoreError;
        if (loadMoreError != null) {
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Text(
                  loadMoreError.message,
                  textAlign: .center,
                  style: theme.textTheme.bodyMedium,
                ),
                if (loadMoreError.isRetryable)
                  TextButton(
                    onPressed: notifier.retryLoadMore,
                    child: const Text('Réessayer'),
                  ),
              ],
            ),
          );
        }
        return _LoadMoreTrigger(
          key: ValueKey(state.page),
          onVisible: notifier.loadMore,
        );
      },
    );
  }
}

class _RecentSearches extends ConsumerWidget {
  const _RecentSearches({required this.entries, required this.onSelected});

  final List<String> entries;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final history = ref.read(searchHistoryProvider.notifier);
    final textTheme = Theme.of(context).textTheme;
    return ListView(
      keyboardDismissBehavior: .onDrag,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 4, 0),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'RECHERCHES RÉCENTES',
                  style: textTheme.labelSmall?.copyWith(
                    color: AppColors.muted,
                    letterSpacing: 1.2,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              TextButton(
                onPressed: history.clear,
                child: const Text('Effacer'),
              ),
            ],
          ),
        ),
        for (final entry in entries)
          ListTile(
            leading: const Icon(Icons.history_rounded, color: AppColors.muted),
            title: Text(entry),
            onTap: () => onSelected(entry),
            trailing: IconButton(
              icon: const Icon(Icons.close_rounded, size: 18),
              color: AppColors.muted,
              tooltip: 'Retirer « $entry » de l’historique',
              onPressed: () => history.remove(entry),
            ),
          ),
      ],
    );
  }
}

/// Pied de liste : déclenche la page suivante dès qu'il est construit,
/// c'est-à-dire quand l'utilisateur approche de la fin de la liste.
class _LoadMoreTrigger extends StatefulWidget {
  const _LoadMoreTrigger({super.key, required this.onVisible});

  final VoidCallback onVisible;

  @override
  State<_LoadMoreTrigger> createState() => _LoadMoreTriggerState();
}

class _LoadMoreTriggerState extends State<_LoadMoreTrigger> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onVisible();
    });
  }

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(24),
      child: Center(
        child: SizedBox.square(
          dimension: 24,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            semanticsLabel: 'Chargement',
          ),
        ),
      ),
    );
  }
}

/// Choix de l'année : la plus récente en premier, liste positionnée sur
/// l'année déjà sélectionnée.
class _YearPickerDialog extends StatefulWidget {
  const _YearPickerDialog({this.initialYear});

  final int? initialYear;

  @override
  State<_YearPickerDialog> createState() => _YearPickerDialogState();
}

class _YearPickerDialogState extends State<_YearPickerDialog> {
  static const _itemExtent = 52.0;

  late final List<int> _years = [
    for (
      var year = DateTime.now().year + 1;
      year >= MovieRepository.minYear;
      year--
    )
      year,
  ];

  late final ScrollController _controller = ScrollController(
    initialScrollOffset: _initialOffset(),
  );

  double _initialOffset() {
    final index = widget.initialYear == null
        ? -1
        : _years.indexOf(widget.initialYear!);
    // Deux lignes au-dessus de l'année choisie, pour la situer.
    return index <= 2 ? 0 : (index - 2) * _itemExtent;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return AlertDialog(
      title: const Text('Année de sortie'),
      contentPadding: const EdgeInsets.symmetric(vertical: 8),
      content: SizedBox(
        width: 300,
        height: _itemExtent * 6.5, // la demi-ligne signale le défilement
        child: ListView.builder(
          controller: _controller,
          itemExtent: _itemExtent,
          itemCount: _years.length,
          itemBuilder: (context, index) {
            final year = _years[index];
            final selected = year == widget.initialYear;
            return ListTile(
              selected: selected,
              selectedColor: AppColors.foreground,
              selectedTileColor: AppColors.surfaceHighest,
              title: Text(
                '$year',
                textAlign: .center,
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
                ),
              ),
              onTap: () => Navigator.of(context).pop(year),
            );
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Annuler'),
        ),
      ],
    );
  }
}
