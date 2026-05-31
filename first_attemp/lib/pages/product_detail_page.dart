import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'dart:io';
import '../models/product_model.dart';
import '../models/favorite_model.dart';
import '../services/hive_service.dart';
import '../services/user_service.dart';
import 'product_edit_page.dart';

class ProductDetailPage extends StatefulWidget {
  final ProductModel product;
  final UserService userService;

  const ProductDetailPage({
    Key? key,
    required this.product,
    required this.userService,
  }) : super(key: key);

  @override
  State<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends State<ProductDetailPage> {
  late ProductModel _product;

  @override
  void initState() {
    super.initState();
    _product = widget.product;
  }

  void _toggleFavorite() {
    if (widget.userService.currentUser != null) {
      HiveService.toggleFavorite(
        widget.userService.currentUser!.id,
        _product.id,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: HiveService.favoritesBox.listenable(),
      builder: (context, favoritesBox, _) {
        final currentIsFavorite = widget.userService.currentUser != null &&
            HiveService.isFavorite(
              widget.userService.currentUser!.id,
              _product.id,
            );
        
        return Scaffold(
          backgroundColor: Colors.grey.shade100,
          appBar: AppBar(
            title: Text(_product.name),
            backgroundColor: Colors.red[300],
            foregroundColor: Colors.white,
            actions: [
              IconButton(
                icon: Icon(
                  currentIsFavorite ? Icons.favorite : Icons.favorite_border,
                  color: currentIsFavorite ? Colors.red : Colors.white,
                ),
                onPressed: _toggleFavorite,
              ),
          if (widget.userService.isManager)
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () {
                // Редактирование будет реализовано через ProductEditPage
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ProductEditPage(
                      userService: widget.userService,
                      product: _product,
                    ),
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
              child: _product.imagePath.startsWith('assets/')
                  ? Image.asset(
                      _product.imagePath,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) {
                        return const Center(
                          child: Icon(Icons.image_not_supported, size: 100),
                        );
                      },
                    )
                  : Image.file(
                      File(_product.imagePath),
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
                          _product.name,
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
                    '\$${_product.price.toStringAsFixed(2)}',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.red[300],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      const Icon(Icons.location_on, color: Colors.grey),
                      const SizedBox(width: 8),
                      Text(
                        _product.location,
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
                        '${_product.reviewCount} отзывов',
                        style: const TextStyle(fontSize: 16),
                      ),
                    ],
                  ),
                  if (_product.badge != null) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.green,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        _product.badge!,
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
                    _product.description.isEmpty
                        ? 'Описание отсутствует'
                        : _product.description,
                    style: const TextStyle(fontSize: 16),
                  ),
                  const SizedBox(height: 24),
                  if (widget.userService.isManager)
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
                                onPressed: () {
                                  HiveService.deleteProduct(_product.id);
                                  Navigator.pop(context);
                                  Navigator.pop(context);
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
  }
}


