import 'package:flutter/material.dart';
import '../services/hive_service.dart';
import '../services/user_service.dart';

class AdminPage extends StatelessWidget {
  final UserService userService;

  const AdminPage({
    Key? key,
    required this.userService,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: const Text('Администрирование'),
        backgroundColor: Colors.red[300],
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              leading: const Icon(Icons.compress, color: Colors.blue),
              title: const Text('Сжать все боксы'),
              subtitle: const Text('Оптимизация хранилища данных'),
              onTap: () async {
                final result = await HiveService.compressAllBoxes();
                if (context.mounted) {
                  showDialog(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Результат сжатия'),
                      content: SingleChildScrollView(
                        child: Text(result),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('OK'),
                        ),
                      ],
                    ),
                  );
                }
              },
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.lock_open, color: Colors.green),
              title: const Text('Правильный ключ'),
              subtitle: const Text('Открытие бокса с правильным ключом'),
              onTap: () async {
                if (context.mounted) {
                  showDialog(
                    context: context,
                    barrierDismissible: false,
                    builder: (context) => const Center(
                      child: CircularProgressIndicator(),
                    ),
                  );
                }
                
                final result = await HiveService.demonstrateCorrectKey();
                
                if (context.mounted) {
                  Navigator.pop(context);
                  showDialog(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Правильный ключ'),
                      content: SingleChildScrollView(
                        child: Text(
                          result,
                          style: const TextStyle(fontSize: 14, height: 1.8),
                        ),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('OK'),
                        ),
                      ],
                    ),
                  );
                }
              },
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.lock, color: Colors.red),
              title: const Text('Неправильный ключ'),
              subtitle: const Text('Попытка открытия с неправильным ключом'),
              onTap: () async {
                if (context.mounted) {
                  showDialog(
                    context: context,
                    barrierDismissible: false,
                    builder: (context) => const Center(
                      child: CircularProgressIndicator(),
                    ),
                  );
                }
                
                final result = await HiveService.demonstrateWrongKey();
                
                if (context.mounted) {
                  Navigator.pop(context);
                  showDialog(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Неправильный ключ'),
                      content: SingleChildScrollView(
                        child: Text(
                          result,
                          style: const TextStyle(fontSize: 14, height: 1.8),
                        ),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('OK'),
                        ),
                      ],
                    ),
                  );
                }
              },
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.info, color: Colors.green),
              title: const Text('Информация о хранилище'),
              subtitle: const Text('Статистика по боксам'),
              onTap: () {
                final usersCount = HiveService.usersBox.length;
                final productsCount = HiveService.productsBox.length;
                final favoritesCount = HiveService.favoritesBox.length;

                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Статистика хранилища'),
                    content: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Пользователей: $usersCount'),
                        Text('Товаров: $productsCount'),
                        Text('Избранных: $favoritesCount'),
                      ],
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('OK'),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}


