import 'package:flutter_bloc/flutter_bloc.dart';
import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../services/firebase_service.dart';
import '../../models/product_model.dart';
import 'favorite_event.dart';
import 'favorite_state.dart';

class FavoriteBloc extends Bloc<FavoriteEvent, FavoriteState> {
  String? _currentUserId;
  StreamSubscription<List<ProductModel>>? _favoritesSubscription;

  FavoriteBloc() : super(const FavoriteInitial()) {
    on<LoadFavoritesEvent>(_onLoadFavorites);
    on<AddFavoriteEvent>(_onAddFavorite);
    on<RemoveFavoriteEvent>(_onRemoveFavorite);
    on<ToggleFavoriteEvent>(_onToggleFavorite);
    on<CheckFavoriteEvent>(_onCheckFavorite);
    on<_UpdateFavoritesEvent>(_onUpdateFavorites);
    on<_ErrorFavoritesEvent>(_onErrorFavorites);
  }
  
  void _onUpdateFavorites(
    _UpdateFavoritesEvent event,
    Emitter<FavoriteState> emit,
  ) {
    debugPrint('🔄 FavoriteBloc: Обновление избранных из потока: ${event.products.length} товаров');
    emit(FavoriteLoaded(event.products));
  }
  
  void _onErrorFavorites(
    _ErrorFavoritesEvent event,
    Emitter<FavoriteState> emit,
  ) {
    emit(FavoriteError(event.message));
  }

  Future<void> _onLoadFavorites(
    LoadFavoritesEvent event,
    Emitter<FavoriteState> emit,
  ) async {
    try {
      debugPrint('🔄 FavoriteBloc: Загрузка избранных для userId: ${event.userId}');
      _currentUserId = event.userId;
      _favoritesSubscription?.cancel();
      
      emit(const FavoriteLoading());
      
      // Сначала загружаем начальные данные
      final initialFavorites = await FirebaseService.getUserFavorites(event.userId);
      debugPrint('📋 FavoriteBloc: Найдено избранных: ${initialFavorites.length}');
      final productIds = initialFavorites.map((f) => f.productId).toList();
      if (productIds.isEmpty) {
        debugPrint('✅ FavoriteBloc: Избранных нет, эмитим пустой список');
        emit(const FavoriteLoaded([]));
      } else {
        final products = <ProductModel>[];
        for (final id in productIds) {
          final product = await FirebaseService.getProduct(id);
          if (product != null) products.add(product);
        }
        debugPrint('✅ FavoriteBloc: Загружено товаров: ${products.length}');
        emit(FavoriteLoaded(products));
      }
      
      // Подписываемся на изменения избранного в Firestore
      _favoritesSubscription = FirebaseService.getFavoritesStream(event.userId)
          .asyncMap((favorites) async {
            final productIds = favorites.map((f) => f.productId).toList();
            if (productIds.isEmpty) return <ProductModel>[];
            
            final products = <ProductModel>[];
            for (final id in productIds) {
              final product = await FirebaseService.getProduct(id);
              if (product != null) products.add(product);
            }
            return products;
          })
          .listen(
            (products) {
              // Используем add() для отправки события, которое обновит состояние
              add(_UpdateFavoritesEvent(products));
            },
            onError: (error) {
              add(_ErrorFavoritesEvent(error.toString()));
            },
          );
    } catch (e) {
      emit(FavoriteError(e.toString()));
    }
  }

  Future<void> _onAddFavorite(
    AddFavoriteEvent event,
    Emitter<FavoriteState> emit,
  ) async {
    try {
      await FirebaseService.addFavorite(event.userId, event.productId);
    } catch (e) {
      emit(FavoriteError(e.toString()));
    }
  }

  Future<void> _onRemoveFavorite(
    RemoveFavoriteEvent event,
    Emitter<FavoriteState> emit,
  ) async {
    try {
      await FirebaseService.removeFavorite(event.userId, event.productId);
    } catch (e) {
      emit(FavoriteError(e.toString()));
    }
  }

  Future<void> _onToggleFavorite(
    ToggleFavoriteEvent event,
    Emitter<FavoriteState> emit,
  ) async {
    try {
      debugPrint('🔄 FavoriteBloc: Переключение избранного для userId: ${event.userId}, productId: ${event.productId}');
      
      // Если состояние уже загружено, обновляем его оптимистично
      if (state is FavoriteLoaded) {
        final currentState = state as FavoriteLoaded;
        final currentProducts = List<ProductModel>.from(currentState.favoriteProducts);
        final isCurrentlyFavorite = currentProducts.any((p) => p.id == event.productId);
        
        if (isCurrentlyFavorite) {
          // Удаляем из избранного
          currentProducts.removeWhere((p) => p.id == event.productId);
          debugPrint('✅ FavoriteBloc: Товар удален из избранного (оптимистично)');
        } else {
          // Добавляем в избранное - нужно получить товар
          final product = await FirebaseService.getProduct(event.productId);
          if (product != null) {
            currentProducts.add(product);
            debugPrint('✅ FavoriteBloc: Товар добавлен в избранное (оптимистично)');
          }
        }
        emit(FavoriteLoaded(currentProducts));
      }
      
      // Выполняем реальное переключение в Firestore
      await FirebaseService.toggleFavorite(event.userId, event.productId);
      debugPrint('✅ FavoriteBloc: Избранное переключено в Firestore, состояние обновится через поток');
      
      // Если поток еще не подписан, загружаем избранные заново
      if (_currentUserId == event.userId && _favoritesSubscription == null) {
        debugPrint('⚠️ FavoriteBloc: Поток не подписан, загружаем избранные заново');
        add(LoadFavoritesEvent(event.userId));
      }
    } catch (e) {
      debugPrint('❌ FavoriteBloc: Ошибка переключения избранного: $e');
      // В случае ошибки перезагружаем избранные
      if (_currentUserId == event.userId) {
        add(LoadFavoritesEvent(event.userId));
      } else {
        emit(FavoriteError(e.toString()));
      }
    }
  }

  Future<void> _onCheckFavorite(
    CheckFavoriteEvent event,
    Emitter<FavoriteState> emit,
  ) async {
    try {
      final isFavorite = await FirebaseService.isFavorite(event.userId, event.productId);
      emit(FavoriteChecked(isFavorite));
    } catch (e) {
      emit(FavoriteError(e.toString()));
    }
  }

  Future<List<ProductModel>> getFavoriteProducts(String userId) async {
    return await FirebaseService.getFavoriteProducts(userId);
  }

  Future<bool> isFavorite(String userId, String productId) async {
    return await FirebaseService.isFavorite(userId, productId);
  }

  @override
  Future<void> close() {
    _favoritesSubscription?.cancel();
    return super.close();
  }
}

// Внутренние события для обновления состояния из потока
class _UpdateFavoritesEvent extends FavoriteEvent {
  final List<ProductModel> products;
  const _UpdateFavoritesEvent(this.products);
  @override
  List<Object?> get props => [products];
}

class _ErrorFavoritesEvent extends FavoriteEvent {
  final String message;
  const _ErrorFavoritesEvent(this.message);
  @override
  List<Object?> get props => [message];
}
