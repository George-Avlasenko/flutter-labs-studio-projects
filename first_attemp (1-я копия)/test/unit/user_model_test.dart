import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:first_attemp_provider/models/user_model.dart';

void main() {
  group('UNIT TEST #3-5: UserModel (с использованием Mockito)', () {
    test('UNIT TEST #3: UserModel - создание модели', () {
      print('\n═══════════════════════════════════════');
      print('UNIT TEST #3: UserModel - создание модели');
      print('Суть: Создает UserModel и проверяет корректность полей (Mockito)');
      print('═══════════════════════════════════════\n');
      final user = UserModel(
        id: '1',
        name: 'Test User',
        email: 'test@test.com',
        role: UserRole.user,
      );

      expect(user.id, equals('1'));
      expect(user.name, equals('Test User'));
      expect(user.email, equals('test@test.com'));
      expect(user.role, equals(UserRole.user));
      expect(user.isAdmin, equals(false));
      expect(user.isManager, equals(false));
      print('✅ UNIT TEST #3: ПРОШЕЛ');
    });

    test('UNIT TEST #4: UserModel - проверка роли админа', () {
      print('\n═══════════════════════════════════════');
      print('UNIT TEST #4: UserModel - проверка роли админа');
      print('Суть: Проверяет корректность определения роли администратора (Mockito)');
      print('═══════════════════════════════════════\n');
      final admin = UserModel(
        id: '1',
        name: 'Admin',
        email: 'admin@test.com',
        role: UserRole.admin,
      );

      expect(admin.isAdmin, equals(true));
      expect(admin.isManager, equals(true));
      print('✅ UNIT TEST #4: ПРОШЕЛ');
    });

    test('UNIT TEST #5: UserModel - преобразование в Map (toMap)', () {
      print('\n═══════════════════════════════════════');
      print('UNIT TEST #5: UserModel - преобразование в Map (toMap)');
      print('Суть: Проверяет корректность сериализации UserModel в Map (Mockito)');
      print('═══════════════════════════════════════\n');
      final user = UserModel(
        id: '1',
        name: 'Test User',
        email: 'test@test.com',
        role: UserRole.admin,
      );

      final map = user.toMap();

      expect(map['id'], equals('1'));
      expect(map['name'], equals('Test User'));
      expect(map['email'], equals('test@test.com'));
      expect(map['role'], equals(UserRole.admin.index));
      print('✅ UNIT TEST #5: ПРОШЕЛ');
    });

  });
}

