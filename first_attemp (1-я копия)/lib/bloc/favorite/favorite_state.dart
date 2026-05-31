import 'package:equatable/equatable.dart';
import '../../models/product_model.dart';

abstract class FavoriteState extends Equatable {
  const FavoriteState();

  @override
  List<Object?> get props => [];
}

class FavoriteInitial extends FavoriteState {
  const FavoriteInitial();
}

class FavoriteLoading extends FavoriteState {
  const FavoriteLoading();
}

class FavoriteLoaded extends FavoriteState {
  final List<ProductModel> favoriteProducts;

  const FavoriteLoaded(this.favoriteProducts);

  @override
  List<Object?> get props => [favoriteProducts];
}

class FavoriteError extends FavoriteState {
  final String message;

  const FavoriteError(this.message);

  @override
  List<Object?> get props => [message];
}

class FavoriteChecked extends FavoriteState {
  final bool isFavorite;

  const FavoriteChecked(this.isFavorite);

  @override
  List<Object?> get props => [isFavorite];
}



