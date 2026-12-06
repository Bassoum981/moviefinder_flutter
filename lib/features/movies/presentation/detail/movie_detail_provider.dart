import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/movie_repository.dart';
import '../../domain/movie.dart';

/// Durée de conservation d'une fiche après fermeture de l'écran : revenir sur
/// un film récemment consulté ne refait pas d'appel.
const movieDetailCacheDuration = Duration(minutes: 10);

/// Détail d'un film par identifiant IMDb.
///
/// Pas de relance automatique (`retry` désactivé) : le quota OMDb est partagé
/// avec la production, l'utilisateur relance explicitement.
final movieDetailProvider = FutureProvider.autoDispose
    .family<MovieDetail, String>((ref, id) async {
      final repository = ref.watch(movieRepositoryProvider);
      final cancelToken = CancelToken();
      ref.onDispose(cancelToken.cancel);

      final movie = await repository.getById(id, cancelToken: cancelToken);

      final link = ref.keepAlive();
      final timer = Timer(movieDetailCacheDuration, link.close);
      ref.onDispose(timer.cancel);
      return movie;
    }, retry: (_, _) => null);
