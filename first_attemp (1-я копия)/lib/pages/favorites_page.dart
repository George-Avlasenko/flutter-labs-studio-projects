import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'dart:io';
import '../models/product_model.dart';
import '../bloc/user/user_bloc.dart';
import '../bloc/user/user_state.dart';
import '../bloc/favorite/favorite_bloc.dart';
import '../bloc/favorite/favorite_event.dart';
import '../bloc/favorite/favorite_state.dart';
import '../services/remote_config_service.dart';
import 'product_detail_page.dart';

class FavoritesPage extends StatefulWidget {
  const FavoritesPage({super.key});

  @override
  State<FavoritesPage> createState() => _FavoritesPageState();
}

class _FavoritesPageState extends State<FavoritesPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _headerAnimationController;
  late final Animation<double> _headerScale;
  late final Animation<double> _headerOpacity;

  @override
  void initState() {
    super.initState();
    _headerAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    );

    final headerCurve = CurvedAnimation(
      parent: _headerAnimationController,
      curve: Curves.easeOutCubic,
    );

    _headerOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(headerCurve);

    _headerScale = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 1.05), weight: 85),
      TweenSequenceItem(tween: Tween(begin: 1.05, end: 1.0), weight: 15),
    ]).animate(headerCurve);

    _headerAnimationController.forward();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final userState = context.read<UserBloc>().state;
      if (userState is UserLoaded && 
          userState.currentUser != null && 
          userState.currentUser!.id.isNotEmpty) {
        context.read<FavoriteBloc>().add(LoadFavoritesEvent(userState.currentUser!.id));
      }
    });
  }

  @override
  void dispose() {
    _headerAnimationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final likesEnabled = RemoteConfigService().isLikeButtonEnabled;
    if (!likesEnabled) {
      return Scaffold(
        backgroundColor: Colors.grey.shade100,
        appBar: AppBar(
          title: FadeTransition(
            opacity: _headerOpacity,
            child: ScaleTransition(
              scale: _headerScale,
              child: const Text('Избранное'),
            ),
          ),
          backgroundColor: Colors.red[300],
          foregroundColor: Colors.white,
        ),
        body: const Center(
          child: Text('Лайки отключены (Remote Config)'),
        ),
      );
    }

    return BlocBuilder<UserBloc, UserState>(
      builder: (context, userState) {
        final currentUser = userState is UserLoaded ? userState.currentUser : null;

        if (currentUser == null || currentUser.id.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          title: FadeTransition(
            opacity: _headerOpacity,
            child: ScaleTransition(
              scale: _headerScale,
              child: const Text('Избранное'),
            ),
          ),
          backgroundColor: Colors.red[300],
          foregroundColor: Colors.white,
        ),
        body: const Center(
          child: Text('Войдите, чтобы просмотреть избранное'),
        ),
      );
    }

        return BlocBuilder<FavoriteBloc, FavoriteState>(
          builder: (context, favoriteState) {
            if (favoriteState is FavoriteLoading || favoriteState is FavoriteInitial) {
              return Scaffold(
                backgroundColor: Colors.grey.shade100,
                appBar: AppBar(
                  title: FadeTransition(
                    opacity: _headerOpacity,
                    child: ScaleTransition(
                      scale: _headerScale,
                      child: const Text('Избранное'),
                    ),
                  ),
                  backgroundColor: Colors.red[300],
                  foregroundColor: Colors.white,
                ),
                body: const Center(child: CircularProgressIndicator()),
              );
            }
            
            if (favoriteState is FavoriteError) {
              return Scaffold(
                backgroundColor: Colors.grey.shade100,
                appBar: AppBar(
                  title: FadeTransition(
                    opacity: _headerOpacity,
                    child: ScaleTransition(
                      scale: _headerScale,
                      child: const Text('Избранное'),
                    ),
                  ),
                  backgroundColor: Colors.red[300],
                  foregroundColor: Colors.white,
                ),
                body: Center(
                  child: Text('Ошибка: ${favoriteState.message}'),
                ),
              );
            }
            
            if (favoriteState is FavoriteLoaded) {
              final favoriteProducts = favoriteState.favoriteProducts;

        if (favoriteProducts.isEmpty) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: FadeTransition(
          opacity: _headerOpacity,
          child: ScaleTransition(
            scale: _headerScale,
            child: const Text('Избранное'),
          ),
        ),
        backgroundColor: Colors.red[300],
        foregroundColor: Colors.white,
      ),
            body: const Center(
              child: Text('Нет избранных товаров'),
            ),
            );
          }

        return Scaffold(
          backgroundColor: Colors.grey.shade100,
          appBar: AppBar(
            title: FadeTransition(
              opacity: _headerOpacity,
              child: ScaleTransition(
                scale: _headerScale,
                child: const Text('Избранное'),
              ),
            ),
            backgroundColor: Colors.red[300],
            foregroundColor: Colors.white,
          ),
          body: _StaggeredFavoritesList(
            favoriteProducts: favoriteProducts,
            currentUserId: currentUser.id,
          ),
              );
            }

            return Scaffold(
              appBar: AppBar(
                title: FadeTransition(
                  opacity: _headerOpacity,
                  child: ScaleTransition(
                    scale: _headerScale,
                    child: const Text('Избранное'),
                  ),
                ),
                backgroundColor: Colors.red[300],
                foregroundColor: Colors.white,
              ),
              body: const Center(child: CircularProgressIndicator()),
            );
          },
          );
        },
    );
  }
}

