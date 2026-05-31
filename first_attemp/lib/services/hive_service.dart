import 'dart:convert';
import 'dart:io';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:crypto/crypto.dart';
import '../models/user_model.dart';
import '../models/product_model.dart';
import '../models/favorite_model.dart';


class HiveService {
  // Имена боксов (используются как идентификаторы файлов на диске)
  static const String _usersBoxName = 'users';
  static const String _productsBoxName = 'products';
  static const String _favoritesBoxName = 'favorites';
  
  // Имена ключей для хранения ключей шифрования в secure storage
  static const String _encryptionKeyName = 'hive_encryption_key';
  static const String _wrongKeyName = 'hive_wrong_key';

  // Secure Storage для безопасного хранения ключей шифрования
  static final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

  // Статические переменные для хранения открытых боксов
  // Боксы остаются открытыми на протяжении всего времени работы приложения
  static Box<UserModel>? _usersBox;           // Бокс для пользователей
  static Box<ProductModel>? _productsBox;      // Бокс для товаров
  static Box<FavoriteModel>? _favoritesBox;   // Бокс для избранного

 
  /// 4. Открытие боксов - открывает все боксы с шифрованием
  /// 5. Инициализация данных - создает начальные данные если боксы пусты
  static Future<void> init() async {
    // Инициализация Hive для Flutter (определяет путь к директории БД)
    await Hive.initFlutter();

    // Регистрация адаптеров для сериализации/десериализации объектов
    // Каждый адаптер имеет уникальный typeId
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(UserModelAdapter());
    }
    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(UserRoleAdapter());
    }
    if (!Hive.isAdapterRegistered(2)) {
      Hive.registerAdapter(ProductModelAdapter());
    }
    if (!Hive.isAdapterRegistered(3)) {
      Hive.registerAdapter(FavoriteModelAdapter());
    }

    // Получение или создание ключа шифрования
    // Ключ хранится в secure storage (зашифрованное хранилище)
    final encryptionKey = await _getOrCreateEncryptionKey();
    final wrongKey = await _getOrCreateWrongKey(); // Для демонстрации неправильного ключа


    try {
      _usersBox = await Hive.openBox<UserModel>(
        _usersBoxName,
        encryptionCipher: HiveAesCipher(encryptionKey),
      );
    } catch (e) {
      // Если ошибка, открываем без шифрования (для миграции)
      _usersBox = await Hive.openBox<UserModel>(_usersBoxName);
    }

    try {
      _productsBox = await Hive.openBox<ProductModel>(
        _productsBoxName,
        encryptionCipher: HiveAesCipher(encryptionKey),
      );
    } catch (e) {
      _productsBox = await Hive.openBox<ProductModel>(_productsBoxName);
    }

    try {
      _favoritesBox = await Hive.openBox<FavoriteModel>(
        _favoritesBoxName,
        encryptionCipher: HiveAesCipher(encryptionKey),
      );
    } catch (e) {
      _favoritesBox = await Hive.openBox<FavoriteModel>(_favoritesBoxName);
    }

    // Инициализация начальных данных
    await _initializeDefaultData();
  }

  /// Получение или создание ключа шифрования
  /// 
  /// КЛЮЧ ШИФРОВАНИЯ:
  /// - Ключ - это массив байтов (List<int>) длиной 32 байта
  /// - Генерируется один раз и сохраняется в secure storage
  /// - Хранится в base64 формате для удобства
  static Future<List<int>> _getOrCreateEncryptionKey() async {
    String? keyString = await _secureStorage.read(key: _encryptionKeyName);
    
    if (keyString == null) {
      // Генерация нового ключа
      final key = Hive.generateSecureKey();
      keyString = base64Encode(key);
      await _secureStorage.write(key: _encryptionKeyName, value: keyString);
      return key;
    }
    
    return base64Decode(keyString);
  }

  // Получение или создание неправильного ключа (для демонстрации)
  static Future<List<int>> _getOrCreateWrongKey() async {
    String? keyString = await _secureStorage.read(key: _wrongKeyName);
    
    if (keyString == null) {
      final key = Hive.generateSecureKey();
      keyString = base64Encode(key);
      await _secureStorage.write(key: _wrongKeyName, value: keyString);
      return key;
    }
    
    return base64Decode(keyString);
  }

  // Демонстрация чтения с правильным ключом
  static Future<String> demonstrateCorrectKey() async {
    final encryptionKey = await _getOrCreateEncryptionKey();
    
    // Закрываем все открытые боксы с этим именем
    while (Hive.isBoxOpen(_productsBoxName)) {
      try {
        await Hive.box(_productsBoxName).close();
      } catch (e) {
        break;
      }
    }
    
    Box<ProductModel>? box;
    
    try {
      box = await Hive.openBox<ProductModel>(
        _productsBoxName,
        encryptionCipher: HiveAesCipher(encryptionKey),
      );
      
      final data = <String>[];
      data.add('Бокс открыт с правильным ключом');
      data.add('Записей: ${box.length}');
      
      if (box.length > 0) {
        data.add('\nДанные:');
        int count = 0;
        for (var key in box.keys) {
          if (count >= 3) break;
          try {
            final product = box.get(key);
            if (product != null) {
              data.add('  $key: ${product.name}, \$${product.price}');
            }
          } catch (e) {
            data.add('  $key: ошибка - $e');
          }
          count++;
        }
      }
      
      return data.join('\n');
    } catch (e, stackTrace) {
      return 'Ошибка:\n${e.runtimeType}\n$e\n\n$stackTrace';
    } finally {
      if (box != null && box.isOpen) {
        await box.close();
      }
    }
  }
