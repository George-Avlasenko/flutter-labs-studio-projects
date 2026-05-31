import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'Page1.dart';
import 'services/firebase_service.dart';
import 'services/remote_config_service.dart';
import 'services/messaging_service.dart';
import 'bloc/product/product_bloc.dart';
import 'bloc/favorite/favorite_bloc.dart';
import 'bloc/auth/auth_bloc.dart';
import 'bloc/auth/auth_state.dart';
import 'bloc/user/user_bloc.dart';
import 'bloc/user/user_event.dart';
import 'pages/auth/login_page.dart';
import 'models/user_model.dart';

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  try {
    await Firebase.initializeApp();
    } catch (e) {
      debugPrint('Firebase background handler error: $e');
    }
}

/// When running integration tests, call `main(testMode: true)` to avoid
/// real Firebase initialization (аналогично FlutterLabs).
Future<void> main({bool testMode = false, UserRole testUserRole = UserRole.admin}) async {
  WidgetsFlutterBinding.ensureInitialized();

  if (testMode) {
    final testUser = UserModel(
      id: 'it_user',
      name: 'Integration User',
      email: 'integration@test.com',
      role: testUserRole,
    );
    await FirebaseService.enableTestMode(currentUser: testUser);
    runApp(TestApp(testUser: testUser));
    return;
  }
  
  String? firebaseError;
  bool firebaseInitialized = false;
  
  try {
    debugPrint('🔵 Начало инициализации Firebase...');
    await Firebase.initializeApp();
    debugPrint('✅ Firebase.initializeApp() успешно');
    
    // Проверяем валидность проекта Firebase
    try {
      debugPrint('🔵 Начало инициализации FirebaseService...');
      await FirebaseService.init();
      firebaseInitialized = true;
      debugPrint('✅ FirebaseService.init() успешно');
    } catch (serviceError, serviceStackTrace) {
      // Если Firebase инициализировался, но сервисы не работают (например, заглушка)
      firebaseInitialized = false;
      debugPrint('❌ Ошибка FirebaseService.init(): $serviceError');
      debugPrint('Stack trace: $serviceStackTrace');
      // ignore: use_rethrow_when_possible
      throw serviceError; // Пробрасываем дальше для обработки
    }
    
    // Инициализируем дополнительные сервисы только если все ок
    if (firebaseInitialized) {
      try {
        await RemoteConfigService().init();
      } catch (e) {
        debugPrint('RemoteConfigService init error: $e');
      }
      
      try {
        await MessagingService.init();
        FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
      } catch (e) {
        debugPrint('MessagingService init error: $e');
      }
    }
  } catch (e, stackTrace) {
    final errorMessage = e.toString();
    final errorDetails = stackTrace.toString().split('\n').take(5).join('\n');
    
    debugPrint('❌❌❌ ПЕРЕХВАЧЕНА ОШИБКА В MAIN ❌❌❌');
    debugPrint('Error: $errorMessage');
    debugPrint('Type: ${e.runtimeType}');
    
    // Определяем тип ошибки для более понятного сообщения
    String errorTitle = 'ОШИБКА ИНИЦИАЛИЗАЦИИ FIREBASE';
    String errorDescription = '';
    
    // Проверяем сначала на конкретные ошибки с понятными сообщениями
    if (errorMessage.contains('правила безопасности') || 
        errorMessage.contains('Ошибка доступа к Firestore')) {
      errorTitle = '❌ ОШИБКА ДОСТУПА К FIRESTORE';
      errorDescription = errorMessage; // Уже содержит подробные инструкции
    } else if (errorMessage.contains('База данных Firestore не создана') ||
        (errorMessage.contains('database') && errorMessage.contains('does not exist'))) {
      errorTitle = '❌ БАЗА ДАННЫХ FIRESTORE НЕ СОЗДАНА';
      errorDescription = errorMessage; // Уже содержит подробные инструкции
    } else if (errorMessage.contains('Firestore API не включен') || 
        errorMessage.contains('API has not been used')) {
      errorTitle = '❌ FIRESTORE API НЕ ВКЛЮЧЕН';
      errorDescription = errorMessage; // Уже содержит подробные инструкции
    } else if (errorMessage.contains('permission-denied') ||
               errorMessage.contains('PERMISSION_DENIED') ||
               errorMessage.contains('does not have permission')) {
      // Если это permission-denied, но не обработано выше, значит нужно настроить правила
      String projectId = 'ваш-проект';
      try {
        projectId = Firebase.app().options.projectId;
      } catch (_) {
        // Если не удалось получить projectId, оставляем дефолтное значение
      }
      errorTitle = '❌ ОШИБКА ДОСТУПА К FIRESTORE';
      errorDescription = '''❌ Ошибка доступа к Firestore: правила безопасности блокируют доступ!

Проект: $projectId

📋 Необходимо настроить правила безопасности Firestore''';
    } else {
      errorDescription = errorMessage;
    }
    
    firebaseError = '''$errorTitle

$errorDescription

Детали ошибки:
$errorDetails

Полный стек вызовов см. в консоли (flutter run -v)
''';
    
    debugPrint('═══════════════════════════════════════');
    debugPrint('FIREBASE INITIALIZATION ERROR');
    debugPrint('═══════════════════════════════════════');
    debugPrint('Error: $e');
    debugPrint('Stack trace:');
    debugPrint(stackTrace.toString());
    debugPrint('═══════════════════════════════════════');
    debugPrint('firebaseError будет установлен: true');
  }
  
  debugPrint('🔵 Запуск приложения...');
  debugPrint('firebaseError: ${firebaseError != null ? "УСТАНОВЛЕН" : "NULL"}');
  debugPrint('firebaseInitialized: $firebaseInitialized');
  
  runApp(MyApp(
    firebaseError: firebaseError,
    firebaseInitialized: firebaseInitialized,
  ));
}

