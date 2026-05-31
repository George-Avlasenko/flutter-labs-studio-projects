import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../models/product_model.dart';
import '../bloc/product/product_bloc.dart';
import '../bloc/product/product_event.dart';
import '../services/analytics_service.dart';

class ProductEditPage extends StatefulWidget {

  // БЫЛО: final UserService userService; (не использовался)
  // СТАЛО: Без userService - использует Provider внутри
  final ProductModel? product;

  const ProductEditPage({
    Key? key,
    this.product,
  }) : super(key: key);

  @override
  State<ProductEditPage> createState() => _ProductEditPageState();
}

class _ProductEditPageState extends State<ProductEditPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final _locationController = TextEditingController();
  final _reviewCountController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _badgeController = TextEditingController();
  String _imagePath = 'assets/images/1.png';
  bool _isLiked = false;

  @override
  void initState() {
    super.initState();
    if (widget.product != null) {
      _nameController.text = widget.product!.name;
      _priceController.text = widget.product!.price.toString();
      _locationController.text = widget.product!.location;
      _reviewCountController.text = widget.product!.reviewCount.toString();
      _descriptionController.text = widget.product!.description;
      _badgeController.text = widget.product!.badge ?? '';
      _imagePath = widget.product!.imagePath;
      _isLiked = widget.product!.isLiked;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _locationController.dispose();
    _reviewCountController.dispose();
    _descriptionController.dispose();
    _badgeController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        _imagePath = image.path;
      });
    }
  }

  Future<void> _saveProduct() async {
    if (_formKey.currentState!.validate()) {
      final product = ProductModel(
        id: widget.product?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
        name: _nameController.text,
        price: double.tryParse(_priceController.text) ?? 0.0,
        imagePath: _imagePath,
        location: _locationController.text,
        reviewCount: int.tryParse(_reviewCountController.text) ?? 0,
        description: _descriptionController.text,
        isLiked: _isLiked,
        badge: _badgeController.text.isEmpty ? null : _badgeController.text,
        createdAt: widget.product?.createdAt,
        updatedAt: DateTime.now(),
      );

      final productBloc = context.read<ProductBloc>();

      if (widget.product != null) {
        await AnalyticsService.logProductUpdated(product.id);
        productBloc.add(UpdateProductEvent(product));
      } else {
        await AnalyticsService.logProductAdded(product.id, product.name);
        productBloc.add(AddProductEvent(product));
      }

      if (mounted) {
      Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: Text(widget.product == null ? 'Добавить товар' : 'Редактировать товар'),
        backgroundColor: Colors.red[300],
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Изображение
              Center(
                child: GestureDetector(
                  onTap: _pickImage,
                  child: Container(
                    height: 200,
                    width: 200,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey),
                    ),
                    child: _imagePath.startsWith('assets/')
                        ? Image.asset(
                            _imagePath,
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) {
                              return const Icon(Icons.image_not_supported);
                            },
                          )
                        : Image.file(
                            File(_imagePath),
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) {
                              return const Icon(Icons.image_not_supported);
                            },
                          ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextButton.icon(
                onPressed: _pickImage,
                icon: const Icon(Icons.image),
                label: const Text('Выбрать изображение'),
              ),
              const SizedBox(height: 24),
              // Название
              TextFormField(
                key: const Key('productNameField'),
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Название',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Введите название';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              // Цена
              TextFormField(
                controller: _priceController,
                decoration: const InputDecoration(
                  labelText: 'Цена',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Введите цену';
                  }
                  if (double.tryParse(value) == null) {
                    return 'Введите корректную цену';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              // Расположение
              TextFormField(
                controller: _locationController,
                decoration: const InputDecoration(
                  labelText: 'Расположение',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Введите расположение';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              // Количество отзывов
              TextFormField(
                controller: _reviewCountController,
                decoration: const InputDecoration(
                  labelText: 'Количество отзывов',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Введите количество отзывов';
                  }
                  if (int.tryParse(value) == null) {
                    return 'Введите корректное число';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              // Описание
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Описание',
                  border: OutlineInputBorder(),
                ),
                maxLines: 4,
              ),
              const SizedBox(height: 16),
              // Бейдж
              TextFormField(
                controller: _badgeController,
                decoration: const InputDecoration(
                  labelText: 'Бейдж (например, "New", "20% OFF")',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              // Лайк
              CheckboxListTile(
                title: const Text('Лайк'),
                value: _isLiked,
                onChanged: (value) {
                  setState(() {
                    _isLiked = value ?? false;
                  });
                },
              ),
              const SizedBox(height: 24),
              // Кнопка сохранения
              ElevatedButton(
                key: const Key('saveProductBtn'),
                onPressed: () => _saveProduct(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red[300],
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 50),
                ),
                child: const Text('Сохранить'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}