///////////////////////////////////////////////////////////////////////////////////////////
  ////
  // Демонстрация чтения с неправильным ключом
  static Future<String> demonstrateWrongKey() async {
    final wrongKey = await _getOrCreateWrongKey();
    final encryptionKey = await _getOrCreateEncryptionKey();
    
    // Закрываем основной бокс если открыт
    if (_productsBox != null && _productsBox!.isOpen) {
      await _productsBox!.close();
      _productsBox = null;
    }
    
    // Закрываем все открытые боксы с этим именем
    while (Hive.isBoxOpen(_productsBoxName)) {
      try {
        await Hive.box(_productsBoxName).close();
      } catch (e) {
        break;
      }
    }
    
    // Hive НЕ выбрасывает ошибку при открытии с неправильным ключом
    // Ошибка возникает только при попытке ПРОЧИТАТЬ данные
    // Поэтому нужно сначала получить ключи из правильного бокса, 
    // затем попытаться прочитать их из бокса с неправильным ключом
    
    // Сначала получаем ключи из правильного бокса
    final tempBox = await Hive.openBox<ProductModel>(
      _productsBoxName,
      encryptionCipher: HiveAesCipher(encryptionKey),
    );
    final keys = tempBox.keys.toList();
    await tempBox.close();
    
    // Закрываем все боксы
    while (Hive.isBoxOpen(_productsBoxName)) {
      try {
        await Hive.box(_productsBoxName).close();
      } catch (e) {
        break;
      }
    }
    
    Box<ProductModel>? wrongBox;
    
    try {
      // Открываем с неправильным ключом
      wrongBox = await Hive.openBox<ProductModel>(
        _productsBoxName,
        encryptionCipher: HiveAesCipher(wrongKey),
      );
      
      // Пытаемся прочитать данные по ключам из правильного бокса
      // Должна быть ошибка десериализации
      for (var key in keys) {
        final product = wrongBox.get(key)!;
        final _ = product.name;
        final _2 = product.price;
      }
      
      await wrongBox.close();
      return '';
    } catch (e, stackTrace) {
      return '${e.runtimeType}\n$e\n$stackTrace';
    } finally {
      // Закрываем все открытые боксы
      while (Hive.isBoxOpen(_productsBoxName)) {
        try {
          await Hive.box(_productsBoxName).close();
        } catch (e) {
          break;
        }
      }
      
      // Открываем бокс с правильным ключом обратно для использования в приложении
      try {
        _productsBox = await Hive.openBox<ProductModel>(
          _productsBoxName,
          encryptionCipher: HiveAesCipher(encryptionKey),
        );
      } catch (e) {
        // Игнорируем
      }
    }
  }
  ////