/// Упрощённый старт приложения для integration_test (без Auth/Firebase).
class TestApp extends StatelessWidget {
  final UserModel testUser;
  const TestApp({super.key, required this.testUser});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<UserBloc>(
          create: (_) => UserBloc(testMode: true, initialUser: testUser),
        ),
        BlocProvider<ProductBloc>(
          create: (_) => ProductBloc(),
        ),
        BlocProvider<FavoriteBloc>(
          create: (_) => FavoriteBloc(),
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Shop App (TestMode)',
        theme: ThemeData(
          primarySwatch: Colors.blue,
          useMaterial3: true,
        ),
        home: const Page1(),
      ),
    );
  }
}

class MyApp extends StatefulWidget {
  final String? firebaseError;
  final bool firebaseInitialized;
  
  const MyApp({
    super.key, 
    this.firebaseError,
    this.firebaseInitialized = false,
  });

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  Color _primaryColor = Colors.white; // Белый по умолчанию

  @override
  void initState() {
    super.initState();
    if (widget.firebaseInitialized && widget.firebaseError == null) {
      _loadRemoteConfig();
    }
  }

  Future<void> _loadRemoteConfig() async {
    try {
      final remoteConfig = RemoteConfigService();
      await remoteConfig.fetchAndActivate();
      if (mounted) {
        final colorValue = remoteConfig.primaryColorAsColor;
        debugPrint('🎨 MyApp: получен primaryColor из Remote Config: $colorValue');
        setState(() {
          _primaryColor = colorValue;
        });
        debugPrint('✅ MyApp: цвет обновлен в state (основной фон: $_primaryColor)');
      }
    } catch (e) {
      debugPrint('❌ RemoteConfig error: $e');
      // Используем значение по умолчанию
    }
  }

