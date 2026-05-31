import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import '../helpers/test_firebase_helper.dart';

void main() {
  setUpAll(() async {
    await setupTestFirebase();
  });

  group('🧪 Widget Tests (5 тестов с enterText, Tap, Drag)', () {
    // Widget Test 1: enterText - ввод текста в поле email
    testWidgets('WIDGET TEST #1: enterText - ввод email', (WidgetTester tester) async {
      print('\n═══════════════════════════════════════');
      print('WIDGET TEST #1: enterText - ввод email');
      print('Суть: Вводит текст в поле email и проверяет отображение');
      print('═══════════════════════════════════════\n');
      
      // Простой виджет для тестирования enterText без Firebase зависимостей
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                TextFormField(
                  key: const Key('email_field'),
                  decoration: const InputDecoration(labelText: 'Email'),
                ),
              ],
            ),
          ),
        ),
      );

      final emailField = find.byKey(const Key('email_field'));
      await tester.enterText(emailField, 'test@test.com');
      await tester.pump();

      expect(find.text('test@test.com'), findsOneWidget);
      print('✅ WIDGET TEST #1: ПРОШЕЛ');
    });

    // Widget Test 2: Tap - нажатие на кнопку входа
    testWidgets('WIDGET TEST #2: Tap - нажатие кнопки входа', (WidgetTester tester) async {
      print('\n═══════════════════════════════════════');
      print('WIDGET TEST #2: Tap - нажатие кнопки входа');
      print('Суть: Нажимает на кнопку "Войти" и проверяет обработку');
      print('═══════════════════════════════════════\n');
      
      bool buttonPressed = false;
      
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ElevatedButton(
              key: const Key('login_button'),
              onPressed: () {
                buttonPressed = true;
              },
              child: const Text('Войти'),
            ),
          ),
        ),
      );

      final loginButton = find.byKey(const Key('login_button'));
      expect(loginButton, findsOneWidget);
      await tester.tap(loginButton);
      await tester.pump();
      
      expect(buttonPressed, isTrue);
      print('✅ WIDGET TEST #2: ПРОШЕЛ');
    });

    // Widget Test 3: Drag - прокрутка GridView с товарами
    testWidgets('WIDGET TEST #3: Drag - прокрутка GridView', (WidgetTester tester) async {
      print('\n═══════════════════════════════════════');
      print('WIDGET TEST #3: Drag - прокрутка GridView');
      print('Суть: Перетаскивает GridView для прокрутки товаров');
      print('═══════════════════════════════════════\n');
      
      // Простой GridView для тестирования drag без Firebase зависимостей
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: GridView.builder(
              itemCount: 20,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
              ),
              itemBuilder: (context, index) {
                return Card(
                  child: Center(
                    child: Text('Item $index'),
                  ),
                );
              },
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      final gridView = find.byType(GridView);
      expect(gridView, findsOneWidget);

      final item0 = find.text('Item 0');
      expect(item0, findsOneWidget);
      final beforeRect = tester.getRect(item0);

      final scrollable = tester.state<ScrollableState>(find.byType(Scrollable).first);
      final beforePixels = scrollable.position.pixels;
      expect(beforePixels, equals(0.0));

      await tester.drag(gridView, const Offset(0, -120));
      await tester.pumpAndSettle();

      final afterPixels = scrollable.position.pixels;
      expect(afterPixels, greaterThan(0.0));

      final afterRect = tester.getRect(item0);
      expect(afterRect.top, lessThan(beforeRect.top));
      print('✅ WIDGET TEST #3: ПРОШЕЛ');
    });

    // Widget Test 4: Tap - нажатие на иконку избранного
    testWidgets('WIDGET TEST #4: Tap - нажатие на избранное', (WidgetTester tester) async {
      print('\n═══════════════════════════════════════');
      print('WIDGET TEST #4: Tap - нажатие на избранное');
      print('Суть: Проверяет нажатие на иконку избранного');
      print('═══════════════════════════════════════\n');
      
      bool favoriteTapped = false;
      
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: IconButton(
              key: const Key('favorite_icon'),
              icon: const Icon(Icons.favorite_border),
              onPressed: () {
                favoriteTapped = true;
              },
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();
      
      final favoriteIcon = find.byKey(const Key('favorite_icon'));
      expect(favoriteIcon, findsOneWidget);
      await tester.tap(favoriteIcon);
      await tester.pump();
      
      expect(favoriteTapped, isTrue);
      print('✅ WIDGET TEST #4: ПРОШЕЛ');
    });

    // Widget Test 5: enterText - ввод текста в поле пароля
    testWidgets('WIDGET TEST #5: enterText - ввод пароля', (WidgetTester tester) async {
      print('\n═══════════════════════════════════════');
      print('WIDGET TEST #5: enterText - ввод пароля');
      print('Суть: Вводит текст в поле пароля и проверяет обработку');
      print('═══════════════════════════════════════\n');
      
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                TextFormField(
                  key: const Key('email_field'),
                  decoration: const InputDecoration(labelText: 'Email'),
                ),
                TextFormField(
                  key: const Key('password_field'),
                  decoration: const InputDecoration(labelText: 'Пароль'),
                  obscureText: true,
                ),
              ],
            ),
          ),
        ),
      );

      final passwordField = find.byKey(const Key('password_field'));
      expect(passwordField, findsOneWidget);
      await tester.enterText(passwordField, 'password123');
      await tester.pump();
      
      expect(find.text('password123'), findsOneWidget);
      print('✅ WIDGET TEST #5: ПРОШЕЛ');
    });
  });
}

