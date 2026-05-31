import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:first_attemp_provider/main.dart' as app;
import 'package:first_attemp_provider/models/user_model.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('🧪 Integration Test: Пользователь с избранным (UI, testMode)', () {
    testWidgets('user toggles favorite and sees item in Favorites page', (WidgetTester tester) async {
      print('\n═══════════════════════════════════════');
      print('INTEGRATION TEST #2: Пользователь добавляет в избранное');
      print('Суть: Ставит лайк товару и проверяет, что он отображается в "Избранное"');
      print('═══════════════════════════════════════\n');

      app.main(testMode: true, testUserRole: UserRole.user);
      await tester.pumpAndSettle(const Duration(seconds: 2));
      print('  ✓ Приложение запущено в testMode (user)');

      // Тап по первой иконке "в избранное"
      final outline = find.byIcon(Icons.favorite_border);
      final filled = find.byIcon(Icons.favorite);
      expect(outline.evaluate().isNotEmpty || filled.evaluate().isNotEmpty, true,
          reason: 'No favorite icon found on products');

      if (outline.evaluate().isNotEmpty) {
        await tester.tap(outline.first);
        print('  ✓ Нажато favorite_border (добавили в избранное)');
      } else {
        await tester.tap(filled.first);
        print('  ✓ Нажато favorite (убрали из избранного)');
      }
      await tester.pumpAndSettle(const Duration(seconds: 1));

      // Переход в избранное через нижнюю навигацию
      final favNav = find.byKey(const Key('nav_favorites'));
      if (favNav.evaluate().isNotEmpty) {
        await tester.tap(favNav.first);
      } else {
        await tester.tap(find.byIcon(Icons.favorite_rounded).first);
      }
      await tester.pumpAndSettle(const Duration(seconds: 2));
      print('  ✓ Открыта страница "Избранное"');

      expect(find.text('Избранное'), findsOneWidget);
      expect(find.text('Нет избранных товаров'), findsNothing);
      expect(find.byType(ListTile), findsWidgets);
      print('  ✓ Есть элементы в избранном (ListTile найден)');

      print('✅ INTEGRATION TEST #2: ПРОШЕЛ');
    });
  });
}




