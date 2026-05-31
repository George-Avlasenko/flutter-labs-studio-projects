import 'dart:io';

import 'package:bloc/bloc.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';

import '../data/crew_repository.dart';
import '../data/local_cache.dart';
import '../models/crew_member.dart';
import 'crew_state.dart';

class CrewCubit extends Cubit<CrewState> {
  CrewCubit({
    required CrewRepository repository,
    required LocalCache cache,
    Connectivity? connectivity,
  })  : _repository = repository,
        _cache = cache,
        _connectivity = connectivity ?? Connectivity(),
        super(const CrewState.initial());

  final CrewRepository _repository;
  final LocalCache _cache;
  final Connectivity _connectivity;

  Future<void> init() async {
    final favorites = _cache.loadFavorites();
    final favIds = favorites.map((m) => m.id).toSet();
    emit(
      state.copyWith(
        favorites: favorites,
        favoriteIds: favIds,
        hasCachedFavorites: favorites.isNotEmpty,
      ),
    );
    await fetch();
  }

  Future<void> fetch() async {
    emit(
      state.copyWith(
        status: CrewLoadStatus.loading,
        errorMessage: null,
      ),
    );

    final hasNetwork = await _hasNetwork();
    if (!hasNetwork) {
      await _emitOfflineError();
      return;
    }

    try {
      final crew = await _repository.fetchCrew();
      emit(
        state.copyWith(
          status: CrewLoadStatus.success,
          crew: crew,
          isOffline: false,
          errorMessage: null,
        ),
      );
    } catch (e) {
      if (_isOfflineError(e)) {
        await _emitOfflineError();
        return;
      }

      emit(
        state.copyWith(
          status: CrewLoadStatus.failure,
          isOffline: false,
          errorMessage: 'Ошибка сети/сервера. Попробуйте ещё раз.',
        ),
      );
    }
  }

  Future<void> retry() => fetch();

  Future<void> toggleFavorite(CrewMember member) async {
    final already = state.favoriteIds.contains(member.id);
    final nextFavorites = already
        ? state.favorites.where((m) => m.id != member.id).toList(growable: false)
        : <CrewMember>[member, ...state.favorites];
    final nextIds = nextFavorites.map((m) => m.id).toSet();

    emit(
      state.copyWith(
        favorites: nextFavorites,
        favoriteIds: nextIds,
        hasCachedFavorites: nextFavorites.isNotEmpty,
      ),
    );
    await _cache.saveFavorites(nextFavorites);
  }

  bool isFavorite(String crewId) => state.favoriteIds.contains(crewId);

  Future<bool> _hasNetwork() async {
    final res = await _connectivity.checkConnectivity();
    return res != ConnectivityResult.none;
  }

  bool _isOfflineError(Object e) {
    if (e is DioException) {
      if (e.type == DioExceptionType.connectionError ||
          e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout) {
        return true;
      }
      final underlying = e.error;
      if (underlying is SocketException) return true;
      return false;
    }
    return e is SocketException;
  }

  Future<void> _emitOfflineError() async {
    final hasFav = state.favorites.isNotEmpty;
    emit(
      state.copyWith(
        status: CrewLoadStatus.failure,
        isOffline: true,
        errorMessage: hasFav
            ? 'Нет доступа к интернету. Сервис недоступен.'
            : 'Нет доступа к интернету. И избранное пока пустое.',
        hasCachedFavorites: hasFav,
      ),
    );
  }
}


