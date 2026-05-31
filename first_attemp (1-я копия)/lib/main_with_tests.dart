/// ВАЖНО:
/// В рантайме на телефоне нельзя запускать `flutter test` (это CLI на ПК).
/// Автозапуск тестов делается через Gradle задачу `flutterAllTests` (см. android/app/build.gradle.kts).
///
/// Этот файл оставлен только для совместимости, если Android Studio Run-config
/// случайно указывает на `lib/main_with_tests.dart`.
import 'main.dart' as real_app;

void main() => real_app.main();

