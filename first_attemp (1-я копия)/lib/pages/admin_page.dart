import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../services/firebase_service.dart';
import '../bloc/user/user_bloc.dart';
import '../bloc/user/user_state.dart';

class AdminPage extends StatelessWidget {
  const AdminPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<UserBloc, UserState>(
      builder: (context, userState) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: const Text('Администрирование'),
        backgroundColor: Colors.red[300],
        foregroundColor: Colors.white,
      ),
          body: FutureBuilder(
            future: Future.wait([
              FirebaseService.getAllUsers(),
              FirebaseService.getAllProducts(),
            ]),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              
              final users = snapshot.data![0] as List;
              final products = snapshot.data![1] as List;
              
              return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              leading: const Icon(Icons.info, color: Colors.green),
                      title: const Text('Статистика Firebase'),
                      subtitle: const Text('Информация о хранилище'),
              onTap: () {
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Статистика хранилища'),
                    content: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                                Text('Пользователей: ${users.length}'),
                                Text('Товаров: ${products.length}'),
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
              );
            },
      ),
        );
      },
    );
  }
}
