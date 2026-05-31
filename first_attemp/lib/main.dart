import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'Page1.dart';
import 'services/hive_service.dart';
import 'services/user_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await HiveService.init();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) {
        final userService = UserService();
        userService.initialize();
        return userService;
      },
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
      title: 'Shop App',
      theme: ThemeData(
        primarySwatch: Colors.red,
        scaffoldBackgroundColor: Colors.white,
          useMaterial3: true,
        ),
        home: const Page1(),
      ),
    );
  }
}
