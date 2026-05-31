import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'dart:io';
import '../models/product_model.dart';
import '../bloc/product/product_bloc.dart';
import '../bloc/product/product_state.dart';
import '../bloc/product/product_event.dart';
import '../bloc/user/user_bloc.dart';
import '../bloc/user/user_state.dart';
import '../bloc/favorite/favorite_bloc.dart';
import '../bloc/favorite/favorite_event.dart';
import '../bloc/favorite/favorite_state.dart';
import '../services/remote_config_service.dart';
import '../services/analytics_service.dart';
import 'product_edit_page.dart';

class ProductDetailPage extends StatefulWidget {
  final String productId;

  const ProductDetailPage({
    super.key,
    required this.productId,
  });

  @override
  State<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends State<ProductDetailPage> {
  bool _isFavorite = false;
  bool _isLoadingFavorite = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkFavorite();
      _logViewProduct();
    });
  }

  Future<void> _checkFavorite() async {
    if (!mounted) return;
    final userState = context.read<UserBloc>().state;
    if (userState is UserLoaded && 
        userState.currentUser != null && 
        userState.currentUser!.id.isNotEmpty) {
      final favoriteBloc = context.read<FavoriteBloc>();
      final isFavorite = await favoriteBloc.isFavorite(
        userState.currentUser!.id,
        widget.productId,
      );
      if (mounted) {
        setState(() {
          _isFavorite = isFavorite;
          _isLoadingFavorite = false;
        });
      }
    } else {
      if (mounted) {
        setState(() {
          _isLoadingFavorite = false;
        });
      }
    }
  }

  Future<void> _logViewProduct() async {
    if (!mounted) return;
    final productState = context.read<ProductBloc>().state;
    if (productState is ProductLoaded) {
      try {
        final product = productState.products
            .firstWhere((p) => p.id == widget.productId);
        await AnalyticsService.logProductView(product.id, product.name);
      } catch (e) {
        // Product not found
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final remoteConfig = RemoteConfigService();
    final primaryColor = remoteConfig.primaryColorAsColor;
    debugPrint('🎨 ProductDetailPage: получен primaryColor (hex → Color): $primaryColor');

    return BlocBuilder<ProductBloc, ProductState>(
      builder: (context, productState) {
        if (productState is! ProductLoaded) {
          return Scaffold(
            appBar: AppBar(title: const Text('Загрузка...')),
            body: const Center(child: CircularProgressIndicator()),
          );
        }

        ProductModel? product;
        try {
          product = productState.products.firstWhere((p) => p.id == widget.productId);
        } catch (_) {
          product = null;
        }
        
        if (product == null) {
          return Scaffold(
            appBar: AppBar(
              title: const Text('Товар не найден'),
              backgroundColor: primaryColor,
              foregroundColor: Colors.white,
            ),
            body: const Center(child: Text('Товар не найден')),
          );
        }

        final productNotNull = product;

        return BlocBuilder<UserBloc, UserState>(
          builder: (context, userState) {
            final currentUser = userState is UserLoaded ? userState.currentUser : null;
            final isManager = userState is UserLoaded && userState.isManager;
        
        return Scaffold(
          backgroundColor: Colors.grey.shade100,
          appBar: AppBar(
                title: Text(productNotNull.name),
                backgroundColor: primaryColor,
            foregroundColor: Colors.white,
            actions: [
                  if (remoteConfig.isLikeButtonEnabled && currentUser != null && currentUser.id.isNotEmpty)
              IconButton(
                icon: Icon(
                        _isFavorite ? Icons.favorite : Icons.favorite_border,
                        color: _isFavorite ? Colors.red : Colors.white,
                ),
                      onPressed: _isLoadingFavorite
                          ? null
                          : () async {
                              if (currentUser != null && currentUser.id.isNotEmpty) {
                                final favoriteBloc = context.read<FavoriteBloc>();
                                favoriteBloc.add(
                                  ToggleFavoriteEvent(currentUser.id, widget.productId),
                                );

                                if (_isFavorite) {
                                  await AnalyticsService.logRemoveFromFavorites(widget.productId);
                                } else {
                                  await AnalyticsService.logAddToFavorites(
                                    widget.productId,
                                    productNotNull.name,
                                  );
                                }

                                if (mounted) {
                                  setState(() {
                                    _isFavorite = !_isFavorite;
                                  });
                                }
                              }
                            },
                    ),
                  if (isManager)
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                            builder: (context) => ProductEditPage(product: productNotNull),
                  ),
                );
              },
            ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Изображение
            Container(
              height: 300,
              width: double.infinity,
              color: Colors.white,
                  child: productNotNull.imagePath.startsWith('assets/')
                  ? Image.asset(
                          productNotNull.imagePath,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) {
                        return const Center(
                          child: Icon(Icons.image_not_supported, size: 100),
                        );
                      },
                    )
                  : Image.file(
                          File(productNotNull.imagePath),
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) {
                        return const Center(
                          child: Icon(Icons.image_not_supported, size: 100),
                        );
                      },
                    ),
            ),
            const SizedBox(height: 16),
            // Информация
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                              productNotNull.name,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '\$${productNotNull.price.toStringAsFixed(2)}',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: primaryColor,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      const Icon(Icons.location_on, color: Colors.grey),
                      const SizedBox(width: 8),
                      Text(
                            productNotNull.location,
                        style: const TextStyle(fontSize: 16),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.star, color: Colors.amber),
                      const SizedBox(width: 8),
                      Text(
                            '${productNotNull.reviewCount} отзывов',
                        style: const TextStyle(fontSize: 16),
                      ),
                    ],
                  ),
                      if (productNotNull.badge != null) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.green,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                            productNotNull.badge!,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  const Text(
                    'Описание',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                        productNotNull.description.isEmpty
                        ? 'Описание отсутствует'
                            : productNotNull.description,
                    style: const TextStyle(fontSize: 16),
                  ),
                  const SizedBox(height: 24),
                              if (isManager)
                    ElevatedButton(
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: const Text('Удалить товар?'),
                            content: const Text('Вы уверены, что хотите удалить этот товар?'),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context),
                                child: const Text('Отмена'),
                              ),
                              TextButton(
                                onPressed: () async {
                                  final productBloc = context.read<ProductBloc>();
                                  await AnalyticsService.logProductDeleted(widget.productId);
                                  productBloc.add(DeleteProductEvent(widget.productId));
                                  if (mounted) {
                                  Navigator.pop(context);
                                  Navigator.pop(context);
                                  }
                                },
                                child: const Text('Удалить', style: TextStyle(color: Colors.red)),
                              ),
                            ],
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(double.infinity, 50),
                      ),
                      child: const Text('Удалить товар'),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
      },
    );
      },
    );
  }
}
