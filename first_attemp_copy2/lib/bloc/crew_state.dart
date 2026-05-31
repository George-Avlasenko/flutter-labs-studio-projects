import 'package:equatable/equatable.dart';

import '../models/crew_member.dart';

enum CrewLoadStatus { initial, loading, success, failure }

class CrewState extends Equatable {
  const CrewState({
    required this.status,
    required this.crew,
    required this.favorites,
    required this.favoriteIds,
    required this.isOffline,
    required this.errorMessage,
    required this.hasCachedFavorites,
  });

  final CrewLoadStatus status;
  final List<CrewMember> crew;
  final List<CrewMember> favorites;
  final Set<String> favoriteIds;
  final bool isOffline;
  final String? errorMessage;
  final bool hasCachedFavorites;

  const CrewState.initial()
      : status = CrewLoadStatus.initial,
        crew = const <CrewMember>[],
        favorites = const <CrewMember>[],
        favoriteIds = const <String>{},
        isOffline = false,
        errorMessage = null,
        hasCachedFavorites = false;

  static const Object _noChange = Object();

  CrewState copyWith({
    CrewLoadStatus? status,
    List<CrewMember>? crew,
    List<CrewMember>? favorites,
    Set<String>? favoriteIds,
    bool? isOffline,
    Object? errorMessage = _noChange,
    bool? hasCachedFavorites,
  }) {
    return CrewState(
      status: status ?? this.status,
      crew: crew ?? this.crew,
      favorites: favorites ?? this.favorites,
      favoriteIds: favoriteIds ?? this.favoriteIds,
      isOffline: isOffline ?? this.isOffline,
      errorMessage: identical(errorMessage, _noChange) ? this.errorMessage : errorMessage as String?,
      hasCachedFavorites: hasCachedFavorites ?? this.hasCachedFavorites,
    );
  }

  @override
  List<Object?> get props => [
        status,
        crew,
        favorites,
        favoriteIds,
        isOffline,
        errorMessage,
        hasCachedFavorites,
      ];
}


