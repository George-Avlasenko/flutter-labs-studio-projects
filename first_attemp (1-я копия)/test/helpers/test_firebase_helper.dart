import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/services.dart';

/// Инициализация Firebase для тестов
Future<void> setupTestFirebase() async {
  TestWidgetsFlutterBinding.ensureInitialized();
  
  try {
    // Пытаемся использовать существующий экземпляр
    Firebase.app();
    print('  ✓ Firebase уже инициализирован');
  } catch (e) {
    // Пытаемся инициализировать с тестовыми опциями
    try {
      await Firebase.initializeApp(
        options: const FirebaseOptions(
          apiKey: 'test-api-key',
          appId: 'test-app-id',
          messagingSenderId: 'test-sender-id',
          projectId: 'test-project-id',
        ),
      );
      print('  ✓ Firebase инициализирован с тестовыми опциями');
    } on PlatformException catch (e) {
      // В тестовой среде без platform channels это нормально
      print('  ⚠️ Firebase не инициализирован (это нормально для unit-тестов): ${e.message}');
    } catch (e) {
      print('  ⚠️ Firebase не инициализирован: $e');
    }
  }
}

// Пустая функция main для того, чтобы файл не вызывал ошибку при запуске тестов
void main() {
  // Этот файл - вспомогательный, не содержит тестов
}

