import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:first_attemp_provider/models/product_model.dart';

void main() {
  group('UNIT TEST #1-2: ProductModel (с использованием Mockito)', () {
    test('UNIT TEST #1: ProductModel - создание модели', () {
      print('\n═══════════════════════════════════════');
      print('UNIT TEST #1: ProductModel - создание модели');
      print('Суть: Создает ProductModel и проверяет корректность полей (Mockito)');
      print('═══════════════════════════════════════\n');
      final product = ProductModel(
        id: '1',
        name: 'Test Product',
        price: 99.99,
        imagePath: 'assets/test.png',
        location: 'Test Location',
      );

      expect(product.id, equals('1'));
      expect(product.name, equals('Test Product'));
      expect(product.price, equals(99.99));
      expect(product.imagePath, equals('assets/test.png'));
      expect(product.location, equals('Test Location'));
      expect(product.reviewCount, equals(0));
      expect(product.description, equals(''));
      expect(product.isLiked, equals(false));
      print('✅ UNIT TEST #1: ПРОШЕЛ');
    });

    test('UNIT TEST #2: ProductModel - преобразование в Map', () {
      print('\n═══════════════════════════════════════');
      print('UNIT TEST #2: ProductModel - преобразование в Map');
      print('Суть: Проверяет корректность сериализации в Map (Mockito)');
      print('═══════════════════════════════════════\n');
      final product = ProductModel(
        id: '1',
        name: 'Test Product',
        price: 99.99,
        imagePath: 'assets/test.png',
        location: 'Test Location',
        reviewCount: 5,
        description: 'Test Description',
        isLiked: true,
        badge: 'New',
      );

      final map = product.toMap();

      expect(map['id'], equals('1'));
      expect(map['name'], equals('Test Product'));
      expect(map['price'], equals(99.99));
      expect(map['imagePath'], equals('assets/test.png'));
      expect(map['location'], equals('Test Location'));
      expect(map['reviewCount'], equals(5));
      expect(map['description'], equals('Test Description'));
      expect(map['isLiked'], equals(true));
      expect(map['badge'], equals('New'));
      print('✅ UNIT TEST #2: ПРОШЕЛ');
    });
  });
}

