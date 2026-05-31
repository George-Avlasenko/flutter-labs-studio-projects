import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'dart:async';
import '../models/product_model.dart';
import '../models/user_model.dart';
import '../models/favorite_model.dart';

class FirebaseService {
  /// Test mode (аналогично `testMode: true` в FlutterLabs).
  /// В этом режиме Firebase/Firestore НЕ используются — данные хранятся в памяти.
  static bool testMode = false;

  static FirebaseFirestore get _firestore => FirebaseFirestore.instance;

  // ===== In-memory storage for testMode =====
  static final StreamController<List<ProductModel>> _testProductsController =
      StreamController<List<ProductModel>>.broadcast();
  static final List<ProductModel> _testProducts = <ProductModel>[];

  static final List<UserModel> _testUsers = <UserModel>[];

  static final Map<String, Set<String>> _testFavoriteProductIdsByUser =
      <String, Set<String>>{};
  static final Map<String, StreamController<List<FavoriteModel>>>
      _testFavoritesControllers =
      <String, StreamController<List<FavoriteModel>>>{};

  static Future<void> enableTestMode({UserModel? currentUser}) async {
    testMode = true;
    _testProducts.clear();
    _testUsers.clear();
    _testFavoriteProductIdsByUser.clear();
    for (final c in _testFavoritesControllers.values) {
      c.close();
    }
    _testFavoritesControllers.clear();

    // Минимальный набор данных, чтобы UI не был пустой.
    await _createDefaultProducts();

    if (currentUser != null) {
      _testUsers.add(currentUser);
    } else {
      await _createDefaultUsers();
    }

    _testProductsController.add(List<ProductModel>.unmodifiable(_testProducts));
  }

  // Инициализация Firestore с поддержкой оффлайн
  static Future<void> init() async {
    if (testMode) {
      // Никакой Firebase.initializeApp/Firestore в тестовом режиме.
      return;
    }
    try {
      final app = Firebase.app();
      final options = app.options;
      if (options.projectId == 'placeholder-project') {
        throw Exception(
          'Обнаружен файл-заглушка google-services.json!\n'
          'Необходимо заменить его на настоящий файл из Firebase Console.'
        );
      }
      
      // Firestore автоматически включает оффлайн персистентность на мобильных платформах
      // Для явного включения можно использовать enablePersistence()
      await initializeDefaultData();
    } catch (e) {
      final errorString = e.toString();
      debugPrint('FirebaseService.init error: $errorString');
      debugPrint('Error type: ${e.runtimeType}');
      
      // Проверяем сначала на permission-denied (самая частая ошибка после создания БД)
      if (errorString.contains('permission-denied') || 
          errorString.contains('PERMISSION_DENIED') ||
          errorString.contains('does not have permission') ||
          errorString.contains('правила безопасности') ||
          errorString.contains('Ошибка доступа к Firestore')) {
        final projectId = Firebase.app().options.projectId;
        throw Exception(
          '❌ Ошибка доступа к Firestore: правила безопасности блокируют доступ!\n\n'
        );
      }
      
      // Если ошибка связана с невключенным Firestore API
      if (errorString.contains('API has not been used') ||
          errorString.contains('it is disabled') ||
          errorString.contains('Cloud Firestore API')) {
        final projectId = Firebase.app().options.projectId;
        throw Exception(
          '❌ Firestore API не включен в проекте\n\n'

        );
      }
      
      // Если база данных Firestore не создана
      if (errorString.contains('NOT_FOUND') || 
          errorString.contains('database') && errorString.contains('does not exist')) {
        final projectId = Firebase.app().options.projectId;
        throw Exception(
          '❌ База данных Firestore не создана!\n\n'
        );
      }
      
      // Для других ошибок пробрасываем как есть
      rethrow;
    }
  }

  // Коллекции Firestore (без конвертеров, работаем с Map напрямую)
  static CollectionReference<Map<String, dynamic>> get productsCollection =>
      _firestore.collection('products');

  static CollectionReference<Map<String, dynamic>> get usersCollection =>
      _firestore.collection('users');

  static CollectionReference<Map<String, dynamic>> get favoritesCollection =>
      _firestore.collection('favorites');

  // Продукты
  static Stream<List<ProductModel>> getProductsStream() {
    if (testMode) {
      // Дадим сразу текущее значение, затем обновления.
      return (() async* {
        yield List<ProductModel>.unmodifiable(_testProducts);
        yield* _testProductsController.stream;
      })();
    }
    return productsCollection.snapshots().map((snapshot) =>
        snapshot.docs.map((doc) {
          final data = doc.data();
          data['id'] = doc.id;
          return ProductModel.fromMap(data);
        }).toList());
  }

  static Future<List<ProductModel>> getAllProducts() async {
    if (testMode) {
      return List<ProductModel>.unmodifiable(_testProducts);
    }
    final snapshot = await productsCollection.get();
    return snapshot.docs.map((doc) {
      final data = doc.data();
      data['id'] = doc.id;
      return ProductModel.fromMap(data);
    }).toList();
  }

