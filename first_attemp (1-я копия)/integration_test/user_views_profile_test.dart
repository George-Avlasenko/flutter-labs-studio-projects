import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:first_attemp_provider/main.dart' as app;
import 'package:first_attemp_provider/models/user_model.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('🧪 Integration Test: Просмотр профиля (UI, testMode)', () {
    testWidgets('user opens profile screen', (WidgetTester tester) async {
      print('\n═══════════════════════════════════════');
      print('INTEGRATION TEST #3: Просмотр профиля пользователя');
      print('Суть: Открывает профиль через навигацию и проверяет, что данные пользователя видны');
      print('═══════════════════════════════════════\n');

      app.main(testMode: true, testUserRole: UserRole.user);
      await tester.pumpAndSettle(const Duration(seconds: 2));
      print('  ✓ Приложение запущено в testMode (user)');

      final profileNav = find.byKey(const Key('nav_profile'));
      final profileIcon = find.byIcon(Icons.person_rounded);

      expect(profileNav.evaluate().isNotEmpty || profileIcon.evaluate().isNotEmpty, true,
          reason: 'No profile navigation control found');

      if (profileNav.evaluate().isNotEmpty) {
        await tester.tap(profileNav.first);
      } else {
        await tester.tap(profileIcon.first);
      }
      await tester.pumpAndSettle(const Duration(seconds: 2));
      print('  ✓ Открыт экран профиля');

      expect(find.byKey(const Key('profile_screen')), findsOneWidget);
      expect(find.text('Профиль'), findsOneWidget);
      // testMode профиль отображает данные из UserBloc
      expect(find.textContaining('Integration User'), findsOneWidget);
      print('  ✓ Заголовок и имя пользователя найдены на экране');

      print('✅ INTEGRATION TEST #3: ПРОШЕЛ');
    });
  });
}




