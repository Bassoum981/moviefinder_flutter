import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/app_exception.dart';
import '../../data/movie_repository.dart';
import '../../domain/movie.dart';
import 'search_state.dart';

/// Logique de recherche : debounce, annulation, pagination et cache mémoire.
///
/// Le quota OMDb (1 000 requêtes/jour) est partagé avec la production, d'où :
/// recherche automatique seulement à partir de [minAutoSearchLength]
/// caractères, et réutilisation des pages déjà chargées.
class MovieSearchNotifier extends Notifier<SearchState> {
  static const debounceDuration = Duration(milliseconds: 500);
  static const minAutoSearchLength = 3;
  static const _cacheCapacity = 30;

  Timer? _debounce;
  CancelToken? _cancelToken;

  /// Incrémenté à chaque nouvelle recherche : les réponses d'une génération
  /// antérieure sont ignorées.
  int _generation = 0;

  /// Cache LRU (Map littérale = ordre d’insertion) des pages (`requête|année|page`).
  final _cache = <String, SearchResult>{};

  @override
  SearchState build() {
    ref.onDispose(() {
      _debounce?.cancel();
      _cancelToken?.cancel();
    });
    return const SearchState();
  }

  MovieRepository get _repository => ref.read(movieRepositoryProvider);

  /// Saisie en cours : recherche différée, ou réinitialisation si vide.
  void onQueryChanged(String text) {
    _debounce?.cancel();
    final query = MovieRepository.normalizeQuery(text);
    if (query.isEmpty) {
      _cancelInFlight();
      _generation++;
      state = SearchState(year: state.year);
      return;
    }
    if (query.length < minAutoSearchLength) return;
    _debounce = Timer(debounceDuration, () => _search(query, state.year));
  }

  /// Validation explicite (touche « Rechercher ») : immédiate, sans minimum.
  void submit(String text) {
    _debounce?.cancel();
    final query = MovieRepository.normalizeQuery(text);
    if (query.isEmpty) return;
    _search(query, state.year);
  }

  void setYear(int? year) {
    if (year == state.year) return;
    _debounce?.cancel();
    if (state.query.isEmpty) {
      state = state.copyWith(year: year);
      return;
    }
    _search(state.query, year);
  }

  Future<void> retry() async {
    if (state.query.isEmpty) return;
    await _search(state.query, state.year, force: true);
  }

  Future<void> loadMore() async {
    final current = state;
    if (current.query.isEmpty ||
        current.isLoading ||
        current.isLoadingMore ||
        current.loadMoreError != null ||
        !current.hasMore) {
      return;
    }
    final generation = _generation;
    state = current.copyWith(isLoadingMore: true);
    try {
      final result = await _fetch(
        current.query,
        current.year,
        current.page + 1,
      );
      if (!_isCurrent(generation)) return;
      state = state.copyWith(
        isLoadingMore: false,
        movies: _merge(state.movies, result.results),
        page: result.page,
        totalPages: result.totalPages,
        totalResults: result.totalResults,
      );
    } on RequestCancelledException {
      return;
    } on AppException catch (e) {
      if (!_isCurrent(generation)) return;
      state = state.copyWith(isLoadingMore: false, loadMoreError: e);
    }
  }

  Future<void> retryLoadMore() async {
    if (state.loadMoreError == null) return;
    state = state.copyWith(loadMoreError: null);
    await loadMore();
  }

  Future<void> _search(String query, int? year, {bool force = false}) async {
    final alreadyShown =
        query == state.query &&
        year == state.year &&
        state.error == null &&
        (state.isLoading || state.page > 0);
    if (alreadyShown && !force) return;

    _cancelInFlight();
    final generation = ++_generation;
    state = SearchState(query: query, year: year, isLoading: true);
    try {
      final result = await _fetch(query, year, 1);
      if (!_isCurrent(generation)) return;
      state = state.copyWith(
        isLoading: false,
        movies: _merge(const [], result.results),
        page: result.page,
        totalPages: result.totalPages,
        totalResults: result.totalResults,
      );
    } on RequestCancelledException {
      return;
    } on AppException catch (e) {
      if (!_isCurrent(generation)) return;
      state = state.copyWith(isLoading: false, error: e);
    }
  }

  Future<SearchResult> _fetch(String query, int? year, int page) async {
    final key = '${query.toLowerCase()}|${year ?? ''}|$page';
    final cached = _cache.remove(key);
    if (cached != null) {
      _cache[key] = cached; // remonte en tête LRU
      return cached;
    }
    final token = _cancelToken = CancelToken();
    final result = await _repository.search(
      query,
      year: year,
      page: page,
      cancelToken: token,
    );
    _cache[key] = result;
    if (_cache.length > _cacheCapacity) _cache.remove(_cache.keys.first);
    return result;
  }

  void _cancelInFlight() {
    _cancelToken?.cancel();
    _cancelToken = null;
  }

  bool _isCurrent(int generation) => ref.mounted && generation == _generation;

  /// OMDb peut renvoyer un même film sur deux pages : dédoublonnage par id.
  static List<MovieSummary> _merge(
    List<MovieSummary> current,
    List<MovieSummary> next,
  ) {
    final seen = {for (final m in current) m.id};
    return [...current, ...next.where((m) => seen.add(m.id))];
  }
}

final movieSearchProvider = NotifierProvider<MovieSearchNotifier, SearchState>(
  MovieSearchNotifier.new,
);