  static Future<ProductModel?> getProduct(String id) async {
    if (testMode) {
      try {
        return _testProducts.firstWhere((p) => p.id == id);
      } catch (_) {
        return null;
      }
    }
    final doc = await productsCollection.doc(id).get();
    if (!doc.exists) return null;
    final data = doc.data()!;
    data['id'] = doc.id;
    return ProductModel.fromMap(data);
  }

  static Future<void> addProduct(ProductModel product) async {
    if (testMode) {
      // Вставляем в начало, чтобы сразу попадал в "take(4)" на главной.
      _testProducts.removeWhere((p) => p.id == product.id);
      _testProducts.insert(0, product);
      _testProductsController.add(List<ProductModel>.unmodifiable(_testProducts));
      return;
    }
    final data = product.toMap();
    data.remove('id'); // Firestore сам создаст ID или используем свой
    await productsCollection.doc(product.id).set(data);
  }

  static Future<void> updateProduct(ProductModel product) async {
    if (testMode) {
      final idx = _testProducts.indexWhere((p) => p.id == product.id);
      if (idx >= 0) {
        _testProducts[idx] = product;
        _testProductsController.add(List<ProductModel>.unmodifiable(_testProducts));
      }
      return;
    }
    final data = product.toMap();
    data.remove('id');
    await productsCollection.doc(product.id).update(data);
  }

  static Future<void> deleteProduct(String id) async {
    if (testMode) {
      _testProducts.removeWhere((p) => p.id == id);
      _testProductsController.add(List<ProductModel>.unmodifiable(_testProducts));
      return;
    }
    await productsCollection.doc(id).delete();
  }

  // Пользователи
  static Future<List<UserModel>> getAllUsers() async {
    if (testMode) {
      return List<UserModel>.unmodifiable(_testUsers);
    }
    final snapshot = await usersCollection.get();
    return snapshot.docs.map((doc) {
      final data = doc.data();
      data['id'] = doc.id;
      return UserModel.fromMap(data);
    }).toList();
  }

  static Future<UserModel?> getUser(String id) async {
    if (testMode) {
      try {
        return _testUsers.firstWhere((u) => u.id == id);
      } catch (_) {
        return null;
      }
    }
    final doc = await usersCollection.doc(id).get();
    if (!doc.exists) return null;
    final data = doc.data()!;
    data['id'] = doc.id;
    return UserModel.fromMap(data);
  }