class _StaggeredFavoritesList extends StatefulWidget {
  final List<ProductModel> favoriteProducts;
  final String currentUserId;

  const _StaggeredFavoritesList({
    required this.favoriteProducts,
    required this.currentUserId,
  });

  @override
  State<_StaggeredFavoritesList> createState() => _StaggeredFavoritesListState();
}

class _StaggeredFavoritesListState extends State<_StaggeredFavoritesList>
    with SingleTickerProviderStateMixin {
  late final AnimationController _staggerController;

  @override
  void initState() {
    super.initState();
    _staggerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );
    _staggerController.forward();
  }

  @override
  void dispose() {
    _staggerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: widget.favoriteProducts.length,
      itemBuilder: (context, index) {
        final product = widget.favoriteProducts[index];

        final delay = index * 0.15;
        final animation = Tween<double>(begin: 0.0, end: 1.0).animate(
          CurvedAnimation(
            parent: _staggerController,
            curve: Interval(
              delay.clamp(0.0, 0.85),
              (delay + 0.15).clamp(0.0, 1.0),
              curve: Curves.easeInOutBack,
            ),
          ),
        );

        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(-0.5, 0),
              end: Offset.zero,
            ).animate(animation),
            child: RotationTransition(
              turns: Tween<double>(begin: -0.1, end: 0.0).animate(animation),
              child: ScaleTransition(
                scale: animation,
                child: Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: product.imagePath.startsWith('assets/')
                        ? Image.asset(
                            product.imagePath,
                            width: 60,
                            height: 60,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return const Icon(Icons.image_not_supported);
                            },
                          )
                        : Image.file(
                            File(product.imagePath),
                            width: 60,
                            height: 60,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return const Icon(Icons.image_not_supported);
                            },
                          ),
                    title: Text(product.name),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('\$${product.price.toStringAsFixed(2)}'),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(Icons.location_on, size: 12, color: Colors.grey),
                            const SizedBox(width: 4),
                            Text(
                              product.location,
                              style: const TextStyle(fontSize: 12),
                            ),
                          ],
                        ),
                      ],
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.favorite, color: Colors.red),
                      onPressed: () {
                        context.read<FavoriteBloc>().add(
                              RemoveFavoriteEvent(widget.currentUserId, product.id),
                            );
                      },
                    ),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ProductDetailPage(
                            productId: product.id,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
