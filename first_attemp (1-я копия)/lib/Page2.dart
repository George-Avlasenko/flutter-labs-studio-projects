// page2.dart
import 'package:flutter/material.dart';
import 'dart:io';
import 'services/user_service.dart';
import 'models/product_model.dart';
import 'pages/product_detail_page.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'bloc/product/product_bloc.dart';
import 'bloc/product/product_state.dart';
import 'bloc/favorite/favorite_bloc.dart';
import 'bloc/favorite/favorite_event.dart';
import 'bloc/favorite/favorite_state.dart';
import 'bloc/user/user_bloc.dart';
import 'bloc/user/user_state.dart';
import 'services/remote_config_service.dart';
import 'widgets/animated_favorite_button.dart';

class Page2 extends StatelessWidget {
  const Page2({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      body: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Column(
            children: [
              const SizedBox(height: 8),
              _buildTopRow(context),
              const SizedBox(height: 8),
              _buildSearchRow(context),
              const SizedBox(height: 18),
              _buildSectionTitle(),
              const SizedBox(height: 12),
              Expanded(child: _buildGrid(context)),
            ],
          ),
        ),
      ),
    );
  }

  // Верхняя панель (как в Page1)
  Widget _buildTopRow(BuildContext context) {
    return               Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        IconButton(

          style: IconButton.styleFrom(
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(22),
            ),
          ),

          onPressed: () {},

          icon: Icon(Icons.grid_view_rounded, color: Colors.red[300]),
        ),

        Row(
          children: [
            Container(
              width: 30,
              height: 30,
              margin: const EdgeInsets.only(right: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 3,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: IconButton(
                padding: EdgeInsets.zero,
                iconSize: 15,
                icon: const Icon(Icons.shopping_cart_outlined, color: Colors.grey),
                onPressed: () {},
              ),
            ),
            const CircleAvatar(
              radius: 18,
              backgroundImage: AssetImage('assets/images/photo_2023-08-25_21-26-08.jpg'),
            ),
          ],
        ),
      ],
    );
  }

  // Поисковая строка + кнопка фильтра (как в Page1)
  Widget _buildSearchRow(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: TextField(
            decoration: InputDecoration(
              hintText: '   Search...',
              hintStyle: const TextStyle(color: Colors.grey),
              suffixIcon: const Icon(
                Icons.search,
                color: Colors.grey,
              ),
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(vertical: 0),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Container(
          decoration: BoxDecoration(
            color: Colors.red[300],
            borderRadius: BorderRadius.circular(12),
          ),
          child: IconButton(
            onPressed: () {},
            icon: const Icon(Icons.tune, color: Colors.white),
          ),
        ),
      ],
    );
  }

  // Заголовок раздела и кнопка сортировки
  Widget _buildSectionTitle() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(
          'Sports Shoes',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: const [
              Text('Sort By', style: TextStyle(fontSize: 12, color: Colors.grey)),
              SizedBox(width: 6),
              Icon(Icons.keyboard_arrow_down, size: 18, color: Colors.grey),
            ],
          ),
        ),
      ],
    );
  }

  // Сетка карточек (2 колонки)
  Widget _buildGrid(BuildContext context) {
    return BlocBuilder<ProductBloc, ProductState>(
      builder: (context, state) {
        if (state is! ProductLoaded) {
          return const Center(child: CircularProgressIndicator());
        }
        
        final products = state.products;
        
        if (products.isEmpty) {
          return const Center(child: Text('Нет товаров'));
        }

    return GridView.builder(
      padding: const EdgeInsets.only(bottom: 24, top: 6),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.74,
      ),
          itemCount: products.length,
      itemBuilder: (context, index) {
            final product = products[index];
            return _ShoeCard(
              product: product,
              onTap: () {
                // ИЗМЕНЕНО: Передаем только productId вместо product и userService
                // БЫЛО: ProductDetailPage(product: product, userService: userService)
                // СТАЛО: ProductDetailPage(productId: product.id) - использует Provider внутри
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ProductDetailPage(
                      productId: product.id,
                    ),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}

// Виджет карточки товара
// ИЗМЕНЕНО: Удален параметр userService, добавлен Consumer2
// БЫЛО: final UserService userService; (передавался как параметр)
// СТАЛО: Consumer2<UserService, FavoriteProvider> - получает через Provider
class _ShoeCard extends StatefulWidget {
  final ProductModel product;
  final VoidCallback onTap;
  
  const _ShoeCard({
    Key? key,
    required this.product,
    required this.onTap,
  }) : super(key: key);

  @override
  State<_ShoeCard> createState() => _ShoeCardState();
}

class _ShoeCardState extends State<_ShoeCard> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<UserBloc, UserState>(
      builder: (context, userState) {
        final currentUser = userState is UserLoaded ? userState.currentUser : null;
        return BlocBuilder<FavoriteBloc, FavoriteState>(
          builder: (context, favoriteState) {
            bool isFavorite = false;
            if (currentUser != null && favoriteState is FavoriteLoaded) {
              isFavorite = favoriteState.favoriteProducts.any((p) => p.id == widget.product.id);
            }

            final likesEnabled = RemoteConfigService().isLikeButtonEnabled;

            return GestureDetector(
              onTapDown: (_) => setState(() => _isPressed = true),
              onTapUp: (_) => setState(() => _isPressed = false),
              onTapCancel: () => setState(() => _isPressed = false),
              onTap: widget.onTap,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeInOut,
                transform: Matrix4.identity()..scale(_isPressed ? 0.95 : 1.0),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: const [],
                ),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              if (widget.product.badge != null)
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFEEF7F7),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    widget.product.badge!,
                                    style: const TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.green,
                                    ),
                                  ),
                                )
                              else
                                const SizedBox(width: 1),
                              if (likesEnabled && currentUser != null)
                                AnimatedFavoriteButton(
                                  isFavorite: isFavorite,
                                  onTap: () {
                                    context.read<FavoriteBloc>().add(
                                          ToggleFavoriteEvent(currentUser.id, widget.product.id),
                                        );
                                  },
                                )
                              else
                                const SizedBox(width: 1),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Expanded(
                            child: Center(
                              child: Container(
                                width: 110,
                                height: 110,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: const RadialGradient(
                                    colors: [Color(0x35A9F862), Colors.white],
                                    center: Alignment(-0.2, -0.4),
                                    radius: 0.9,
                                  ),
                                  boxShadow: const [],
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: widget.product.imagePath.startsWith('assets/')
                                      ? Image.asset(
                                          widget.product.imagePath,
                                          fit: BoxFit.contain,
                                          errorBuilder: (context, error, stackTrace) {
                                            return const Icon(Icons.image_not_supported);
                                          },
                                        )
                                      : Image.file(
                                          File(widget.product.imagePath),
                                          fit: BoxFit.contain,
                                          errorBuilder: (context, error, stackTrace) {
                                            return const Icon(Icons.image_not_supported);
                                          },
                                        ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(widget.product.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                          const SizedBox(height: 6),
                          Text(
                            '\$${widget.product.price.toStringAsFixed(2)}',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              const Icon(Icons.star, size: 14, color: Colors.amber),
                              const SizedBox(width: 4),
                              Text('${widget.product.reviewCount}', style: const TextStyle(fontSize: 12)),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Positioned(
                      bottom: 10,
                      right: 10,
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: Colors.red[300],
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: const [],
                        ),
                        child: const Icon(Icons.add, color: Colors.white, size: 20),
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
