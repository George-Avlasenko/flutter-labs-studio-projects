import '../models/product_model.dart';
import '../services/firebase_service.dart';

/// Абстракция для работы с товарами.
/// Нужна, чтобы `ProductBloc` можно было тестировать через Mockito (как в FlutterLabs).
abstract class ProductRepositoryBase {
  Stream<List<ProductModel>> watchProducts();
  Future<List<ProductModel>> getAllProducts();
  Future<ProductModel?> getProduct(String id);
  /// Nullable only to make Mockito argument matchers (`any`) work in unit tests.
  /// В проде `ProductBloc` всегда передаёт не-null.
  Future<void> addProduct(ProductModel? product);
  Future<void> updateProduct(ProductModel? product);
  Future<void> deleteProduct(String id);
}

/// Прод-реализация через FirebaseService.
class FirebaseProductRepository implements ProductRepositoryBase {
  @override
  Stream<List<ProductModel>> watchProducts() => FirebaseService.getProductsStream();

  @override
  Future<List<ProductModel>> getAllProducts() => FirebaseService.getAllProducts();

  @override
  Future<ProductModel?> getProduct(String id) => FirebaseService.getProduct(id);

  @override
  Future<void> addProduct(ProductModel? product) {
    if (product == null) {
      throw ArgumentError.notNull('product');
    }
    return FirebaseService.addProduct(product);
  }

  @override
  Future<void> updateProduct(ProductModel? product) {
    if (product == null) {
      throw ArgumentError.notNull('product');
    }
    return FirebaseService.updateProduct(product);
  }

  @override
  Future<void> deleteProduct(String id) => FirebaseService.deleteProduct(id);
}


