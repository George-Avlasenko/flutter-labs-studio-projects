import 'package:equatable/equatable.dart';

abstract class FavoriteEvent extends Equatable {
  const FavoriteEvent();

  @override
  List<Object?> get props => [];
}

class LoadFavoritesEvent extends FavoriteEvent {
  final String userId;

  const LoadFavoritesEvent(this.userId);

  @override
  List<Object?> get props => [userId];
}

class AddFavoriteEvent extends FavoriteEvent {
  final String userId;
  final String productId;

  const AddFavoriteEvent(this.userId, this.productId);

  @override
  List<Object?> get props => [userId, productId];
}

class RemoveFavoriteEvent extends FavoriteEvent {
  final String userId;
  final String productId;

  const RemoveFavoriteEvent(this.userId, this.productId);

  @override
  List<Object?> get props => [userId, productId];
}

class ToggleFavoriteEvent extends FavoriteEvent {
  final String userId;
  final String productId;

  const ToggleFavoriteEvent(this.userId, this.productId);

  @override
  List<Object?> get props => [userId, productId];
}

class CheckFavoriteEvent extends FavoriteEvent {
  final String userId;
  final String productId;

  const CheckFavoriteEvent(this.userId, this.productId);

  @override
  List<Object?> get props => [userId, productId];
}