///////////////////////////////////////////////////////////////////////////////////////////
  // Сжатие данных в боксе
  static Future<String> compressBox(String boxName) async {
    try {
      Box? box;
      if (boxName == _usersBoxName && _usersBox != null) {
        box = _usersBox;
      } else if (boxName == _productsBoxName && _productsBox != null) {
        box = _productsBox;
      } else if (boxName == _favoritesBoxName && _favoritesBox != null) {
        box = _favoritesBox;
      }
      
      if (box != null) {
        await box.compact();
        return 'Бокс $boxName успешно сжат';
      } else {
        return 'Бокс $boxName не найден';
      }
    } catch (e) {
      return 'Ошибка при сжатии бокса $boxName: $e';
    }
  }

  // Сжатие всех боксов
  static Future<String> compressAllBoxes() async {
    final results = <String>[];
    results.add(await compressBox(_usersBoxName));
    results.add(await compressBox(_productsBoxName));
    results.add(await compressBox(_favoritesBoxName));
    return results.join('\n');
  }

  // Инициализация начальных данных
  static Future<void> _initializeDefaultData() async {
    // Создание пользователей по умолчанию
    if (_usersBox!.isEmpty) {
      await _usersBox!.put('user1', UserModel(
        id: 'user1',
        name: 'Обычный пользователь',
        email: 'user@example.com',
        role: UserRole.user,
      ));
      await _usersBox!.put('manager1', UserModel(
        id: 'manager1',
        name: 'Менеджер',
        email: 'manager@example.com',
        role: UserRole.manager,
      ));
      await _usersBox!.put('admin1', UserModel(
        id: 'admin1',
        name: 'Администратор',
        email: 'admin@example.com',
        role: UserRole.admin,
      ));
    }

    // Создание товаров по умолчанию
    if (_productsBox!.isEmpty) {
      await _productsBox!.put('product1', ProductModel(
        id: 'product1',
        name: 'Nike Shoes',
        price: 12.00,
        imagePath: 'assets/images/1.png',
        location: 'Москва',
        reviewCount: 25,
        description: 'Кроссовки Nike для спорта',
        isLiked: false,
        badge: 'New',
      ));
      await _productsBox!.put('product2', ProductModel(
        id: 'product2',
        name: 'Chair',
        price: 10.00,
        imagePath: 'assets/images/2.png',
        location: 'Санкт-Петербург',
        reviewCount: 15,
        description: 'Удобное кресло',
        isLiked: false,
      ));
      await _productsBox!.put('product3', ProductModel(
        id: 'product3',
        name: 'Headphones',
        price: 8.00,
        imagePath: 'assets/images/2.png',
        location: 'Казань',
        reviewCount: 30,
        description: 'Наушники с хорошим звуком',
        isLiked: false,
      ));
      await _productsBox!.put('product4', ProductModel(
        id: 'product4',
        name: 'Watch',
        price: 15.00,
        imagePath: 'assets/images/2.png',
        location: 'Екатеринбург',
        reviewCount: 20,
        description: 'Стильные часы',
        isLiked: false,
      ));
    }
  }

  // === Пользователи ===
  static Box<UserModel> get usersBox => _usersBox!;
  
  static List<UserModel> getAllUsers() {
    return _usersBox!.values.toList();
  }

  static UserModel? getUser(String id) {
    return _usersBox!.get(id);
  }

  static Future<void> addUser(UserModel user) async {
    await _usersBox!.put(user.id, user);
  }

  static Future<void> updateUser(UserModel user) async {
    await _usersBox!.put(user.id, user);
  }

  static Future<void> deleteUser(String id) async {
    await _usersBox!.delete(id);
  }

  // === Товары ===
  static Box<ProductModel> get productsBox => _productsBox!;
  
  static List<ProductModel> getAllProducts() {
    return _productsBox!.values.toList();
  }

  static ProductModel? getProduct(String id) {
    return _productsBox!.get(id);
  }

  static Future<void> addProduct(ProductModel product) async {
    await _productsBox!.put(product.id, product);
  }

  static Future<void> updateProduct(ProductModel product) async {
    await _productsBox!.put(product.id, product);
  }

  static Future<void> deleteProduct(String id) async {
    await _productsBox!.delete(id);
  }

  // === Избранное ===
  static Box<FavoriteModel> get favoritesBox => _favoritesBox!;
  
  static List<FavoriteModel> getUserFavorites(String userId) {
    return _favoritesBox!.values
        .where((fav) => fav.userId == userId)
        .toList();
  }

  static List<ProductModel> getFavoriteProducts(String userId) {
    final favoriteIds = getUserFavorites(userId)
        .map((fav) => fav.productId)
        .toList();
    return _productsBox!.values
        .where((product) => favoriteIds.contains(product.id))
        .toList();
  }

  static bool isFavorite(String userId, String productId) {
    return _favoritesBox!.values.any(
      (fav) => fav.userId == userId && fav.productId == productId,
    );
  }

  static Future<void> addFavorite(String userId, String productId) async {
    final id = '${userId}_$productId';
    if (!isFavorite(userId, productId)) {
      await _favoritesBox!.put(
        id,
        FavoriteModel(
          id: id,
          userId: userId,
          productId: productId,
        ),
      );
    }
  }

  static Future<void> removeFavorite(String userId, String productId) async {
    final favorite = _favoritesBox!.values.firstWhere(
      (fav) => fav.userId == userId && fav.productId == productId,
      orElse: () => throw Exception('Избранное не найдено'),
    );
    await _favoritesBox!.delete(favorite.id);
  }

  static Future<void> toggleFavorite(String userId, String productId) async {
    if (isFavorite(userId, productId)) {
      await removeFavorite(userId, productId);
    } else {
      await addFavorite(userId, productId);
    }
  }

  // Закрытие всех боксов
  static Future<void> closeAll() async {
    await _usersBox?.close();
    await _productsBox?.close();
    await _favoritesBox?.close();
  }
}