  @override
  Widget build(BuildContext context) {
    debugPrint('🔵 MyApp.build() вызван');
    debugPrint('firebaseError: ${widget.firebaseError != null ? "УСТАНОВЛЕН (${widget.firebaseError!.length} символов)" : "NULL"}');
    debugPrint('firebaseInitialized: ${widget.firebaseInitialized}');
    
    if (widget.firebaseError != null) {
      debugPrint('🔴 Показываем экран ошибки');
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Shop App - Ошибка конфигурации',
        theme: ThemeData(
          primarySwatch: Colors.red,
          scaffoldBackgroundColor: Colors.white,
          useMaterial3: true,
        ),
        home: Scaffold(
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 40),
                  const Icon(
                    Icons.error_outline,
                    size: 80,
                    color: Colors.red,
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Ошибка конфигурации Firebase',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.red,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.red.shade200),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Необходимо настроить Firebase:',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _buildStep('1', 'Создайте проект в Firebase Console (https://console.firebase.google.com)'),
                        const SizedBox(height: 8),
                        _buildStep('2', 'Добавьте Android приложение и скачайте google-services.json'),
                        const SizedBox(height: 8),
                        _buildStep('3', 'Поместите google-services.json в папку android/app/'),
                        const SizedBox(height: 8),
                        _buildStep('4', 'Добавьте iOS приложение (если нужно) и GoogleService-Info.plist в ios/Runner/'),
                        const SizedBox(height: 16),
                        const Text(
                          'Детали ошибки:',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  const Expanded(
                                    child: Text(
                                      'Текст ошибки:',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.copy, size: 18),
                                    onPressed: () {
                                      // В Flutter нет прямого доступа к clipboard без пакета
                                      // Можно добавить flutter/services для этого
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(
                                          content: Text('Выделите текст и скопируйте вручную'),
                                          duration: Duration(seconds: 2),
                                        ),
                                      );
                                    },
                                    tooltip: 'Скопировать',
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              SelectableText(
                                widget.firebaseError!,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontFamily: 'monospace',
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: () {
                      // Попытка перезапуска
                      runApp(MyApp(firebaseError: widget.firebaseError));
                    },
                    icon: const Icon(Icons.refresh),
                    label: const Text('Обновить'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }
    
    debugPrint('🟢 Показываем основное приложение (MultiBlocProvider)');
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => AuthBloc()),
        BlocProvider(
          create: (_) {
            final userBloc = UserBloc();
            userBloc.add(const InitializeUserEvent());
            return userBloc;
          },
        ),
        BlocProvider(
          create: (_) => ProductBloc(),
        ),
        BlocProvider(
          create: (_) => FavoriteBloc(),
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Shop App (Firebase + BLoC)',
        theme: ThemeData(
          primarySwatch: Colors.blue, // Используем синий как основной цвет темы
          scaffoldBackgroundColor: _primaryColor, // Основной фон приложения из Remote Config
          useMaterial3: true,
        ),
        home: BlocListener<AuthBloc, AuthState>(
          listener: (context, state) {
            // Обновляем Remote Config и цвет при изменении состояния аутентификации
            if (state is AuthAuthenticated || state is AuthUnauthenticated) {
              _loadRemoteConfig();
            }
          },
          child: BlocBuilder<AuthBloc, AuthState>(
            builder: (context, state) {
            if (state is AuthError) {
              return Scaffold(
                body: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.error, size: 64, color: Colors.red),
                        const SizedBox(height: 16),
                        Text(
                          'Ошибка: ${state.message}',
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 16),
                        ),
                        const SizedBox(height: 24),
                        ElevatedButton(
                          onPressed: () {
                            Navigator.of(context).pushReplacement(
                              MaterialPageRoute(builder: (_) => const LoginPage()),
                            );
                          },
                          child: const Text('Вернуться к входу'),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }
            if (state is AuthAuthenticated) {
              return const Page1();
            } else if (state is AuthUnauthenticated || state is AuthInitial) {
              return const LoginPage();
            }
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          },
          ),
        ),
      ),
    );
  }

  Widget _buildStep(String number, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 24,
          height: 24,
          decoration: const BoxDecoration(
            color: Colors.red,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              number,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(fontSize: 14),
          ),
        ),
      ],
    );
  }
}
