import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:first_attemp_provider/main.dart' as app;
import 'package:first_attemp_provider/models/user_model.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('🧪 Integration Test: Админ добавляет товар (UI, testMode как в FlutterLabs)', () {
    testWidgets('admin adds a product and sees it on Home screen', (WidgetTester tester) async {
      print('\n═══════════════════════════════════════');
      print('INTEGRATION TEST #1: Админ добавляет товар');
      print('Суть: Открывает форму добавления, вводит имя, сохраняет и проверяет, что товар появился на главной');
      print('═══════════════════════════════════════\n');

      app.main(testMode: true, testUserRole: UserRole.admin);
      await tester.pumpAndSettle(const Duration(seconds: 2));
      print('  ✓ Приложение запущено в testMode (admin)');

      final addBtnKey = find.byKey(const Key('test_add_product_btn'));
      final addIcon = find.byIcon(Icons.add);

      expect(addBtnKey.evaluate().isNotEmpty || addIcon.evaluate().isNotEmpty, true,
          reason: 'No add-product control found');

      if (addBtnKey.evaluate().isNotEmpty) {
        await tester.tap(addBtnKey.first);
      } else {
        await tester.tap(addIcon.first);
      }
      await tester.pumpAndSettle(const Duration(seconds: 1));
      print('  ✓ Открыта форма добавления товара');

      final productName = 'IT_Product_${DateTime.now().millisecondsSinceEpoch}';
      print('  ✓ Генерируем имя товара: $productName');

      final nameField = find.byKey(const Key('productNameField'));
      expect(nameField, findsOneWidget);
      await tester.enterText(nameField, productName);
      await tester.pumpAndSettle();
      print('  ✓ Введено имя в поле productNameField');

      final saveBtnKey = find.byKey(const Key('saveProductBtn'));
      final saveText = find.text('Сохранить');
      expect(saveBtnKey.evaluate().isNotEmpty || saveText.evaluate().isNotEmpty, true,
          reason: 'No save button found on ProductEditPage');

      if (saveBtnKey.evaluate().isNotEmpty) {
        await tester.tap(saveBtnKey.first);
      } else {
        await tester.tap(saveText.first);
      }
      await tester.pumpAndSettle(const Duration(seconds: 2));
      print('  ✓ Нажато "Сохранить"');

      // Проверяем, что новый товар виден на главной (GridView take(4)).
      expect(find.text(productName), findsOneWidget);
      print('  ✓ Товар найден на главной');

      print('✅ INTEGRATION TEST #1: ПРОШЕЛ');
    });
  });
}




