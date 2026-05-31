import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'dart:io';
import '../models/product_model.dart';
import '../models/favorite_model.dart';
import '../services/hive_service.dart';
import '../services/user_service.dart';
import 'product_detail_page.dart';

class FavoritesPage extends StatefulWidget {
  final UserService userService;

  const FavoritesPage({
    Key? key,
    required this.userService,
  }) : super(key: key);

  @override
  State<FavoritesPage> createState() => _FavoritesPageState();
}

class _FavoritesPageState extends State<FavoritesPage> {
  @override
  Widget build(BuildContext context) {
    final currentUser = widget.userService.currentUser;

    if (currentUser == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Избранное'),
          backgroundColor: Colors.red[300],
          foregroundColor: Colors.white,
        ),
        body: const Center(
          child: Text('Войдите, чтобы просмотреть избранное'),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: const Text('Избранное'),
        backgroundColor: Colors.red[300],
        foregroundColor: Colors.white,
      ),
      body: ValueListenableBuilder(
        valueListenable: HiveService.favoritesBox.listenable(),
        builder: (context, favoritesBox, _) {
          final favoritesBoxTyped = favoritesBox as Box<FavoriteModel>;
          final favoriteProducts = HiveService.getFavoriteProducts(currentUser.id);

          if (favoriteProducts.isEmpty) {
            return const Center(
              child: Text('Нет избранных товаров'),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: favoriteProducts.length,
            itemBuilder: (context, index) {
              final product = favoriteProducts[index];
              return Card(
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
                      HiveService.removeFavorite(currentUser.id, product.id);
                    },
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ProductDetailPage(
                          product: product,
                          userService: widget.userService,
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}