  // Избранное
  static Stream<List<FavoriteModel>> getFavoritesStream(String userId) {
    if (testMode) {
      final controller = _testFavoritesControllers.putIfAbsent(
        userId,
        () => StreamController<List<FavoriteModel>>.broadcast(),
      );
      // пушим текущее состояние
      scheduleMicrotask(() {
        controller.add(_buildTestFavorites(userId));
      });
      return controller.stream;
    }
    return favoritesCollection
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) {
          final data = doc.data();
          data['id'] = doc.id;
          return FavoriteModel.fromMap(data);
        }).toList());
  }

  static Future<List<FavoriteModel>> getUserFavorites(String userId) async {
    if (testMode) {
      return _buildTestFavorites(userId);
    }
    final snapshot = await favoritesCollection
        .where('userId', isEqualTo: userId)
        .get();
    return snapshot.docs.map((doc) {
      final data = doc.data();
      data['id'] = doc.id;
      return FavoriteModel.fromMap(data);
    }).toList();
  }

  static Future<List<ProductModel>> getFavoriteProducts(String userId) async {
    final favorites = await getUserFavorites(userId);
    final productIds = favorites.map((f) => f.productId).toList();
    if (productIds.isEmpty) return [];
    
    final products = <ProductModel>[];
    for (final id in productIds) {
      final product = await getProduct(id);
      if (product != null) products.add(product);
    }
    return products;
  }

  static Future<bool> isFavorite(String userId, String productId) async {
    if (testMode) {
      return _testFavoriteProductIdsByUser[userId]?.contains(productId) ?? false;
    }
    final snapshot = await favoritesCollection
        .where('userId', isEqualTo: userId)
        .where('productId', isEqualTo: productId)
        .limit(1)
        .get();
    return snapshot.docs.isNotEmpty;
  }

  static Future<void> addFavorite(String userId, String productId) async {
    if (testMode) {
      final set = _testFavoriteProductIdsByUser.putIfAbsent(userId, () => <String>{});
      set.add(productId);
      _emitTestFavorites(userId);
      return;
    }
    final id = '${userId}_$productId';
    final favorite = FavoriteModel(
      id: id,
      userId: userId,
      productId: productId,
    );
    final data = favorite.toMap();
    data.remove('id');
    await favoritesCollection.doc(id).set(data);
  }

  static Future<void> removeFavorite(String userId, String productId) async {
    if (testMode) {
      final set = _testFavoriteProductIdsByUser[userId];
      set?.remove(productId);
      _emitTestFavorites(userId);
      return;
    }
    final id = '${userId}_$productId';
    await favoritesCollection.doc(id).delete();
  }

  static Future<void> toggleFavorite(String userId, String productId) async {
    final favorite = await isFavorite(userId, productId);
    if (favorite) {
      await removeFavorite(userId, productId);
    } else {
      await addFavorite(userId, productId);
    }
  }

  // Инициализация начальных данных (если коллекции пусты)
  static Future<void> initializeDefaultData() async {
    try {
      if (testMode) {
        // Уже создано в enableTestMode()
        return;
      }
      // Используем Source.server чтобы принудительно получить данные с сервера
      // Это позволит сразу обнаружить проблему с базой данных
      final productsSnapshot = await productsCollection
          .limit(1)
          .get(const GetOptions(source: Source.server, serverTimestampBehavior: ServerTimestampBehavior.none));
      
      if (productsSnapshot.docs.isEmpty) {
        await _createDefaultProducts();
      }
    } catch (e) {
      debugPrint('Error initializing default products: $e');
      final errorString = e.toString();
      
      // Если ошибка доступа из-за правил безопасности
      if (errorString.contains('permission-denied') ||
          errorString.contains('PERMISSION_DENIED') ||
          errorString.contains('does not have permission')) {
        final projectId = Firebase.app().options.projectId;
        throw Exception(
          '❌ Ошибка доступа к Firestore: правила безопасности блокируют доступ!\n\n'
        );
      }
      
      // Если база данных не существует, выбрасываем понятную ошибку
      if (errorString.contains('NOT_FOUND') || 
          (errorString.contains('database') && errorString.contains('does not exist')) ||
          errorString.contains('The database (default) does not exist')) {
        final projectId = Firebase.app().options.projectId;
        throw Exception(
          '❌ База данных Firestore не создана!\n\n'
        );
      }
      
      // Для других ошибок пробрасываем как есть
      rethrow;
    }

    try {
      final usersSnapshot = await usersCollection.limit(1).get();
      if (usersSnapshot.docs.isEmpty) {
        await _createDefaultUsers();
      }
    } catch (e) {
      debugPrint('Error initializing default users: $e');
      // Если уже была ошибка о базе данных, не дублируем
      final errorString = e.toString();
      if (!errorString.contains('База данных Firestore не создана')) {
        rethrow;
      }
      // Иначе пробрасываем исходную ошибку
      rethrow;
    }
  }

  static Future<void> _createDefaultProducts() async {
    if (testMode) {
      // Не дублируем, если уже есть.
      if (_testProducts.isNotEmpty) return;
    }
    final defaultProducts = [
      ProductModel(
        id: 'product1',
        name: 'Nike Shoes',
        price: 12.00,
        imagePath: 'assets/images/1.png',
        location: 'Москва',
        reviewCount: 25,
        description: 'Кроссовки Nike для спорта',
        isLiked: false,
        badge: 'New',
      ),
      ProductModel(
        id: 'product2',
        name: 'Chair',
        price: 10.00,
        imagePath: 'assets/images/2.png',
        location: 'Санкт-Петербург',
        reviewCount: 15,
        description: 'Удобное кресло',
        isLiked: false,
      ),
      ProductModel(
        id: 'product3',
        name: 'Headphones',
        price: 8.00,
        imagePath: 'assets/images/2.png',
        location: 'Казань',
        reviewCount: 30,
        description: 'Наушники с хорошим звуком',
        isLiked: false,
      ),
      ProductModel(
        id: 'product4',
        name: 'Watch',
        price: 15.00,
        imagePath: 'assets/images/2.png',
        location: 'Екатеринбург',
        reviewCount: 20,
        description: 'Стильные часы',
        isLiked: false,
      ),
    ];

    for (final product in defaultProducts) {
      await addProduct(product);
    }
  }

  static Future<void> _createDefaultUsers() async {
    if (testMode) {
      if (_testUsers.isNotEmpty) return;
    }
    final defaultUsers = [
      UserModel(
        id: 'user1',
        name: 'Обычный пользователь',
        email: 'user@example.com',
        role: UserRole.user,
      ),
      UserModel(
        id: 'manager1',
        name: 'Менеджер',
        email: 'manager@example.com',
        role: UserRole.manager,
      ),
      UserModel(
        id: 'admin1',
        name: 'Администратор',
        email: 'admin@example.com',
        role: UserRole.admin,
      ),
    ];

    if (testMode) {
      _testUsers.addAll(defaultUsers);
      return;
    }

    for (final user in defaultUsers) {
      final data = user.toMap();
      data.remove('id');
      await usersCollection.doc(user.id).set(data);
    }
  }

  static List<FavoriteModel> _buildTestFavorites(String userId) {
    final set = _testFavoriteProductIdsByUser[userId] ?? <String>{};
    return set
        .map((productId) => FavoriteModel(
              id: '${userId}_$productId',
              userId: userId,
              productId: productId,
            ))
        .toList(growable: false);
  }

  static void _emitTestFavorites(String userId) {
    final controller = _testFavoritesControllers[userId];
    if (controller == null || controller.isClosed) return;
    controller.add(_buildTestFavorites(userId));
  }
}

